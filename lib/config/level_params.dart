import 'package:auricapri_engine/auricapri_engine.dart';

/// Per-phase parameters for Piano Tap. ZERO hardcoded levels — phases
/// emerge from this single function.
class PianoTapLevelParams extends LevelParams {
  const PianoTapLevelParams({
    required super.phase,
    required super.seed,
    required this.numLanes,
    required this.numRows,
    required this.tileTravelMs,
  });

  /// Build params from a 1-indexed phase. Phase 1 = first level the
  /// player sees. Difficulty = more rows + slightly faster animation.
  factory PianoTapLevelParams.fromPhase(int phase) {
    final p = phase < 1 ? 1 : phase;
    final lanes = 4;
    final rows = 18 + (p - 1) * 4;
    final travelMs = (900 - (p - 1) * 35).clamp(280, 900);
    return PianoTapLevelParams(
      phase: p,
      seed: p * 7919,
      numLanes: lanes,
      numRows: rows,
      tileTravelMs: travelMs,
    );
  }

  /// Number of vertical lanes (columns).
  final int numLanes;

  /// Total rows the player must clear to complete the phase.
  final int numRows;

  /// Visual travel-time per tile in milliseconds (cosmetic, not logic).
  final int tileTravelMs;

  @override
  bool operator ==(Object other) =>
      other is PianoTapLevelParams &&
      other.phase == phase &&
      other.seed == seed &&
      other.numLanes == numLanes &&
      other.numRows == numRows &&
      other.tileTravelMs == tileTravelMs;

  @override
  int get hashCode =>
      Object.hash(phase, seed, numLanes, numRows, tileTravelMs);
}
