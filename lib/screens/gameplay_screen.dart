import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/level_params.dart';
import '../core/game_rules.dart';
import '../core/game_state.dart';
import '../core/level_generator.dart';
import '../ds/app_colors.dart';
import '../widgets/gradient_background.dart';
import '../widgets/piano_lane.dart';
import '../widgets/score_card.dart';
import 'game_over_screen.dart';
import 'level_complete_screen.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({required this.initialPhase, super.key});

  final int initialPhase;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin {
  static const _rules = PianoTapRules();
  static const _generator = PianoTapLevelGenerator();

  late ValueNotifier<PianoTapState> _state;
  late PianoTapLevelParams _params;
  late AnimationController _fall;
  bool _hasInteracted = false;

  @override
  void initState() {
    super.initState();
    _params = PianoTapLevelParams.fromPhase(widget.initialPhase);
    _state = ValueNotifier<PianoTapState>(_generator.generate(_params));
    _fall = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _params.tileTravelMs),
    )..addStatusListener(_onFallStatus);
    _fall.forward();
  }

  void _onFallStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final current = _state.value;
    if (current.isOver) return;
    final timed = _rules.applyTimeout(current);
    _state.value = timed;
    _persistAndExit(timed);
  }

  @override
  void dispose() {
    _fall
      ..removeStatusListener(_onFallStatus)
      ..dispose();
    _state.dispose();
    super.dispose();
  }

  void _onLaneTap(int laneIndex) {
    final current = _state.value;
    if (current.isOver) return;
    if (!_hasInteracted) {
      _hasInteracted = true;
    }
    final next = _rules.applyMove(current, laneIndex);
    _state.value = next;
    if (next.isOver) {
      _fall.stop();
      _persistAndExit(next);
      return;
    }
    _fall
      ..stop()
      ..reset()
      ..forward();
  }

  Future<void> _persistAndExit(PianoTapState finished) async {
    final prefs = await SharedPreferences.getInstance();
    final best = prefs.getInt('piano_tap_best_score') ?? 0;
    if (finished.score > best) {
      await prefs.setInt('piano_tap_best_score', finished.score);
    }
    if (finished.isWon) {
      final bestPhase = prefs.getInt('piano_tap_best_phase') ?? 1;
      if (_params.phase + 1 > bestPhase) {
        await prefs.setInt('piano_tap_best_phase', _params.phase + 1);
      }
    }
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (finished.isWon) {
      await navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LevelCompleteScreen(
            phase: _params.phase,
            score: finished.score,
          ),
        ),
      );
    } else {
      await navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => GameOverScreen(
            phase: _params.phase,
            score: finished.score,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: ValueListenableBuilder<PianoTapState>(
          valueListenable: _state,
          builder: (context, state, _) {
            return Column(
              children: [
                _Header(state: state, phase: _params.phase),
                Expanded(
                  child: _Playfield(
                    state: state,
                    fall: _fall,
                    showHint: !_hasInteracted,
                    onTap: _onLaneTap,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state, required this.phase});

  final PianoTapState state;
  final int phase;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: AppColors.text),
          ),
          ScoreCard(label: 'PONTOS', value: '${state.score}'),
          ScoreCard(
            label: 'FASE',
            value: '$phase',
            icon: Icons.flag_rounded,
          ),
        ],
      ),
    );
  }
}

class _Playfield extends StatelessWidget {
  const _Playfield({
    required this.state,
    required this.fall,
    required this.showHint,
    required this.onTap,
  });

  final PianoTapState state;
  final Animation<double> fall;
  final bool showHint;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    final progress = state.totalRows == 0
        ? 0.0
        : (state.currentIndex / state.totalRows).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.background.withValues(alpha: 0.6),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.4),
                  width: 2,
                ),
                color: AppColors.background.withValues(alpha: 0.4),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  children: [
                    AnimatedBuilder(
                      animation: fall,
                      builder: (context, _) => Row(
                        children: List.generate(state.numLanes, (lane) {
                          final upcoming = <int>[];
                          for (var d = 0; d <= 4; d++) {
                            final idx = state.currentIndex + d;
                            if (idx < state.rows.length &&
                                state.rows[idx] == lane) {
                              upcoming.add(d);
                            }
                          }
                          return PianoLane(
                            key: ValueKey<String>('lane_$lane'),
                            laneIndex: lane,
                            upcomingBlackRows: upcoming,
                            fallProgress: fall.value,
                            isCurrentBlack:
                                state.currentBlackLane == lane,
                            justHit: state.lastTapWasCorrect &&
                                state.lastTappedLane == lane,
                            onTap: () => onTap(lane),
                          );
                        }),
                      ),
                    ),
                    if (showHint)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Center(
                            child: AnimatedOpacity(
                              opacity: showHint ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 250),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background
                                      .withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.secondary
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                child: const Text(
                                  'Toque na nota escura',
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${state.rowsRemaining} restantes',
            style: TextStyle(
              color: AppColors.accent.withValues(alpha: 0.85),
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}
