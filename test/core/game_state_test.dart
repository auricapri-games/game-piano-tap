import 'package:flutter_test/flutter_test.dart';
import 'package:game_piano_tap/config/level_params.dart';
import 'package:game_piano_tap/core/level_generator.dart';

void main() {
  group('PianoTapState', () {
    const gen = PianoTapLevelGenerator();

    test('rowsRemaining + currentBlackLane track the cursor', () {
      final s = gen.generate(PianoTapLevelParams.fromPhase(1));
      expect(s.rowsRemaining, s.totalRows);
      expect(s.currentBlackLane, s.rows[0]);
    });

    test('copyWith preserves immutable fields', () {
      final s = gen.generate(PianoTapLevelParams.fromPhase(1));
      final copy = s.copyWith(score: 9, currentIndex: 3);
      expect(copy.score, 9);
      expect(copy.currentIndex, 3);
      expect(copy.rows, s.rows);
      expect(copy.numLanes, s.numLanes);
      expect(copy.phase, s.phase);
    });

    test('isLost reflects isOver && !isWon', () {
      final s = gen.generate(PianoTapLevelParams.fromPhase(1));
      final lost = s.copyWith(isOver: true, isWon: false);
      expect(lost.isLost, isTrue);
      final won = s.copyWith(isOver: true, isWon: true);
      expect(won.isLost, isFalse);
    });

    test('currentBlackLane is -1 once cursor is past the last row', () {
      final s = gen.generate(PianoTapLevelParams.fromPhase(1));
      final ended = s.copyWith(currentIndex: s.totalRows);
      expect(ended.currentBlackLane, -1);
    });
  });
}
