import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:path/path.dart' as path;

import '../../../helpers/crypto_core_test_init.dart';
import '../../../helpers/published_chat.dart';

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';

T _dataOf<T>(CryptoCoreResponse<T> res) => (res as CryptoCoreSuccess<T>).data;

List<CryptoCoreLockOrder> _items(Iterable<int> indexes, {int epoch = 1}) =>
    [for (final index in indexes) CryptoCoreLockOrder(epoch, index)];

Iterable<int> _range(int from, int to) => [for (var i = from; i < to; i++) i];

List<CryptoCoreLockOrder> _sorted(List<CryptoCoreLockOrder> orders) =>
    CryptoCoreLockOrder.sorted(
      orders,
      orderOf: (order) => order,
      otherwise: (_, __) => 0,
    );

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
        CryptoCoreLockOrder.ofHead(head.sublist(0, 38)),
        const CryptoCoreLockOrder(1, 1),
      );
      expect(CryptoCoreLockOrder.ofHead(head.sublist(0, 37)), isNull);
    });

    test('what the published app 1.1.7 really sent: ratchet key and index', () {
      const theirRun = '1ebfa02b2ef69de6ac89fb70a05d00ed'
          '2dc6d44bc1437910df285128dee5d010';
      expect(
        CryptoCoreLockOrder.ofText(publishedText('pending_a5.txt')),
        const CryptoCoreLockOrder.unprotected(theirRun, 0),
      );
      final file = bytes(
        File('documents/security/vectors/published_1_1_7/'
                'pending_file_a_to_b.hex')
            .readAsStringSync()
            .replaceAll(RegExp(r'\s'), ''),
      );
      expect(
        CryptoCoreLockOrder.ofHead(file),
        const CryptoCoreLockOrder.unprotected(theirRun, 1),
      );
      // Every head that is too short says nothing, and none throws.
      for (var length = 0; length < 70; length++) {
        expect(CryptoCoreLockOrder.ofHead(file.sublist(0, length)), isNull);
      }
      expect(
        CryptoCoreLockOrder.ofText(publishedText('pending_b3.txt'))!.run,
        isNot(theirRun),
      );
    });

    test('bytes that only look like an Olm message say nothing', () {
      final head = [0x46, 0x55, 0x5A, 0x5A, 1, 3, 1, 3, 0x0A, 32];
      final key = List.filled(32, 7);
      for (final rest in <List<int>>[
        [],
        [...key],
        [...key, 0x10],
        [...key, 0x10, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF],
        [...key.take(31), 0x10, 1],
        [...key, 0x0A, 1, 1, 0x10, 1],
        [...key, 0x13, 1],
      ]) {
        expect(CryptoCoreLockOrder.ofHead([...head, ...rest]), isNull);
      }
      expect(
        CryptoCoreLockOrder.ofHead([...head, ...key, 0x10, 0x85, 0x01]),
        CryptoCoreLockOrder.unprotected('07' * 32, 133),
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

    test(
        'runs without quantum protection: each for itself, and before every '
        'protected one', () {
      List<CryptoCoreLockOrder> run(String key, Iterable<int> indexes) => [
            for (final index in indexes)
              CryptoCoreLockOrder.unprotected(key, index),
          ];
      bool old(
        List<CryptoCoreLockOrder> received,
        List<CryptoCoreLockOrder> opening,
      ) =>
          CryptoCoreLockOrder.losesSkipped(
            received: received,
            opening: opening,
          );
      expect(old([], run('a', [40])), isFalse);
      expect(old([], run('a', [41])), isTrue);
      final twoRuns = run('a', [40])..addAll(run('b', [40]));
      expect(old([], twoRuns), isFalse);
      // Index 5 is missing: 63 later items may open, not 64.
      final gap = run('a', [..._range(0, 5), 6]);
      expect(old(gap, _items(_range(0, 62))), isFalse);
      expect(old(gap, _items(_range(0, 63))), isTrue);
      // Which of two such runs is older nobody can say.
      expect(old(gap, run('b', _range(0, 100))), isFalse);
      // The acceptance was index 0 of the first run.
      const pairing = CryptoCoreLockOrder.unprotected;
      expect(
        old([], [
          for (var i = 1; i < 100; i++) pairing('a', i, isInPairingRun: true),
        ]),
        isFalse,
      );
    });

    test('the order: without a place, then run by run, then the protected', () {
      final items = <(String, CryptoCoreLockOrder?)>[
        ('e2-0', const CryptoCoreLockOrder(2, 0)),
        ('e1-7', const CryptoCoreLockOrder(1, 7)),
        ('a-9', const CryptoCoreLockOrder.unprotected('kb', 9)),
        ('b-1', const CryptoCoreLockOrder.unprotected('ka', 1)),
        ('c-2', const CryptoCoreLockOrder.unprotected('kb', 2)),
        ('none', null),
        ('e1-3', const CryptoCoreLockOrder(1, 3)),
      ];
      expect(
        CryptoCoreLockOrder.sorted(
          items,
          orderOf: (item) => item.$2,
          otherwise: (a, b) => a.$1.compareTo(b.$1),
        ).map((item) => item.$1),
        ['none', 'c-2', 'a-9', 'b-1', 'e1-3', 'e1-7', 'e2-0'],
      );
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
      expect(orders, _sorted([...orders]..shuffle()));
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
      // 540 things through the real core: close to the usual 30 seconds.
    }, timeout: const Timeout(Duration(minutes: 3)),);
  });
}
