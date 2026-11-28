import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shooting_games/app/theme/arcade_theme.dart';
import 'package:shooting_games/screens/registration/registration_screen.dart';
import 'package:shooting_games/services/theme_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeService.init();
  });

  testWidgets('RegistrationScreen renders title, input, and start button', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.darkTheme,
        home: const RegistrationScreen(),
      ),
    );

    expect(find.text('NAME SHOOTER'), findsOneWidget);
    expect(find.text('Enter Username'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('START GAME'), findsOneWidget);
  });

  testWidgets('A one-letter name is accepted as a target sequence', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.darkTheme,
        home: const RegistrationScreen(),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'A');
    await tester.pump();

    expect(find.text('Ready: A'), findsOneWidget);
  });

  testWidgets('Typing a name displays its normalized target letters', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.darkTheme,
        home: const RegistrationScreen(),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Hunter');
    await tester.pump();

    expect(find.text('Ready: HUNTER'), findsOneWidget);
  });
}
