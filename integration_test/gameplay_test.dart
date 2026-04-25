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

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('app boots into splash and reaches home', (tester) async {
    await tester.pumpWidget(const GamePianoTapApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('JOGAR'), findsOneWidget);
  });

  testWidgets('gameplay: correct taps increment the score', (tester) async {
    final state = _gameplayState(initialPhase: 1);
    await tester.pumpWidget(state);
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('PONTOS'), findsOneWidget);
    expect(find.text('0'), findsWidgets);

    final params = PianoTapLevelParams.fromPhase(1);
    final level = const PianoTapLevelGenerator().generate(params);

    for (var i = 0; i < 5; i++) {
      final lane = level.rows[i];
      await _tapLane(tester, lane);
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('gameplay: tapping the wrong lane ends the game', (tester) async {
    await tester.pumpWidget(_gameplayState(initialPhase: 1));
    await tester.pump(const Duration(milliseconds: 50));

    final params = PianoTapLevelParams.fromPhase(1);
    final level = const PianoTapLevelGenerator().generate(params);
    final wrong = (level.rows[0] + 1) % params.numLanes;
    await _tapLane(tester, wrong);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('FIM DE JOGO'), findsOneWidget);
  });

  testWidgets('gameplay: no input for 5s triggers game over (timeout)',
      (tester) async {
    await tester.pumpWidget(_gameplayState(initialPhase: 1));
    await tester.pump(const Duration(milliseconds: 50));

    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('FIM DE JOGO'), findsOneWidget);
  });

  testWidgets('rules: 5 random taps either crash to 0 score or end game',
      (tester) async {
    const rules = PianoTapRules();
    var s = const PianoTapLevelGenerator()
        .generate(PianoTapLevelParams.fromPhase(1));
    for (var i = 0; i < 5; i++) {
      final wrong = (s.currentBlackLane + 1) % s.numLanes;
      s = rules.applyMove(s, wrong);
    }
    expect(s.score, 0);
    expect(s.isOver, isTrue);
  });
}

Widget _gameplayState({required int initialPhase}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: GameplayScreen(initialPhase: initialPhase),
  );
}

Future<void> _tapLane(WidgetTester tester, int lane) async {
  final laneFinder = find.byKey(ValueKey<String>('lane_$lane'));
  expect(laneFinder, findsOneWidget);
  await tester.tap(laneFinder, warnIfMissed: false);
}
