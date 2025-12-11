import 'package:flutter/material.dart';
import 'package:flutter_garden/theme.dart';

class DocsTip extends StatelessWidget {
  const DocsTip({super.key});
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.menu_book, color: cs.primary),
              const SizedBox(width: AppSpacing.sm),
              Text('Learn more on docs.flutter.dev', style: text.titleSmall?.semiBold),
            ]),
            const SizedBox(height: AppSpacing.xs),
            SelectableText(
              'https://docs.flutter.dev/resources/architectural-overview#widgets-elements-and-renderobjects',
              style: text.bodyMedium?.withColor(cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
