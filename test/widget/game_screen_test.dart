import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shooting_games/app/theme/arcade_theme.dart';
import 'package:shooting_games/screens/game/game_screen.dart';
import 'package:shooting_games/services/theme_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeService.init();
  });

  testWidgets(
    'GameScreen renders HUD, hearts, and in-game settings modal in Dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: ArcadeTheme.darkTheme,
          home: const GameScreen(initialMode: 'nameOrder'),
        ),
      );

      // Pump frames to initialize Flame game
      await tester.pump(const Duration(milliseconds: 300));

      // Verify HUD elements
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
      expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));

      // Tap in-game settings button
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify in-game settings modal sheet
      expect(find.text('MISSION SETTINGS'), findsOneWidget);
      expect(find.text('Sound Effects'), findsOneWidget);
      expect(find.text('Background Music'), findsOneWidget);
      expect(find.text('Phone Vibration'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);

      // Tap Resume to close modal
      await tester.tap(find.text('Resume'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('MISSION SETTINGS'), findsNothing);
    },
  );

  testWidgets(
    'GameScreen renders in Light mode with 15 Shots mode and tap-to-shoot HUD',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: ArcadeTheme.lightTheme,
          home: const GameScreen(initialMode: 'random15'),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('15 / 15 SHOTS'), findsOneWidget);
      expect(find.text('TARGET: '), findsOneWidget);
    },
  );

  testWidgets(
    'GameScreen renders Bomb & Bonus Survival HUD legend and hearts',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: ArcadeTheme.darkTheme,
          home: const GameScreen(initialMode: 'bombSurvival'),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));
      expect(find.text('+25'), findsOneWidget);
      expect(find.text('+1 LIFE'), findsOneWidget);
      expect(find.text('BOMB -1 LIFE'), findsOneWidget);
    },
  );
}
