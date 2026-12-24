import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../../../helpers/many_files_harness.dart';

/// What a dropped or chosen file is, before anything is spent. The rules for
/// each kind are pinned where they always were, in `open_flow_cubit_test`.
void main() {
  late ManyFilesHarness h;

  setUp(() => h = ManyFilesHarness());
  tearDown(() => h.dispose());

  test(
      'content decides, not the name: a renamed .fuzz is still locked, and '
      'an ordinary file named .fuzz is still ordinary', () async {
    h.isFrom(nino, 'holiday.jpg');
    final renamed = await h.recognition.recogniseIncoming(h.own('holiday.jpg'));
    expect((renamed.recognition! as RecognisedChatFile).chat, nino);
    expect(renamed.isOrdinary, isFalse);

    final ordinary =
        await h.recognition.recogniseIncoming(h.own('notes.fuzz', 'hello'));
    expect(ordinary.isOrdinary, isTrue);
    expect(ordinary.isOnlyNamedLocked, isTrue);
    expect(ordinary.size, 5);
  });

  test(
      'when the core cannot look, the name is the fallback: a .fuzz is never '
      'offered for locking', () async {
    h.peekFailures['a.fuzz'] = CryptoCoreFailureType.storeLocked;
    h.peekFailures['a.jpg'] = CryptoCoreFailureType.storeLocked;
    final locked = await h.recognition.recogniseIncoming(h.own('a.fuzz'));
    expect(
      (locked.recognition! as RecognisedProblem).problem,
      OpenProblem.failed,
    );
    final ordinary = await h.recognition.recogniseIncoming(h.own('a.jpg'));
    expect(ordinary.isOrdinary, isTrue);
  });

  test(
      'a folder, a file that is gone, one that cannot be read, and content '
      'an Android drop only names: each says so and the core is not asked',
      () async {
    final folder = Directory(path.join(h.root.path, 'Holiday'))..createSync();
    final closed = h.own('closed.pdf');
    Process.runSync('chmod', ['000', closed]);
    addTearDown(() => Process.runSync('chmod', ['600', closed]));

    for (final (filePath, setback) in [
      (folder.path, FileSetback.folder),
      (path.join(h.root.path, 'gone.pdf'), FileSetback.missing),
      if (!Platform.isWindows) (closed, FileSetback.unreadable),
      ('content://media/external/42', FileSetback.unreadable),
    ]) {
      final file = await h.recognition.recogniseIncoming(filePath);
      expect(file.setback, setback, reason: filePath);
      expect(file.isOrdinary, isFalse);
    }
    verifyNever(
      () => h.crypto.peekFile(
        inputPath: any(named: 'inputPath'),
        chatIds: any(named: 'chatIds'),
      ),
    );
  });

  test(
    'one file under two paths, and one named twice, is one file',
    () async {
      final photo = h.own('photo.jpg');
      final link = Link(path.join(h.root.path, 'link.jpg'))..createSync(photo);
      final (:files, :repeated) =
          await h.recognition.recogniseFiles([photo, link.path, photo]);
      expect(files.map((file) => file.name), ['photo.jpg']);
      expect(repeated, [link.path, photo]);

      final again = await h.recognition
          .recogniseFiles([photo], known: {files.single.key});
      expect(again.files, isEmpty);
      expect(again.repeated, [photo]);
    },
    testOn: '!windows',
  );

  test('several come back in the order of their names, numbers as numbers',
      () async {
    final (:files, repeated: _) = await h.recognition.recogniseFiles([
      for (final name in ['scan 10.pdf', 'Scan 2.pdf', 'b.txt', 'scan 1.pdf'])
        h.own(name),
    ]);
    expect(
      files.map((file) => file.name),
      ['b.txt', 'scan 1.pdf', 'Scan 2.pdf', 'scan 10.pdf'],
    );
  });

  test(
      'two different valid replies to one invite rival each other; the same '
      'one twice, or a forged one, does not', () async {
    RecognisedReply reply(String text) =>
        RecognisedReply(chat: luka, acceptance: text);
    when(
      () => h.crypto.checkAcceptance(
        chatId: any(named: 'chatId'),
        acceptance: any(named: 'acceptance'),
      ),
    ).thenAnswer(
      (call) async => call.namedArguments[#acceptance] == 'Fuzz/forged'
          ? const CryptoCoreFailure(CryptoCoreFailureType.invalidSignature)
          : const CryptoCoreSuccess(null),
    );
    final (one, other) = (reply('Fuzz/one'), reply('Fuzz/other'));
    expect(await h.recognition.rivalReplies([one, other]), [one, other]);
    expect(
      await h.recognition.rivalReplies([one, reply(' Fuzz/o\nne')]),
      isEmpty,
    );
    expect(
      await h.recognition.rivalReplies([one, reply('Fuzz/forged')]),
      isEmpty,
    );
  });

  test('a listed file never puts its name in a log', () async {
    final file = await h.recognition.recogniseIncoming(h.own('secret.pdf'));
    expect('$file', isNot(contains('secret')));
  });
}
