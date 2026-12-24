import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the desktop plugin (`desktop_drop`) reports for files over the
/// window. It names them only once they are dropped.
Future<void> _tell(WidgetTester tester, String method, Object? arguments) =>
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'desktop_drop',
      const StandardMethodCodec()
          .encodeMethodCall(MethodCall(method, arguments)),
      (_) {},
    );

Future<void> dragOver(WidgetTester tester) =>
    _tell(tester, 'entered', [100.0, 100.0]);

Future<void> dragAway(WidgetTester tester) => _tell(tester, 'exited', null);

Future<void> drop(WidgetTester tester, List<String> filePaths) async {
  await dragOver(tester);
  await _tell(tester, 'performOperation', filePaths);
}
