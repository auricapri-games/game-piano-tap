import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/level_params.dart';
import 'game_state.dart';

/// Generates a Piano Tap level. Solvability by construction: every row is
/// a single legal lane index in [0, numLanes), and the player always has
/// exactly one correct tap per row, so the level is always completable.
class PianoTapLevelGenerator
    extends LevelGenerator<PianoTapLevelParams, PianoTapState> {
  const PianoTapLevelGenerator();

  @override
  PianoTapState generate(PianoTapLevelParams params) {
    final rng = SeededRandom(params.seed);
    final rows = <int>[];
    var lastLane = -1;
    for (var i = 0; i < params.numRows; i++) {
      var lane = rng.nextInt(params.numLanes);
      if (lane == lastLane && params.numLanes > 1) {
        lane = (lane + 1) % params.numLanes;
      }
      rows.add(lane);
      lastLane = lane;
    }
    return PianoTapState(
      phase: params.phase,
      score: 0,
      movesUsed: 0,
      isOver: false,
      isWon: false,
      rows: List.unmodifiable(rows),
      currentIndex: 0,
      numLanes: params.numLanes,
      lastTappedLane: -1,
      lastTapWasCorrect: false,
    );
  }

  @override
  bool validateSolvable(PianoTapState state) {
    if (state.rows.isEmpty) {
      return false;
    }
    for (final lane in state.rows) {
      if (lane < 0 || lane >= state.numLanes) {
        return false;
      }
    }
    return true;
  }
}
