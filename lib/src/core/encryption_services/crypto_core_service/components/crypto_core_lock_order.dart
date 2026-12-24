import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:fuzzzy_ink/src/src.dart';

/// Where a protected message or file stands among everything its sender
/// locked in that chat: the public `epoch` and `n` of its slot header
/// (`PQ_LAYER.md` §5.3 and §5.4), read as they are, with no key.
///
/// **An ordering hint and nothing else.** Anyone can write any numbers there,
/// and nothing here checks them. Who an item is from, whether it is valid and
/// whether it opens is decided by the core alone; no code may refuse, accept
/// or attribute anything because of this. It only sorts items the core has
/// already placed in a chat, and says when opening them would skip others.
///
/// One sender's messages and files share one count. `n` starts at 0 in every
/// epoch, and epochs only grow. Items of a chat without quantum protection
/// carry no such header: they have no order here.
class CryptoCoreLockOrder implements Comparable<CryptoCoreLockOrder> {
  const CryptoCoreLockOrder(this.epoch, this.index);

  final int epoch;
  final int index;

  /// `FUZZ`, format version 1.
  static const _envelope = [0x46, 0x55, 0x5A, 0x5A, 0x01];
  static const _protectedMessage = 0x07;
  static const _protectedFile = 0x0A;

  /// `flags ‖ epoch ‖ n` start here: right after the envelope of a message,
  /// after `chunk_size` and `nonce_prefix` in a file.
  static const _messageSlot = 6;
  static const _fileSlot = 29;
  static const _slotLength = 9;

  /// The most of a blob or container that has to be read.
  static const headLength = _fileSlot + _slotLength;

  /// From the first [headLength] bytes (more do no harm); null when they are
  /// not a protected message or file.
  static CryptoCoreLockOrder? ofHead(List<int> head) {
    if (head.length <= _envelope.length) return null;
    for (var i = 0; i < _envelope.length; i++) {
      if (head[i] != _envelope[i]) return null;
    }
    final slot = switch (head[_envelope.length]) {
      _protectedMessage => _messageSlot,
      _protectedFile => _fileSlot,
      _ => null,
    };
    if (slot == null || head.length < slot + _slotLength) return null;
    int uint32(int at) =>
        head[at] << 24 | head[at + 1] << 16 | head[at + 2] << 8 | head[at + 3];
    final flags = head[slot];
    final epoch = uint32(slot + 1);
    if (flags > 1 || epoch == 0) return null;
    return CryptoCoreLockOrder(epoch, uint32(slot + 5));
  }

  /// From a message as text, with or without its `Fuzz/`.
  static CryptoCoreLockOrder? ofText(String blob) {
    // Enough characters for the head of a message, line breaks included.
    final start = blob.trimLeft();
    var compact = start
        .substring(0, start.length < 200 ? start.length : 200)
        .replaceAll(RegExp(r'\s'), '');
    if (compact.startsWith(fuzzIdentificator)) {
      compact = compact.substring(fuzzIdentificator.length);
    }
    const characters = (_messageSlot + _slotLength) * 4 ~/ 3;
    if (compact.length < characters) return null;
    try {
      return ofHead(base64Url.decode(compact.substring(0, characters)));
    } on FormatException {
      return null;
    }
  }

  /// From a locked file; null as well when it cannot be read.
  static Future<CryptoCoreLockOrder?> ofFile(String filePath) async {
    try {
      final file = await File(filePath).open();
      try {
        return ofHead(await file.read(headLength));
      } finally {
        await file.close();
      }
    } on FileSystemException {
      return null;
    }
  }

  /// The most skipped items of one run of messages the core keeps a key for
  /// (`PROTOCOL.md` §8.1, `MAX_MESSAGE_KEYS`).
  static const maxSkipped = 40;

  /// How far behind the newest opened item one may be and still open
  /// (`PROTOCOL.md` §8.2: the window is 64 wide).
  static const maxBehind = 63;

  /// Whether opening [opening], in order, after [received] was opened, puts
  /// an item that is in neither out of reach: one that would still open now
  /// and would not afterwards.
  ///
  /// Exact inside an epoch as long as the sender wrote it in one run; a
  /// sender who got answers in between has fresh room for skipped keys, and
  /// then this may warn although nothing would be lost. Across epochs the
  /// numbers do not say how many items an older epoch had, so the distance
  /// is counted as short as it can be, and items missing at the end of an
  /// older epoch, or a whole missing epoch, stay unnoticed.
  static bool losesSkipped({
    required Iterable<CryptoCoreLockOrder> received,
    required Iterable<CryptoCoreLockOrder> opening,
  }) {
    final before = _Opened(received);
    final after = _Opened([...received, ...opening]);
    for (final epoch in after.epochs) {
      final newestBefore = before.newestIn(epoch);
      final candidates = [
        // What an earlier jump already left behind and still opens.
        if (newestBefore != null)
          for (var i = max(0, newestBefore - maxBehind); i < newestBefore; i++)
            i,
        // The oldest one these files would jump over: if any is lost, it is.
        after.firstMissingFrom(epoch, (newestBefore ?? -1) + 1),
      ];
      for (final index in candidates) {
        if (after.has(epoch, index)) continue;
        if (before.stillOpens(epoch, index) &&
            !after.stillOpens(epoch, index)) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  int compareTo(CryptoCoreLockOrder other) {
    final byEpoch = epoch.compareTo(other.epoch);
    return byEpoch != 0 ? byEpoch : index.compareTo(other.index);
  }

  @override
  bool operator ==(Object other) =>
      other is CryptoCoreLockOrder &&
      other.epoch == epoch &&
      other.index == index;

  @override
  int get hashCode => Object.hash(epoch, index);

  @override
  String toString() => 'CryptoCoreLockOrder($epoch, $index)';
}

/// The items one person sent that are open, by epoch.
class _Opened {
  _Opened(Iterable<CryptoCoreLockOrder> items) {
    for (final item in items) {
      _indexes.putIfAbsent(item.epoch, () => {}).add(item.index);
    }
    _newest = {
      for (final MapEntry(:key, :value) in _indexes.entries)
        key: value.reduce((a, b) => a > b ? a : b),
    };
  }

  final Map<int, Set<int>> _indexes = {};
  late final Map<int, int> _newest;

  Iterable<int> get epochs => _indexes.keys;

  int? newestIn(int epoch) => _newest[epoch];

  bool has(int epoch, int index) => _indexes[epoch]?.contains(index) ?? false;

  /// The first index from [start] on that is not open.
  int firstMissingFrom(int epoch, int start) {
    var index = start;
    while (has(epoch, index)) {
      index++;
    }
    return index;
  }

  /// Whether an item that is not open yet still would: it is among the
  /// newest skipped ones of its epoch, and not too far behind.
  bool stillOpens(int epoch, int index) {
    // At least one item of every index up to the newest, in each later epoch.
    var behind = 0;
    for (final MapEntry(key: later, value: newest) in _newest.entries) {
      if (later > epoch) behind += newest + 1;
    }
    final newest = _newest[epoch];
    if (newest != null && index < newest) {
      behind += newest - index;
      final openBetween =
          _indexes[epoch]!.where((open) => open > index && open < newest);
      final skippedAfter = newest - index - 1 - openBetween.length;
      if (skippedAfter >= CryptoCoreLockOrder.maxSkipped) return false;
    }
    return behind <= CryptoCoreLockOrder.maxBehind;
  }
}
