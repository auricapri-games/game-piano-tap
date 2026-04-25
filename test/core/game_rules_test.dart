import 'package:flutter_test/flutter_test.dart';
import 'package:game_piano_tap/config/level_params.dart';
import 'package:game_piano_tap/core/game_rules.dart';
import 'package:game_piano_tap/core/level_generator.dart';

void main() {
  group('PianoTapRules', () {
    const rules = PianoTapRules();
    const gen = PianoTapLevelGenerator();

    test('correct tap advances cursor + increments score', () {
      var s = gen.generate(PianoTapLevelParams.fromPhase(1));
      final correct = s.currentBlackLane;
      s = rules.applyMove(s, correct);
      expect(s.score, 1);
      expect(s.currentIndex, 1);
      expect(s.isOver, isFalse);
      expect(s.lastTapWasCorrect, isTrue);
      expect(s.lastTappedLane, correct);
    });

    test('wrong tap ends the game with a loss', () {
      var s = gen.generate(PianoTapLevelParams.fromPhase(1));
      final wrong = (s.currentBlackLane + 1) % s.numLanes;
      s = rules.applyMove(s, wrong);
      expect(s.isOver, isTrue);
      expect(s.isWon, isFalse);
      expect(s.score, 0);
      expect(s.lastTapWasCorrect, isFalse);
    });

    test('tapping all correct rows wins the level', () {
      var s = gen.generate(PianoTapLevelParams.fromPhase(1));
      while (!s.isOver) {
        s = rules.applyMove(s, s.currentBlackLane);
      }
      expect(s.isWon, isTrue);
      expect(s.score, s.totalRows);
    });

    test('moves on a finished state are no-ops', () {
      var s = gen.generate(PianoTapLevelParams.fromPhase(1));
      final wrong = (s.currentBlackLane + 1) % s.numLanes;
      s = rules.applyMove(s, wrong);
      expect(s.isOver, isTrue);
      final after = rules.applyMove(s, s.currentBlackLane);
      expect(identical(s, after), isTrue);
    });

    test('isLegal accepts any in-range lane while live', () {
      final s = gen.generate(PianoTapLevelParams.fromPhase(1));
      expect(rules.isLegal(s, 0), isTrue);
      expect(rules.isLegal(s, s.numLanes - 1), isTrue);
      expect(rules.isLegal(s, -1), isFalse);
      expect(rules.isLegal(s, s.numLanes), isFalse);
    });

    test('isLegal returns false on a finished state', () {
      var s = gen.generate(PianoTapLevelParams.fromPhase(1));
      final wrong = (s.currentBlackLane + 1) % s.numLanes;
      s = rules.applyMove(s, wrong);
      expect(rules.isLegal(s, 0), isFalse);
    });

    test('applyTimeout ends the game without changing the score', () {
      final fresh = gen.generate(PianoTapLevelParams.fromPhase(1));
      final timed = rules.applyTimeout(fresh);
      expect(timed.isOver, isTrue);
      expect(timed.isWon, isFalse);
      expect(timed.score, fresh.score);
      expect(timed.lastTapWasCorrect, isFalse);
    });

    test('applyTimeout on a finished state is a no-op', () {
      var s = gen.generate(PianoTapLevelParams.fromPhase(1));
      final wrong = (s.currentBlackLane + 1) % s.numLanes;
      s = rules.applyMove(s, wrong);
      final after = rules.applyTimeout(s);
      expect(identical(s, after), isTrue);
    });
  });
}
