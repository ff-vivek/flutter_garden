import 'package:flutter/material.dart';
import 'package:flutter_garden/theme.dart';

class FirebaseNotice extends StatelessWidget {
  const FirebaseNotice({super.key});
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: cs.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Next step', style: text.titleSmall?.semiBold),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'To join the multiplayer game lobby with this code, open the Firebase panel in the left sidebar and connect a project. Then we will sync lobby status in real-time.',
                    style: text.bodyMedium?.withColor(cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
