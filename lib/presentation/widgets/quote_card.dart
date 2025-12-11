import 'package:flutter/material.dart';
import 'package:flutter_garden/theme.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, required this.cs, required this.text});
  final ColorScheme cs;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cs.surface.withValues(alpha: 0.85),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.energy_savings_leaf, color: cs.primary),
                const SizedBox(width: AppSpacing.sm),
                Text('Daily Quote', style: text.titleMedium?.semiBold),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '“Widgets are cheap. Layout and Painting are expensive.”',
              style: text.headlineSmall?.bold,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Build thoughtfully: spend effort on layout/paint only when it matters.',
              style: text.bodyMedium?.withColor(cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
