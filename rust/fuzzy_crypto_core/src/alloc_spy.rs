//! Test-only: a global allocator that copies every block freed on a thread
//! while that thread records, **before** the system allocator gets it back
//! (some allocators wipe on free; Android's Scudo, Windows and glibc do not).
//! A test then searches the copies for key bytes: a secret that turns up there
//! was left in freed heap memory (security analysis round 1, the method its
//! analysts used). Growing a `Vec` frees its old buffer through `realloc`, so
//! `realloc` is recorded as allocate, copy, free while a thread records.
//!
//! The recording buffer is reserved before recording starts and only written
//! inside `dealloc`; nothing in here allocates while it records.

use std::alloc::{GlobalAlloc, Layout, System};
use std::cell::Cell;

pub struct Spy;

thread_local! {
    static RECORDING: Cell<bool> = const { Cell::new(false) };
    static BUFFER: Cell<*mut u8> = const { Cell::new(std::ptr::null_mut()) };
    static FILLED: Cell<usize> = const { Cell::new(0) };
    static CAPACITY: Cell<usize> = const { Cell::new(0) };
    static OVERFLOW: Cell<bool> = const { Cell::new(false) };
}

fn recording() -> bool {
    RECORDING.try_with(Cell::get).unwrap_or(false)
}

/// Copies the block at `ptr` into the recording buffer.
///
/// # Safety
/// `ptr` must be a live block of `size` bytes about to be freed.
unsafe fn keep(ptr: *const u8, size: usize) {
    let (Ok(buffer), Ok(filled), Ok(capacity)) = (
        BUFFER.try_with(Cell::get),
        FILLED.try_with(Cell::get),
        CAPACITY.try_with(Cell::get),
    ) else {
        return;
    };
    if buffer.is_null() {
        return;
    }
    let room = capacity - filled;
    let take = size.min(room);
    if take < size {
        let _ = OVERFLOW.try_with(|flag| flag.set(true));
    }
    // Volatile reads: a block may hold bytes the program never wrote; they
    // are copied as they are, never interpreted.
    for offset in 0..take {
        let byte = std::ptr::read_volatile(ptr.add(offset));
        std::ptr::write_volatile(buffer.add(filled + offset), byte);
    }
    let _ = FILLED.try_with(|cell| cell.set(filled + take));
}

unsafe impl GlobalAlloc for Spy {
    unsafe fn alloc(&self, layout: Layout) -> *mut u8 {
        System.alloc(layout)
    }

    unsafe fn alloc_zeroed(&self, layout: Layout) -> *mut u8 {
        System.alloc_zeroed(layout)
    }

    unsafe fn dealloc(&self, ptr: *mut u8, layout: Layout) {
        if recording() {
            keep(ptr, layout.size());
        }
        System.dealloc(ptr, layout);
    }

    unsafe fn realloc(&self, ptr: *mut u8, layout: Layout, new_size: usize) -> *mut u8 {
        if !recording() {
            return System.realloc(ptr, layout, new_size);
        }
        let Ok(new_layout) = Layout::from_size_align(new_size, layout.align()) else {
            return std::ptr::null_mut();
        };
        let fresh = System.alloc(new_layout);
        if !fresh.is_null() {
            std::ptr::copy_nonoverlapping(ptr, fresh, layout.size().min(new_size));
            keep(ptr, layout.size());
            System.dealloc(ptr, layout);
        }
        fresh
    }
}

/// Runs `f` while recording every block this thread frees; returns `f`'s value
/// and the bytes of every freed block, concatenated.
pub fn freed_during<T>(f: impl FnOnce() -> T) -> (T, Vec<u8>) {
    let mut buffer: Vec<u8> = Vec::with_capacity(64 << 20);
    BUFFER.with(|cell| cell.set(buffer.as_mut_ptr()));
    CAPACITY.with(|cell| cell.set(buffer.capacity()));
    FILLED.with(|cell| cell.set(0));
    OVERFLOW.with(|cell| cell.set(false));
    RECORDING.with(|cell| cell.set(true));
    let value = f();
    RECORDING.with(|cell| cell.set(false));
    let filled = FILLED.with(Cell::get);
    BUFFER.with(|cell| cell.set(std::ptr::null_mut()));
    assert!(!OVERFLOW.with(Cell::get), "the recording buffer overflowed");
    // SAFETY: `keep` wrote exactly `filled` bytes from the start.
    unsafe { buffer.set_len(filled) };
    (value, buffer)
}

/// How many of `secrets` have an 8-byte piece (at any of their offsets) in
/// `freed`.
pub fn found_in(freed: &[u8], secrets: &[&[u8]]) -> usize {
    use std::collections::{HashMap, HashSet};
    let mut owner: HashMap<[u8; 8], Vec<usize>> = HashMap::new();
    for (index, secret) in secrets.iter().enumerate() {
        for piece in secret.windows(8) {
            owner
                .entry(piece.try_into().expect("8 bytes"))
                .or_default()
                .push(index);
        }
    }
    let mut found = HashSet::new();
    for window in freed.windows(8) {
        let window: [u8; 8] = window.try_into().expect("8 bytes");
        if let Some(indexes) = owner.get(&window) {
            found.extend(indexes.iter().copied());
        }
    }
    found.len()
}
