import 'package:flutter/material.dart';
import 'package:flutter_garden/theme.dart';

class DetectedBanner extends StatelessWidget {
  const DetectedBanner({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      color: cs.primaryContainer.withValues(alpha: 0.95),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.verified, color: cs.onPrimaryContainer),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Detected: $code',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.withColor(cs.onPrimaryContainer).semiBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
