import 'package:flutter/material.dart';
import 'package:flutter_garden/theme.dart';

class ScannerHint extends StatelessWidget {
  const ScannerHint({super.key});
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.surface.withValues(alpha: 0.9),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.center_focus_strong, color: cs.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Align the QR/Barcode within the frame',
                style: text.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
