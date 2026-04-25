import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:flutter/foundation.dart';

/// Immutable Piano Tap state.
///
/// The world is a vertical column of [rows]; each row contains exactly one
/// black-tile lane index (0..numLanes-1). The active row is always
/// `rows[currentIndex]` — the player must tap that lane to advance.
@immutable
class PianoTapState extends GameState {
  const PianoTapState({
    required super.phase,
    required super.score,
    required super.movesUsed,
    required super.isOver,
    required super.isWon,
    required this.rows,
    required this.currentIndex,
    required this.numLanes,
    required this.lastTappedLane,
    required this.lastTapWasCorrect,
  });

  final List<int> rows;
  final int currentIndex;
  final int numLanes;
  final int lastTappedLane;
  final bool lastTapWasCorrect;

  int get rowsRemaining => rows.length - currentIndex;
  int get totalRows => rows.length;
  int get currentBlackLane =>
      (currentIndex >= 0 && currentIndex < rows.length)
          ? rows[currentIndex]
          : -1;

  PianoTapState copyWith({
    int? score,
    int? movesUsed,
    bool? isOver,
    bool? isWon,
    int? currentIndex,
    int? lastTappedLane,
    bool? lastTapWasCorrect,
  }) {
    return PianoTapState(
      phase: phase,
      score: score ?? this.score,
      movesUsed: movesUsed ?? this.movesUsed,
      isOver: isOver ?? this.isOver,
      isWon: isWon ?? this.isWon,
      rows: rows,
      currentIndex: currentIndex ?? this.currentIndex,
      numLanes: numLanes,
      lastTappedLane: lastTappedLane ?? this.lastTappedLane,
      lastTapWasCorrect: lastTapWasCorrect ?? this.lastTapWasCorrect,
    );
  }
}
