import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nfc_rewriter/main.dart' as app;

Future<void> saveScreenshot(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String name,
) async {
  await tester.pumpAndSettle();

  final renderObject = tester.binding.renderViews.first;
  final layer = renderObject.debugLayer as OffsetLayer;
  final image = await layer.toImage(renderObject.paintBounds);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final bytes = byteData!.buffer.asUint8List();

  final file = File('/Users/jeong/cc-companywork/nfc_rewriter/screenshots/ipad_$name.png');
  await file.writeAsBytes(bytes);
  debugPrint('Screenshot saved: ${file.path}');
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Take app screenshots', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // 1. Home screen
    await saveScreenshot(binding, tester, '01_home');

    // 2. URL input screen
    await tester.tap(find.text('URL書き込み'));
    await tester.pumpAndSettle();
    await saveScreenshot(binding, tester, '02_url_input');

    // 3. Back to home
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 4. Phone input screen
    await tester.tap(find.text('電話番号書き込み'));
    await tester.pumpAndSettle();
    await saveScreenshot(binding, tester, '03_phone_input');

    // 5. Back to home
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 6. NFC read screen
    await tester.tap(find.text('読み取り'));
    await tester.pumpAndSettle();
    await saveScreenshot(binding, tester, '04_nfc_scan');
  });
}
