import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_piano_tap/config/level_params.dart';
import 'package:game_piano_tap/core/game_rules.dart';
import 'package:game_piano_tap/core/level_generator.dart';
import 'package:game_piano_tap/main.dart';
import 'package:game_piano_tap/screens/gameplay_screen.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'auricapri_consent_status': 'granted',
      'piano_tap_best_score': 0,
      'piano_tap_best_phase': 1,
    });
  });

  testWidgets('app boots and reaches the home screen', (tester) async {
    await tester.pumpWidget(const GamePianoTapApp());
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();
    expect(find.text('JOGAR'), findsOneWidget);
    expect(find.text('PIANO TAP'), findsOneWidget);
  });

  testWidgets(
    'tapping correct lanes increments the score from 0 to 5',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: GameplayScreen(initialPhase: 1)),
      );
      await tester.pumpAndSettle();

      const gen = PianoTapLevelGenerator();
      const rules = PianoTapRules();
      final params = PianoTapLevelParams.fromPhase(1);
      var state = gen.generate(params);

      for (var i = 0; i < 5; i++) {
        final correct = state.currentBlackLane;
        final laneFinder =
            find.byKey(ValueKey<String>('lane_$correct'));
        expect(laneFinder, findsOneWidget,
            reason: 'lane key not found for lane=$correct');
        await tester.tap(laneFinder, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 80));
        state = rules.applyMove(state, correct);
      }

      expect(
        find.text('5'),
        findsOneWidget,
        reason: 'score should be 5 after five correct taps',
      );
    },
  );

  testWidgets('tapping the wrong lane ends the game', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: GameplayScreen(initialPhase: 1)),
    );
    await tester.pumpAndSettle();

    const gen = PianoTapLevelGenerator();
    final initial = gen.generate(PianoTapLevelParams.fromPhase(1));
    final wrongLane = (initial.currentBlackLane + 1) % initial.numLanes;

    final laneFinder = find.byKey(ValueKey<String>('lane_$wrongLane'));
    expect(laneFinder, findsOneWidget);
    await tester.tap(laneFinder, warnIfMissed: false);
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('FIM DE JOGO'), findsOneWidget);
    expect(find.text('TENTAR DE NOVO'), findsOneWidget);
  });
}
