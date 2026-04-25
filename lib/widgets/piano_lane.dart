import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// One vertical lane of the piano playfield. Shows the scrolling tiles
/// (black on top of white) plus an optional hit-glow on the most recent
/// tap. Pure presentation — receives queue + onTap.
class PianoLane extends StatelessWidget {
  const PianoLane({
    required this.laneIndex,
    required this.upcomingBlackRows,
    required this.isCurrentBlack,
    required this.justHit,
    required this.onTap,
    super.key,
  });

  final int laneIndex;

  /// Upcoming queue: each entry is the lane's black-tile distance from the
  /// active row (0 = current, 1 = next). Used to render black tiles
  /// stacked top-to-bottom inside the lane.
  final List<int> upcomingBlackRows;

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
            return Stack(
              children: [
                _laneFrame(),
                for (final dist in upcomingBlackRows)
                  if (dist >= 0 && dist < 4)
                    Positioned(
                      left: 6,
                      right: 6,
                      bottom: dist * tileH,
                      height: tileH - 6,
                      child: _BlackTile(active: dist == 0 && isCurrentBlack),
                    ),
                if (justHit)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: tileH,
                    child: Image.asset(
                      'assets/sprites/hit_glow.png',
                      fit: BoxFit.contain,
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
            width: 1,
          ),
          right: BorderSide(
            color: AppColors.accent.withValues(alpha: 0.18),
            width: 1,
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
