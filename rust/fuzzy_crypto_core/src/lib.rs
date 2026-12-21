// NEVER build this crate (or any CI job) with `--cfg fuzzing`: vodozemac's
// `Ed25519PublicKey::verify` becomes a no-op under it (`types/ed25519.rs`), so
// every invitation/acceptance signature would silently pass (F2-3 review nit 5).

#[cfg(test)]
mod alloc_spy;
#[cfg(test)]
#[global_allocator]
static ALLOCATOR: alloc_spy::Spy = alloc_spy::Spy;
pub mod api;
mod counters;
pub mod error;
pub mod files;
pub mod formats;
mod frb_generated;
pub mod master;
pub mod messages;
pub mod pairing;
pub mod passwords;
pub mod pq;
#[cfg(test)]
mod published_state;
pub mod safety;
pub mod state;
pub mod store;
pub mod vault;
#[cfg(test)]
mod vectors;
