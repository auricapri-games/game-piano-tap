import 'package:flutter_test/flutter_test.dart';
import 'package:game_piano_tap/config/level_params.dart';
import 'package:game_piano_tap/core/level_generator.dart';

void main() {
  group('PianoTapLevelGenerator', () {
    const gen = PianoTapLevelGenerator();

    test('generates the right number of rows', () {
      final p = PianoTapLevelParams.fromPhase(1);
      final s = gen.generate(p);
      expect(s.rows.length, p.numRows);
    });

    test('every row lane is in [0, numLanes)', () {
      final p = PianoTapLevelParams.fromPhase(3);
      final s = gen.generate(p);
      for (final lane in s.rows) {
        expect(lane >= 0 && lane < p.numLanes, isTrue);
      }
    });

    test('initial state is fresh — score 0, not over', () {
      final s = gen.generate(PianoTapLevelParams.fromPhase(1));
      expect(s.score, 0);
      expect(s.movesUsed, 0);
      expect(s.isOver, isFalse);
      expect(s.isWon, isFalse);
      expect(s.currentIndex, 0);
    });

    test('determinism — same phase produces same rows', () {
      final p = PianoTapLevelParams.fromPhase(9);
      final a = gen.generate(p);
      final b = gen.generate(p);
      expect(a.rows, b.rows);
    });

    test('no two consecutive rows share the same lane (anti-cheese)', () {
      final p = PianoTapLevelParams.fromPhase(2);
      final s = gen.generate(p);
      for (var i = 1; i < s.rows.length; i++) {
        expect(s.rows[i] == s.rows[i - 1], isFalse,
            reason: 'rows[$i] == rows[${i - 1}]');
      }
    });

    test('validateSolvable: 1000 phases all solvable by construction', () {
      for (var phase = 1; phase <= 1000; phase++) {
        final s = gen.generate(PianoTapLevelParams.fromPhase(phase));
        expect(gen.validateSolvable(s), isTrue,
            reason: 'phase $phase not solvable');
      }
    });
  });
}
