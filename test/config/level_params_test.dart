import 'package:flutter_test/flutter_test.dart';
import 'package:game_piano_tap/config/level_params.dart';

void main() {
  group('PianoTapLevelParams.fromPhase', () {
    test('phase 1 yields baseline difficulty', () {
      final p = PianoTapLevelParams.fromPhase(1);
      expect(p.phase, 1);
      expect(p.numLanes, 4);
      expect(p.numRows, 18);
      expect(p.tileTravelMs, 900);
    });

    test('higher phase = more rows + faster travel', () {
      final a = PianoTapLevelParams.fromPhase(1);
      final b = PianoTapLevelParams.fromPhase(5);
      expect(b.numRows, greaterThan(a.numRows));
      expect(b.tileTravelMs, lessThan(a.tileTravelMs));
    });

    test('travel time clamps at 280ms even for very high phases', () {
      final p = PianoTapLevelParams.fromPhase(100);
      expect(p.tileTravelMs, 280);
    });

    test('non-positive phase coerces to 1', () {
      expect(PianoTapLevelParams.fromPhase(0).phase, 1);
      expect(PianoTapLevelParams.fromPhase(-3).phase, 1);
    });

    test('seed is deterministic per phase', () {
      expect(
        PianoTapLevelParams.fromPhase(7).seed,
        PianoTapLevelParams.fromPhase(7).seed,
      );
    });

    test('equality + hashCode', () {
      final a = PianoTapLevelParams.fromPhase(3);
      final b = PianoTapLevelParams.fromPhase(3);
      final c = PianoTapLevelParams.fromPhase(4);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
    });
  });
}
