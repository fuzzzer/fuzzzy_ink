// The C signatures read better named.
// ignore_for_file: avoid_private_typedef_functions

import 'dart:ffi';
import 'dart:io';

typedef _NanosecondsC = Uint64 Function(Int32);
typedef _NanosecondsDart = int Function(int);
typedef _GetTimeC = Int32 Function(Int32, Pointer<Long>);
typedef _GetTimeDart = int Function(int, Pointer<Long>);
typedef _AllocateC = Pointer<Long> Function(IntPtr);
typedef _AllocateDart = Pointer<Long> Function(int);

/// Time since the device started, sleep included.
///
/// The wrong-password wait is measured on it (security analysis round 2,
/// 2026-12-22). The wall clock can be moved, and Dart's `Stopwatch` stands
/// still while a phone sleeps and starts again with every process, so a
/// wait either ended early or was waited twice. This clock keeps running
/// through sleep and across the app's restarts, cannot be set, and starts
/// again only when the device does.
///
/// It is the system's own call, reached directly (no plugin, no key, no
/// network): `clock_gettime_nsec_np(CLOCK_MONOTONIC)` on iPhone and Mac,
/// where that clock counts sleep; `clock_gettime(CLOCK_BOOTTIME)` on
/// Android and Linux. Elsewhere, or if the call cannot be found, [read]
/// answers `null` and the caller falls back to its process clock.
abstract final class BootClock {
  /// Darwin's `CLOCK_MONOTONIC`: "continues to increment while the system
  /// is asleep".
  static const _darwinMonotonic = 6;

  /// Linux's `CLOCK_BOOTTIME`: monotonic, suspend included.
  static const _linuxBootTime = 7;

  static final Duration? Function() _reader = _resolve();

  /// `null` when this platform has no such clock.
  static Duration? read() => _reader();

  static Duration? _none() => null;

  static Duration? Function() _resolve() {
    try {
      final process = DynamicLibrary.process();
      if (Platform.isIOS || Platform.isMacOS) {
        final nanoseconds =
            process.lookupFunction<_NanosecondsC, _NanosecondsDart>(
          'clock_gettime_nsec_np',
        );
        return () {
          final value = nanoseconds(_darwinMonotonic);
          return value > 0 ? Duration(microseconds: value ~/ 1000) : null;
        };
      }
      if (Platform.isAndroid || Platform.isLinux) {
        final getTime = process.lookupFunction<_GetTimeC, _GetTimeDart>(
          'clock_gettime',
        );
        final allocate = process.lookupFunction<_AllocateC, _AllocateDart>(
          'malloc',
        );
        // One `timespec` (two C longs), kept for the life of the process;
        // twice its size, so a wider `time_t` cannot write past it.
        final spec = allocate(4 * sizeOf<Long>());
        if (spec == nullptr) return _none;
        return () {
          if (getTime(_linuxBootTime, spec) != 0) return null;
          return Duration(seconds: spec[0], microseconds: spec[1] ~/ 1000);
        };
      }
    } catch (_) {
      // No such symbol, or no process library: no boot clock here.
    }
    return _none;
  }
}
