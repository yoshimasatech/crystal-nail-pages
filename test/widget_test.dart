import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_rewriter/main.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NfcRewriterApp());
    await tester.pumpAndSettle();

    expect(find.text('NFC Rewriter'), findsOneWidget);
    expect(find.text('URL書き込み'), findsOneWidget);
    expect(find.text('電話番号書き込み'), findsOneWidget);
    expect(find.text('読み取り'), findsOneWidget);
  });
}
