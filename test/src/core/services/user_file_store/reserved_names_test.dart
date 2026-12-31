import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

/// Two jobs of the app that start together must never write to one file
/// (review of the file queue, finding 4).
void main() {
  late Directory folder;
  String at(String name) => path.join(folder.path, name);

  setUp(() => folder = Directory.systemTemp.createTempSync('reserved_'));
  tearDown(() => folder.deleteSync(recursive: true));

  test('asked for at once, one name is given once, whatever its case',
      () async {
    final given = await Future.wait([
      UserFileNames.reserveOutputPath(at('scan.pdf.fuzz')),
      UserFileNames.reserveOutputPath(at('scan.pdf.fuzz')),
      UserFileNames.reserveOutputPath(at('SCAN.pdf.fuzz')),
    ]);
    expect(
      given.map((taken) => path.basename(taken).toLowerCase()).toSet(),
      {'scan.pdf.fuzz', 'scan (1).pdf.fuzz', 'scan (2).pdf.fuzz'},
    );
    // Whoever does not reserve keeps away from it too.
    expect(
      path.basename(await UserFileNames.uniqueOutputPath(at('scan.pdf.fuzz'))),
      'scan (3).pdf.fuzz',
    );
    given.forEach(UserFileNames.releaseOutputPath);
    expect(
      await UserFileNames.uniqueOutputPath(at('scan.pdf.fuzz')),
      at('scan.pdf.fuzz'),
    );
  });

  test('a file that is there is never taken, reserved or not', () async {
    File(at('a.fuzz')).writeAsStringSync('mine');
    final taken = await UserFileNames.reserveOutputPath(at('a.fuzz'));
    expect(path.basename(taken), 'a (1).fuzz');
    UserFileNames.releaseOutputPath(taken);
    expect(File(at('a.fuzz')).readAsStringSync(), 'mine');
  });
}
