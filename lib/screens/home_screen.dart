import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../widgets/cta_button.dart';
import '../widgets/gradient_background.dart';
import '../widgets/score_card.dart';
import 'gameplay_screen.dart';
import 'legal_screen.dart';
import 'level_select_screen.dart';
import 'remove_ads_screen.dart';
import 'settings_screen.dart';

const String _kBestScoreKey = 'piano_tap_best_score';
const String _kBestPhaseKey = 'piano_tap_best_phase';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _bestScore = 0;
  int _bestPhase = 1;

  @override
  void initState() {
    super.initState();
    _loadBest();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await ConsentService.ensureConsent(context);
    });
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _bestScore = prefs.getInt(_kBestScoreKey) ?? 0;
      _bestPhase = prefs.getInt(_kBestPhaseKey) ?? 1;
    });
  }

  Future<void> _play() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GameplayScreen(initialPhase: 1),
      ),
    );
    await _loadBest();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _Hero(bestScore: _bestScore, bestPhase: _bestPhase),
            const Spacer(),
            CtaButton(
              label: 'JOGAR',
              icon: Icons.play_arrow_rounded,
              onPressed: _play,
            ),
            const SizedBox(height: 14),
            CtaButton(
              label: 'FASES',
              icon: Icons.dashboard_rounded,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LevelSelectScreen(),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GhostButton(
                  label: 'Ajustes',
                  icon: Icons.settings_rounded,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  ),
                ),
                GhostButton(
                  label: 'Sem ads',
                  icon: Icons.block_rounded,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RemoveAdsScreen(),
                    ),
                  ),
                ),
                GhostButton(
                  label: 'Legal',
                  icon: Icons.gavel_rounded,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PianoLegalScreen(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.bestScore, required this.bestPhase});

  final int bestScore;
  final int bestPhase;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          'assets/sprites/piano_mascot.png',
          width: 170,
          height: 170,
        ),
        const SizedBox(height: 8),
        Text(
          'PIANO TAP',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'COSMIC RHYTHM',
          style: TextStyle(
            color: AppColors.accent.withValues(alpha: 0.75),
            fontSize: 12,
            letterSpacing: 5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScoreCard(label: 'RECORDE', value: '$bestScore'),
            const SizedBox(width: 12),
            ScoreCard(
              label: 'FASE',
              value: '$bestPhase',
              icon: Icons.flag_rounded,
            ),
          ],
        ),
      ],
    );
  }
}
