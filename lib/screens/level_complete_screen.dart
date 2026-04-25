import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/cta_button.dart';
import '../widgets/gradient_background.dart';
import '../widgets/score_card.dart';
import 'gameplay_screen.dart';

class LevelCompleteScreen extends StatelessWidget {
  const LevelCompleteScreen({
    required this.phase,
    required this.score,
    super.key,
  });

  final int phase;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.secondary,
                size: 80,
              ),
              const SizedBox(height: 8),
              Text(
                'FASE\nCONCLUÍDA',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScoreCard(label: 'PONTOS', value: '$score'),
                  const SizedBox(width: 12),
                  ScoreCard(
                    label: 'FASE',
                    value: '$phase',
                    icon: Icons.flag_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 36),
              CtaButton(
                label: 'PRÓXIMA FASE',
                icon: Icons.skip_next_rounded,
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        GameplayScreen(initialPhase: phase + 1),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              GhostButton(
                label: 'Voltar para o Menu',
                icon: Icons.home_rounded,
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
