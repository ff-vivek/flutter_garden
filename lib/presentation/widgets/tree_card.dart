import 'package:flutter/material.dart';
import 'package:flutter_garden/theme.dart';

class TreeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String emoji;
  const TreeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: cs.primary),
                const SizedBox(width: AppSpacing.sm),
                Text('$title $emoji', style: text.titleLarge?.semiBold),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(description, style: text.bodyLarge),
          ],
        ),
      ),
    );
  }
}
