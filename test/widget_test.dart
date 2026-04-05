// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_app/main.dart';

void main() {
  testWidgets('SPARK açılışta Splash ve onboarding akışı', (WidgetTester tester) async {
    await tester.pumpWidget(const SparkApp());

    // Splash ekranında SPARK metni görünmeli.
    expect(find.text('SPARK'), findsOneWidget);

    // 2 saniye sonra onboarding'e geçmeli (timer + animasyon tamamlanır).
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Gerçek Bağlantılar'), findsOneWidget);
  });
}
