import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// One vertical lane of the piano playfield.
///
/// Renders falling black tiles and an optional hit-glow on a recent tap.
/// Pure presentation: receives the queue of upcoming distances + the
/// current fall progress and onTap callback.
class PianoLane extends StatelessWidget {
  const PianoLane({
    required this.laneIndex,
    required this.upcomingBlackRows,
    required this.fallProgress,
    required this.isCurrentBlack,
    required this.justHit,
    required this.onTap,
    super.key,
  });

  final int laneIndex;

  /// Distances of upcoming black tiles from the active row (0 = active,
  /// 1 = next, ...). Used to position falling tiles within the lane.
  final List<int> upcomingBlackRows;

  /// 0..1 fall progress for the current row. 0 = tile entered the queue;
  /// 1 = tile has fallen one slot worth (timeout/miss imminent).
  final double fallProgress;

  final bool isCurrentBlack;
  final bool justHit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final laneH = constraints.maxHeight;
            final tileH = laneH / 4;
            final delta = fallProgress.clamp(0.0, 1.0) * tileH;
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                _laneFrame(),
                ...upcomingBlackRows.where((d) => d >= 0 && d <= 4).map(
                      (d) => Positioned(
                        left: 6,
                        right: 6,
                        top: (3 - d) * tileH + delta,
                        height: tileH - 6,
                        child: _BlackTile(
                          active: d == 0 && isCurrentBlack,
                        ),
                      ),
                    ),
                if (justHit)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: tileH,
                    child: IgnorePointer(
                      child: Image.asset(
                        'assets/sprites/hit_glow.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 4,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.45),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withValues(alpha: 0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _laneFrame() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.06),
        border: Border(
          left: BorderSide(
            color: AppColors.accent.withValues(alpha: 0.18),
          ),
          right: BorderSide(
            color: AppColors.accent.withValues(alpha: 0.18),
          ),
        ),
      ),
    );
  }
}

class _BlackTile extends StatelessWidget {
  const _BlackTile({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.secondary.withValues(alpha: 0.7),
                  blurRadius: 18,
                ),
              ]
            : const [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          'assets/sprites/tile_black.png',
          fit: BoxFit.fill,
        ),
      ),
    );
  }
}
