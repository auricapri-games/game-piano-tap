import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/cta_button.dart';
import '../widgets/gradient_background.dart';

class RemoveAdsScreen extends StatelessWidget {
  const RemoveAdsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sem Anúncios',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.block_rounded,
              size: 100,
              color: AppColors.secondary,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  Text(
                    'Jogue sem interrupções',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Compre uma vez e remova anúncios para sempre. '
                    'Suporte direto ao desenvolvedor.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.accent.withValues(alpha: 0.85),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: CtaButton(
                label: 'COMPRAR · R\$ 9,90',
                icon: Icons.shopping_bag_rounded,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Loja indisponível neste build'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
