import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shooting_games/app/theme/arcade_theme.dart';
import 'package:shooting_games/screens/home/home_screen.dart';
import 'package:shooting_games/services/theme_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeService.init();
  });

  testWidgets(
    'HomeScreen renders title, play button, and does not show target letters',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: ArcadeTheme.darkTheme, home: const HomeScreen()),
      );

      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('NAME SHOOTER'), findsOneWidget);
      expect(find.text('PLAY NOW'), findsOneWidget);
      expect(find.text('Survival'), findsOneWidget);
      expect(find.text('Bombs & Bonus'), findsOneWidget);
      expect(find.textContaining('MISSION TARGETS:'), findsNothing);
    },
  );

  testWidgets(
    'Tapping profile avatar opens right drawer with settings and Log Out button',
    (tester) async {
      // Set test viewport size large enough to avoid any clipping
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(theme: ArcadeTheme.darkTheme, home: const HomeScreen()),
      );

      await tester.pump(const Duration(milliseconds: 300));

      // Tap top app bar to open right-side slider drawer
      await tester.tap(find.byKey(const Key('home_top_app_bar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('PROFILE & SETTINGS'), findsOneWidget);
      expect(find.text('PREFERENCES'), findsOneWidget);
      expect(find.byKey(const Key('drawer_logout_button')), findsOneWidget);

      // Tap Log Out to test confirmation dialog
      await tester.tap(find.byKey(const Key('drawer_logout_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('dialog_cancel_button')), findsOneWidget);
      expect(
        find.text(
          'Are you sure you want to log out? You will return to the registration screen.',
        ),
        findsOneWidget,
      );

      // Dismiss dialog by tapping Cancel
      await tester.tap(find.byKey(const Key('dialog_cancel_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('dialog_cancel_button')), findsNothing);
    },
  );
}
