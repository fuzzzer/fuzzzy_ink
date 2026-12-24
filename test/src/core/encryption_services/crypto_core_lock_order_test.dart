import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:path/path.dart' as path;

import '../../../helpers/crypto_core_test_init.dart';

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';

T _dataOf<T>(CryptoCoreResponse<T> res) => (res as CryptoCoreSuccess<T>).data;

List<CryptoCoreLockOrder> _items(Iterable<int> indexes, {int epoch = 1}) =>
    [for (final index in indexes) CryptoCoreLockOrder(epoch, index)];

Iterable<int> _range(int from, int to) => [for (var i = from; i < to; i++) i];

/// The public place of a protected item in its sender's count, and the limit
/// of what may be skipped, both held against the real core.
void main() {
  String vector(String name) => File('documents/security/vectors/$name')
      .readAsStringSync()
      .replaceAll(RegExp(r'\s'), '');

  List<int> bytes(String hex) => [
        for (var i = 0; i < hex.length; i += 2)
          int.parse(hex.substring(i, i + 2), radix: 16),
      ];

  group('the published vectors', () {
    test('a message, as text and as bytes', () {
      for (final (name, order) in [
        ('message_protected', const CryptoCoreLockOrder(1, 0)),
        // With a key-change ciphertext after the index.
        ('message_protected_answer', const CryptoCoreLockOrder(2, 0)),
      ]) {
        expect(CryptoCoreLockOrder.ofText(vector('$name.txt')), order);
        expect(CryptoCoreLockOrder.ofHead(bytes(vector('$name.hex'))), order);
      }
    });

    test('a file', () {
      final head = bytes(vector('file_header_protected.hex'));
      expect(
        CryptoCoreLockOrder.ofHead(head),
        const CryptoCoreLockOrder(1, 1),
      );
      expect(
        CryptoCoreLockOrder.ofHead(
          head.sublist(0, CryptoCoreLockOrder.headLength),
        ),
        const CryptoCoreLockOrder(1, 1),
      );
      expect(
        CryptoCoreLockOrder.ofHead(
          head.sublist(0, CryptoCoreLockOrder.headLength - 1),
        ),
        isNull,
      );
    });

    test('everything else has no order', () {
      for (final name in [
        'message',
        'invitation_pq',
        'acceptance_pq',
        'password_sealed_text',
      ]) {
        expect(
          CryptoCoreLockOrder.ofText(vector('$name.txt')),
          isNull,
          reason: name,
        );
      }
      for (final name in ['file_header_chat', 'file_header_password']) {
        expect(
          CryptoCoreLockOrder.ofHead(bytes(vector('$name.hex'))),
          isNull,
          reason: name,
        );
      }
      for (final text in ['', 'Fuzz/', 'Fuzz/AwEC', 'hello there, no blob']) {
        expect(CryptoCoreLockOrder.ofText(text), isNull);
      }
    });

    test(
        'line breaks a messenger added do not matter; big-endian; a reserved '
        'flag or epoch 0 is no header', () {
      final text = vector('message_protected.txt');
      expect(
        CryptoCoreLockOrder.ofText(
          ' ${text.substring(0, 7)}\n${text.substring(7, 12)}\r\n '
          '${text.substring(12)}',
        ),
        const CryptoCoreLockOrder(1, 0),
      );
      final head = bytes(vector('message_protected.hex'))
        ..setRange(7, 15, [0, 0, 1, 2, 0, 3, 0, 4]);
      expect(
        CryptoCoreLockOrder.ofHead(head),
        const CryptoCoreLockOrder(0x102, 0x30004),
      );
      expect(CryptoCoreLockOrder.ofHead([...head]..[6] = 2), isNull);
      expect(
        CryptoCoreLockOrder.ofHead([...head]..setRange(7, 11, [0, 0, 0, 0])),
        isNull,
      );
    });
  });

  group('what opening would put out of reach', () {
    bool loses(Iterable<int> received, Iterable<int> opening) =>
        CryptoCoreLockOrder.losesSkipped(
          received: _items(received),
          opening: _items(opening),
        );

    test('nothing skipped, or as much as the core can keep', () {
      expect(loses([], _range(0, 100)), isFalse);
      expect(loses(_range(0, 10), _range(10, 200)), isFalse);
      expect(loses([], [40]), isFalse);
      expect(loses([], _range(40, 64)), isFalse);
      expect(loses(_range(0, 10), [50]), isFalse);
    });

    test('one more skipped, or one further behind', () {
      expect(loses([], [41]), isTrue);
      expect(loses([], _range(40, 65)), isTrue);
      expect(loses(_range(0, 10), [51]), isTrue);
      expect(loses([], _range(60, 100)), isTrue);
      expect(loses([], _range(1, 70)), isTrue);
    });

    test('several smaller gaps add up', () {
      expect(loses([], [20, 41]), isFalse);
      expect(loses([], [21, 43]), isTrue);
      // What an earlier jump left counts too.
      expect(loses([20], [40]), isFalse);
      expect(loses([20], [42]), isTrue);
    });

    test('what is lost already is not warned about again', () {
      final without5 = [..._range(0, 5), ..._range(6, 100)];
      expect(loses(without5, _range(100, 120)), isFalse);
      expect(loses(_range(60, 100), _range(0, 60)), isFalse);
      // But going on from there still pushes out what was in reach.
      expect(loses(_range(60, 100), [100]), isTrue);
    });

    test('a newer epoch: only what its own numbers prove', () {
      bool across(Iterable<int> old, Iterable<int> newer) =>
          CryptoCoreLockOrder.losesSkipped(
            received: _items(old),
            opening: _items(newer, epoch: 2),
          );
      expect(across(_range(0, 10), _range(0, 50)), isFalse);
      expect(across(_range(0, 10), [41]), isTrue);
      // Index 3 of the old epoch is missing: 6 + 58 behind, then further.
      expect(across([0, 1, 2, ..._range(4, 10)], _range(0, 57)), isFalse);
      expect(across([0, 1, 2, ..._range(4, 10)], _range(0, 58)), isTrue);
    });

    test('a number nobody could have reached costs no time', () {
      final watch = Stopwatch()..start();
      expect(loses([0xFFFFFF00], [0xFFFFFFFF]), isTrue);
      expect(loses([], [0xFFFFFFFF]), isTrue);
      expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
    });
  });

  group('the real core', () {
    setUpAll(initCryptoCoreForTests);

    late Directory dir;
    late CryptoCoreService a;
    late CryptoCoreService b;
    var count = 0;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('lock_order_');
      a = CryptoCoreService(storeDirectoryPath: path.join(dir.path, 'a'));
      b = CryptoCoreService(storeDirectoryPath: path.join(dir.path, 'b'));
      for (final (name, service) in [('a', a), ('b', b)]) {
        Directory(path.join(dir.path, name)).createSync();
        _dataOf(await service.createMasterKey('test password'));
      }
      final invitation = _dataOf(await a.createInvitation(_chatId));
      final acceptance = _dataOf(
        await b.acceptInvitation(
          chatId: _chatId,
          invitation: invitation.content,
        ),
      );
      _dataOf(
        await a.completeHandshake(
          chatId: _chatId,
          acceptance: acceptance.content,
        ),
      );
      count = 0;
    });

    tearDown(() async {
      await a.close();
      await b.close();
      dir.deleteSync(recursive: true);
    });

    /// A message by [from], or a file every third time.
    Future<Object> lock(CryptoCoreService from) async {
      if (++count % 3 != 0) {
        return _dataOf(
          await from.encryptText(chatId: _chatId, text: 'note $count'),
        );
      }
      final plain = File(path.join(dir.path, '$count.txt'))
        ..writeAsStringSync('file $count');
      final job = _dataOf(
        await from.encryptFileForChat(
          chatId: _chatId,
          inputPath: plain.path,
          outputPath: '${plain.path}.fuzz',
        ),
      );
      expect((await job.progressStream.last).isComplete, isTrue);
      return File('${plain.path}.fuzz');
    }

    Future<CryptoCoreLockOrder> orderOf(Object item) async => switch (item) {
          final File file => (await CryptoCoreLockOrder.ofFile(file.path))!,
          _ => CryptoCoreLockOrder.ofText(item as String)!,
        };

    Future<bool> opens(CryptoCoreService by, Object item) async {
      if (item is File) {
        final inbox = Directory(path.join(dir.path, 'inbox'))..createSync();
        final res = await by.decryptFileForChat(
          chatId: _chatId,
          inputPath: item.path,
          outputDirectoryPath: inbox.path,
          keptTag: path.basename(item.path),
        );
        if (res is! CryptoCoreSuccess<CryptoCoreReceivedFile>) return false;
        await res.data.handler!.progressStream.last;
        await by.acknowledge(chatId: _chatId, receipt: res.data.receipt);
        return true;
      }
      final res = await by.decryptText(chatId: _chatId, blob: item as String);
      return res is CryptoCoreSuccess<String>;
    }

    test(
        'messages and files share one count, in the order they were locked, '
        'and it goes on growing through key changes', () async {
      final orders = <CryptoCoreLockOrder>[];
      for (var round = 0; round < 12; round++) {
        for (var i = 0; i < 4; i++) {
          final mine = await lock(a);
          orders.add(await orderOf(mine));
          expect(await opens(b, mine), isTrue);
          expect(await opens(a, await lock(b)), isTrue);
        }
      }
      expect(orders, [...orders]..sort());
      expect(orders.toSet(), hasLength(orders.length));
      expect(orders.first, const CryptoCoreLockOrder(1, 0));
      expect(orders.last.epoch, greaterThan(3));
      for (var i = 1; i < orders.length; i++) {
        final (last, next) = (orders[i - 1], orders[i]);
        expect(
          next.index,
          next.epoch == last.epoch ? last.index + 1 : 0,
          reason: '$last then $next',
        );
      }
    });

    /// Locks [total] items, opens [first] of them in order, then every other
    /// one, and holds what was lost against [CryptoCoreLockOrder.losesSkipped].
    Future<void> expectLimit(
      int total,
      Iterable<int> first, {
      required List<int> lost,
    }) async {
      final items = [for (var i = 0; i < total; i++) await lock(a)];
      final opening = first.toSet();
      expect(
        CryptoCoreLockOrder.losesSkipped(
          received: const [],
          opening: [for (final i in opening) await orderOf(items[i])],
        ),
        lost.isNotEmpty,
      );
      for (final i in opening) {
        expect(await opens(b, items[i]), isTrue, reason: 'item $i');
      }
      final failed = [
        for (var i = 0; i < total; i++)
          if (!opening.contains(i) && !await opens(b, items[i])) i,
      ];
      expect(failed, lost);
    }

    test('40 skipped: all still open', () => expectLimit(41, [40], lost: []));

    test(
      '41 skipped: the oldest is lost',
      () => expectLimit(42, [41], lost: [0]),
    );

    test(
      'smaller gaps add up to the same 40',
      () => expectLimit(44, [21, 43], lost: [0, 1]),
    );

    test(
      '63 behind: still opens',
      () => expectLimit(64, _range(1, 64), lost: []),
    );

    test(
      '64 behind: lost, although only one was skipped',
      () => expectLimit(65, _range(1, 65), lost: [0]),
    );

    test('whenever nothing is announced, nothing is lost: random orders',
        () async {
      final random = Random(20261224);
      for (var round = 0; round < 6; round++) {
        final items = [for (var i = 0; i < 90; i++) await lock(a)];
        final orders = [for (final item in items) await orderOf(item)];
        final received = <int>{};
        var warned = false;
        while (received.length < items.length && !warned) {
          final from = random.nextInt(items.length);
          final batch = [
            for (var i = from; i < min(from + 30, items.length); i++)
              if (!received.contains(i) && random.nextInt(4) > 0) i,
          ];
          warned = CryptoCoreLockOrder.losesSkipped(
            received: [for (final i in received) orders[i]],
            opening: [for (final i in batch) orders[i]],
          );
          if (warned) break;
          for (final i in batch) {
            expect(await opens(b, items[i]), isTrue, reason: 'round $round');
            received.add(i);
          }
        }
        // Until the warning, everything left can still be opened.
        for (var i = 0; i < items.length; i++) {
          if (received.contains(i)) continue;
          expect(await opens(b, items[i]), isTrue, reason: 'round $round: $i');
        }
      }
    });
  });
}
