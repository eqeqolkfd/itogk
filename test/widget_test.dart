import 'package:flutter_test/flutter_test.dart';

import 'package:prct9k/main.dart';

void main() {
  testWidgets('App shows auth screen by default', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Авторизация'), findsOneWidget);
    expect(find.text('Войти'), findsOneWidget);
  });
}
