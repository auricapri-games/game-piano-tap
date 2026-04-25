import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/cta_button.dart';
import '../widgets/gradient_background.dart';
import '../widgets/score_card.dart';
import 'gameplay_screen.dart';

class GameOverScreen extends StatelessWidget {
  const GameOverScreen({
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
              Image.asset(
                'assets/sprites/piano_mascot.png',
                width: 140,
                height: 140,
              ),
              const SizedBox(height: 12),
              Text(
                'FIM DE JOGO',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Tocou na nota errada!',
                style: TextStyle(
                  color: AppColors.accent.withValues(alpha: 0.85),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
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
                label: 'TENTAR DE NOVO',
                icon: Icons.refresh_rounded,
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => GameplayScreen(initialPhase: phase),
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
