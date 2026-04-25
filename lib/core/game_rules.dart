import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/level_params.dart';
import 'game_state.dart';

/// Rules: tapping the correct lane advances the cursor; wrong lane (or
/// letting the active tile fall past the hit line) ends the game;
/// clearing all rows wins the level.
class PianoTapRules
    extends GameRules<PianoTapLevelParams, PianoTapState, int> {
  const PianoTapRules();

  @override
  PianoTapState applyMove(PianoTapState state, int laneIndex) {
    if (state.isOver) {
      return state;
    }
    final correctLane = state.currentBlackLane;
    final wasCorrect = laneIndex == correctLane;

    if (!wasCorrect) {
      return state.copyWith(
        movesUsed: state.movesUsed + 1,
        isOver: true,
        isWon: false,
        lastTappedLane: laneIndex,
        lastTapWasCorrect: false,
      );
    }

    final nextIndex = state.currentIndex + 1;
    final clearedAll = nextIndex >= state.rows.length;
    return state.copyWith(
      score: state.score + 1,
      movesUsed: state.movesUsed + 1,
      currentIndex: nextIndex,
      isOver: clearedAll,
      isWon: clearedAll,
      lastTappedLane: laneIndex,
      lastTapWasCorrect: true,
    );
  }

  @override
  bool isLegal(PianoTapState state, int laneIndex) {
    if (state.isOver) {
      return false;
    }
    return laneIndex >= 0 && laneIndex < state.numLanes;
  }

  /// The active tile fell past the hit line without being tapped — the
  /// player has missed. Pure end-of-game transition; never mutates input.
  PianoTapState applyTimeout(PianoTapState state) {
    if (state.isOver) {
      return state;
    }
    return state.copyWith(
      isOver: true,
      isWon: false,
      lastTappedLane: -1,
      lastTapWasCorrect: false,
    );
  }
}
