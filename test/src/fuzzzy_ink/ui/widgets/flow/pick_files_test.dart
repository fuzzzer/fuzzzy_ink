import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../../../helpers/many_files_harness.dart';
import '../../../../../helpers/redesign_harness.dart';

/// The iPhone's picker as it is (file_picker 8.3.7): every file is put at
/// `tmp/<name>`, and one of the same name takes its place.
class _PhonePicker extends FilePicker {
  _PhonePicker(this.harness);

  final ManyFilesHarness harness;

  /// Name and content of what the person picks next.
  List<(String, String)> next = [];

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    return FilePickerResult([
      for (final (name, content) in next)
        PlatformFile(
          name: name,
          size: content.length,
          path: harness.picked(name, content),
        ),
    ]);
  }
}

void main() {
  late ManyFilesHarness h;
  late _PhonePicker picker;

  setUp(() {
    h = ManyFilesHarness(isPhone: true);
    picker = _PhonePicker(h);
    FilePicker.platform = picker;
    sl.safeRegisterSingleton<UserFileStore>(h.store);
  });

  tearDown(() async {
    sl.unregister<UserFileStore>();
    await h.dispose();
  });

  Future<List<String>> pick(
    WidgetTester tester,
    List<(String, String)> files,
  ) async {
    picker.next = files;
    late BuildContext context;
    await pumpRedesign(
      tester,
      Builder(
        builder: (built) {
          context = built;
          return const SizedBox();
        },
      ),
    );
    return (await tester.runAsync(() => pickFilePaths(context)))!;
  }

  testWidgets(
      'a second file of the same name does not take the place of the first: '
      'both are listed with their own content', (tester) async {
    final first = await pick(tester, [('scan.pdf', 'contract A')]);
    final second = await pick(tester, [('scan.pdf', 'contract B')]);
    await tester.runAsync(() async {
      final list = h.filesFlow();
      await list.addFiles(first);
      await list.addFiles(second);
      expect(list.state.repeatedCount, 0);
      expect(
        list.state.files.map(
          (file) => File(file.file.filePath).readAsStringSync(),
        ),
        ['contract A', 'contract B'],
      );
      await list.close();
    });
    expect([...first, ...second].map((p) => File(p).existsSync()), [
      false,
      false,
    ]);
  });

  testWidgets(
      'two different acceptances, both named as the app names them, are two '
      'and warn', (tester) async {
    when(
      () => h.crypto.checkAcceptance(
        chatId: any(named: 'chatId'),
        acceptance: any(named: 'acceptance'),
      ),
    ).thenAnswer((_) async => const CryptoCoreSuccess(null));
    const name = 'fuzzzy-ink-acceptance.fuzz';
    h.isText(name, CryptoCorePeekKind.acceptance, chatId: lukaId);
    final first = await pick(tester, [(name, 'Fuzz/AgE')]);
    final second = await pick(tester, [(name, 'Fuzz/AgF')]);
    await tester.runAsync(() async {
      final list = h.filesFlow();
      await list.addFiles(first);
      await list.addFiles(second);
      expect(
        list.state.files.map(
          (file) => (file.recognition! as RecognisedReply).acceptance,
        ),
        unorderedEquals(['Fuzz/AgE', 'Fuzz/AgF']),
      );
      expect(
        list.state.files.map((file) => file.isRivalReply),
        [true, true],
      );
      expect(await list.pairingRoute(list.state.files.first.key), isNull);
      await list.close();
    });
  });

  testWidgets(
      'files of one name in a single pick are lost before the app sees them: '
      'it says so', (tester) async {
    final picked = await pick(
      tester,
      [('scan.pdf', 'A'), ('scan.pdf', 'B'), ('other.pdf', 'C')],
    );
    expect(picked.map(path.basename), ['scan.pdf', 'other.pdf']);
    await tester.pump();
    expect(
      find.text('Two files had the same name, so only one arrived. Pick the '
          'other one again.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
