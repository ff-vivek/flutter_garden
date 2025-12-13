import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_garden/theme.dart';
import 'package:provider/provider.dart';
import 'package:flutter_garden/providers/game_provider.dart';
import 'package:flutter_garden/router/app_routes.dart';
// Dashboard (Home) is navigation hub; no auto-redirects on startup.
// Local private widget to avoid import issues during reorg

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) context.pop();
          },
        ),
        title: Text('Flutter Garden', style: text.titleLarge?.semiBold),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.heroGradient(context),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _QuoteCard(cs: cs, text: text),
                const SizedBox(height: AppSpacing.xl),
                Consumer<GameProvider>(builder: (context, provider, _) {
                  final hasGame = provider.currentGame != null;
                  return Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.qr_code_scanner,
                          color: Colors.white),
                      label: const Text('Scan Game Code'),
                      onPressed: () => context.push(AppRoutes.scan),
                    ),
                    OutlinedButton.icon(
                      icon: Icon(Icons.forest, color: cs.primary),
                      label: const Text('Explore Flutter Trees'),
                      onPressed: () => context.push(AppRoutes.trees),
                    ),
                    OutlinedButton.icon(
                      icon: Icon(Icons.admin_panel_settings, color: cs.primary),
                      label: const Text('Admin Dashboard'),
                      onPressed: () => context.push(AppRoutes.admin),
                    ),
                    OutlinedButton.icon(
                      icon: Icon(Icons.group, color: cs.primary),
                      label: const Text('Game Lobby'),
                      onPressed: () => context.push(AppRoutes.lobby),
                    ),
                    if (hasGame)
                      OutlinedButton.icon(
                        icon: Icon(Icons.videogame_asset, color: cs.primary),
                        label: const Text('Game'),
                        onPressed: () => context.push(AppRoutes.game),
                      ),
         
                    OutlinedButton.icon(
                      icon: Icon(Icons.speed, color: cs.primary),
                      label: const Text('Performance Demo'),
                      onPressed: () => context.push(AppRoutes.performanceDemo),
                    ),
                    OutlinedButton.icon(
                      icon:
                          Icon(Icons.local_fire_department, color: Colors.red),
                      label: const Text('🔥 Heavy Render Demo'),
                      onPressed: () => context.push(AppRoutes.heavyRenderDemo),
                    ),
                  ],
                );
                }),
                const Spacer(),
                Text(
                  'Widget 🌱  Element 🌳  Render 🌲',
                  style: text.labelLarge?.withColor(cs.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.cs, required this.text});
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
