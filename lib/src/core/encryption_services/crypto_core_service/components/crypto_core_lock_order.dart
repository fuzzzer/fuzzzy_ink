import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:fuzzzy_ink/src/src.dart';

/// Where a message or file stands among everything its sender locked in that
/// chat, read from the public part of its header as it is, with no key.
///
/// **An ordering hint and nothing else.** Anyone can write any numbers there,
/// and nothing here checks them. Who an item is from, whether it is valid and
/// whether it opens is decided by the core alone; no code may refuse, accept
/// or attribute anything because of this. It only sorts items the core has
/// already placed in a chat, and says when opening them would skip others.
///
/// One sender's messages and files share one count, which runs inside a [run]:
///
/// - A protected item (`PQ_LAYER.md` §5.3, §5.4) names its [epoch] and its
///   index in it. Epochs only grow, so all of them are in one order.
/// - An item without quantum protection (`PROTOCOL.md` §6.5, §6.6) shows the
///   Olm message, whose own header names a [ratchetKey] and a chain index.
///   The key is random: two items with different keys have no order. A chat
///   never goes back to such items once it is protected, so they are older
///   than every protected one.
class CryptoCoreLockOrder {
  const CryptoCoreLockOrder(this.epoch, this.index)
      : ratchetKey = null,
        isInPairingRun = false;

  const CryptoCoreLockOrder.unprotected(
    String this.ratchetKey,
    this.index, {
    this.isInPairingRun = false,
  }) : epoch = 0;

  /// 0 for an item without quantum protection.
  final int epoch;

  /// Counts from 0 in every run, without a gap.
  final int index;

  /// Hex; null for a protected item.
  final String? ratchetKey;

  /// The run that began with the pairing itself: whoever accepted the invite
  /// writes "pre-key messages" until the first answer, and index 0 of them
  /// was the acceptance. It is no item, so it is never missing.
  final bool isInPairingRun;

  /// What [index] counts in: the epoch, or the ratchet key.
  Object get run => ratchetKey ?? epoch;

  /// `FUZZ`, format version 1.
  static const _envelope = [0x46, 0x55, 0x5A, 0x5A, 0x01];
  static const _message = 0x03;
  static const _file = 0x04;
  static const _protectedMessage = 0x07;
  static const _protectedFile = 0x0A;

  /// `flags ‖ epoch ‖ n` start here: right after the envelope of a message,
  /// after `chunk_size` and `nonce_prefix` in a file.
  static const _messageSlot = 6;
  static const _fileSlot = 29;
  static const _slotLength = 9;

  /// `olm_type`, then the Olm message; in a file `olm_len` lies between.
  static const _messageOlm = 6;
  static const _fileOlm = 30;
  static const _chatFileKeyMode = 0x01;

  /// The most of a blob or container that has to be read: a first message
  /// carries three more keys before the one that counts.
  static const headLength = 256;

  /// From the first [headLength] bytes (more do no harm, fewer are enough
  /// when the fields are there); null when they say nothing.
  static CryptoCoreLockOrder? ofHead(List<int> head) {
    if (head.length <= _envelope.length) return null;
    for (var i = 0; i < _envelope.length; i++) {
      if (head[i] != _envelope[i]) return null;
    }
    return switch (head[_envelope.length]) {
      _protectedMessage => _ofSlot(head, _messageSlot),
      _protectedFile => _ofSlot(head, _fileSlot),
      _message when head.length > _messageOlm =>
        _ofOlm(head[_messageOlm], head.sublist(_messageOlm + 1)),
      _file when head.length > _fileOlm + 3 && head[6] == _chatFileKeyMode =>
        _ofOlm(head[_fileOlm], head.sublist(_fileOlm + 3)),
      _ => null,
    };
  }

  static CryptoCoreLockOrder? _ofSlot(List<int> head, int slot) {
    if (head.length < slot + _slotLength) return null;
    int uint32(int at) =>
        head[at] << 24 | head[at + 1] << 16 | head[at + 2] << 8 | head[at + 3];
    final flags = head[slot];
    final epoch = uint32(slot + 1);
    if (flags > 1 || epoch == 0) return null;
    return CryptoCoreLockOrder(epoch, uint32(slot + 5));
  }

  /// [olm]: vodozemac's `Message::to_bytes()` ([type] 1), or its
  /// `PreKeyMessage::to_bytes()` ([type] 0), which holds such a message in
  /// field 4. Both: one version byte, then protobuf fields.
  static CryptoCoreLockOrder? _ofOlm(int type, List<int> olm) {
    const preKey = 0;
    const normal = 1;
    if (type == preKey) {
      final inner = _protobufFields(olm)[4];
      final order = inner is List<int> ? _ofOlm(normal, inner) : null;
      return order == null
          ? null
          : CryptoCoreLockOrder.unprotected(
              order.ratchetKey!,
              order.index,
              isInPairingRun: true,
            );
    }
    if (type != normal) return null;
    final fields = _protobufFields(olm);
    final (key, index) = (fields[1], fields[2]);
    if (key is! List<int> || key.length != 32 || index is! int) return null;
    return CryptoCoreLockOrder.unprotected(
      [for (final byte in key) byte.toRadixString(16).padLeft(2, '0')].join(),
      index,
    );
  }

  /// The numbers (`int`) and byte strings (`List<int>`) of [message] by field
  /// number, after its version byte. A byte string cut off by the end of the
  /// head is what is there of it; anything else unexpected ends the reading.
  static Map<int, Object> _protobufFields(List<int> message) {
    final fields = <int, Object>{};
    var at = 1;

    int? varint() {
      var value = 0;
      // Nothing here needs more than 35 bits.
      for (var shift = 0; shift < 35 && at < message.length; shift += 7) {
        final byte = message[at++];
        value |= (byte & 0x7F) << shift;
        if (byte < 0x80) return value;
      }
      return null;
    }

    while (at < message.length) {
      final tag = varint();
      final value = varint();
      if (tag == null || value == null) break;
      switch (tag & 7) {
        case 0:
          fields[tag >> 3] = value;
        case 2:
          final end = min(at + value, message.length);
          fields[tag >> 3] = message.sublist(at, end);
          at = end;
        default:
          return fields;
      }
    }
    return fields;
  }

  /// From a message as text, with or without its `Fuzz/`.
  static CryptoCoreLockOrder? ofText(String blob) {
    // The head in characters, with room for line breaks a messenger added.
    final start = blob.trimLeft();
    var compact = start
        .substring(0, min(start.length, headLength * 2))
        .replaceAll(RegExp(r'\s'), '');
    if (compact.startsWith(fuzzIdentificator)) {
      compact = compact.substring(fuzzIdentificator.length);
    }
    final characters = min(compact.length, headLength * 4 ~/ 3) ~/ 4 * 4;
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

  /// [items] in the order they were locked, as far as their numbers say:
  /// unprotected ones first, one run after the other, then the protected
  /// ones. Where the numbers say nothing (two unprotected runs, an item
  /// without a place, which comes first) [otherwise] decides.
  static List<T> sorted<T>(
    Iterable<T> items, {
    required CryptoCoreLockOrder? Function(T item) orderOf,
    required int Function(T a, T b) otherwise,
  }) {
    final byName = items.toList()..sort(otherwise);
    final unprotected = <Object, List<T>>{};
    final protected = <T>[];
    for (final item in byName) {
      final order = orderOf(item);
      if (order != null && order.ratchetKey == null) {
        protected.add(item);
      } else {
        unprotected
            .putIfAbsent(order?.run ?? const Object(), () => [])
            .add(item);
      }
    }
    final placeless = unprotected.remove(const Object());
    int byIndex(T a, T b) => orderOf(a)!.index.compareTo(orderOf(b)!.index);
    int byEpoch(T a, T b) {
      final order = orderOf(a)!.epoch.compareTo(orderOf(b)!.epoch);
      return order != 0 ? order : byIndex(a, b);
    }

    return [
      ...?placeless,
      for (final run in unprotected.values) ...run..sort(byIndex),
      ...protected..sort(byEpoch),
    ];
  }

  /// The most skipped items of one ratchet chain the core keeps a key for
  /// (`PROTOCOL.md` §8.1, `MAX_MESSAGE_KEYS`).
  static const maxSkipped = 40;

  /// How far behind the newest opened item one may be and still open
  /// (`PROTOCOL.md` §8.2: the window is 64 wide).
  static const maxBehind = 63;

  /// Whether opening [opening], in order, after [received] was opened, puts
  /// an item that is in neither out of reach: one that would still open now
  /// and would not afterwards.
  ///
  /// Exact for one run the sender wrote without an answer in between. What
  /// the numbers cannot show stays unnoticed:
  ///
  /// - **Five receiving chains.** The core keeps the last five ratchet chains
  ///   (`PROTOCOL.md` §8.1), and every answer lets the sender start a new
  ///   one. What is left unopened while the two write back and forth is lost
  ///   after about five turns, however few items there are.
  /// - What is missing at the end of an older run, or a whole missing run:
  ///   nothing says how long that run was. Between unprotected runs nothing
  ///   says which is older.
  ///
  /// And it may warn although nothing would be lost, when the sender did get
  /// answers inside an epoch: each new chain has fresh room for skipped keys.
  static bool losesSkipped({
    required Iterable<CryptoCoreLockOrder> received,
    required Iterable<CryptoCoreLockOrder> opening,
  }) {
    final before = _Opened(received);
    final after = _Opened([...received, ...opening]);
    for (final run in after.runs) {
      final newestBefore = before.newestIn(run);
      final candidates = [
        // What an earlier jump already left behind and still opens.
        if (newestBefore != null)
          for (var i = max(0, newestBefore - maxBehind); i < newestBefore; i++)
            i,
        // The oldest one these files would jump over: if any is lost, it is.
        after.firstMissingFrom(run, (newestBefore ?? -1) + 1),
      ];
      for (final index in candidates) {
        if (after.has(run, index)) continue;
        if (before.stillOpens(run, index) && !after.stillOpens(run, index)) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  bool operator ==(Object other) =>
      other is CryptoCoreLockOrder && other.run == run && other.index == index;

  @override
  int get hashCode => Object.hash(run, index);

  @override
  String toString() => 'CryptoCoreLockOrder($run, $index)';
}

/// The items one person sent that are open, by the run they were locked in.
class _Opened {
  _Opened(Iterable<CryptoCoreLockOrder> items) {
    for (final item in items) {
      _indexes.putIfAbsent(item.run, () => {}).addAll([
        item.index,
        if (item.isInPairingRun) 0,
      ]);
    }
    _newest = {
      for (final MapEntry(:key, :value) in _indexes.entries)
        key: value.reduce(max),
    };
  }

  final Map<Object, Set<int>> _indexes = {};
  late final Map<Object, int> _newest;

  Iterable<Object> get runs => _indexes.keys;

  int? newestIn(Object run) => _newest[run];

  bool has(Object run, int index) => _indexes[run]?.contains(index) ?? false;

  /// The first index from [start] on that is not open.
  int firstMissingFrom(Object run, int start) {
    var index = start;
    while (has(run, index)) {
      index++;
    }
    return index;
  }

  /// Whether [later] is known to come after [run]: a newer epoch, or any epoch
  /// after an unprotected run.
  static bool _isAfter(Object run, Object later) =>
      later is int && (run is! int || later > run);

  /// Whether an item that is not open yet still would: it is among the
  /// newest skipped ones of its run, and not too far behind.
  bool stillOpens(Object run, int index) {
    // At least one item of every index up to the newest, in each later run.
    var behind = 0;
    for (final MapEntry(key: later, value: newest) in _newest.entries) {
      if (_isAfter(run, later)) behind += newest + 1;
    }
    final newest = _newest[run];
    if (newest != null && index < newest) {
      behind += newest - index;
      final openBetween =
          _indexes[run]!.where((open) => open > index && open < newest);
      final skippedAfter = newest - index - 1 - openBetween.length;
      if (skippedAfter >= CryptoCoreLockOrder.maxSkipped) return false;
    }
    return behind <= CryptoCoreLockOrder.maxBehind;
  }
}
