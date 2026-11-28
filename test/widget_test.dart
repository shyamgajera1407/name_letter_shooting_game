import 'package:flutter_test/flutter_test.dart';
import 'package:shooting_games/app/app.dart';

void main() {
  testWidgets('App smoke test loads without crashing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NameShooterApp(hasProfile: false));
    expect(find.byType(NameShooterApp), findsOneWidget);
  });
}
