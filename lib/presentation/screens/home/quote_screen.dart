import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/router/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_garden/services/game_service.dart';
import 'package:flutter_garden/models/game.dart';
import 'package:provider/provider.dart';
import 'package:flutter_garden/providers/game_provider.dart';
// Local private widget to avoid import issues during reorg

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleStartupRouting());
  }

  Future<void> _handleStartupRouting() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastCode = prefs.getString('last_game_code');
      final provider = context.read<GameProvider>();
      // Ensure player info is set; name only used if we need to (re)join
      final uid = FirebaseAuth.instance.currentUser?.uid ??
          DateTime.now().millisecondsSinceEpoch.toString();
      provider.setPlayerInfo(uid, provider.currentPlayerName ?? 'Player');

      if (lastCode == null || lastCode.isEmpty) {
        if (!mounted) return;
        // No known game – take user to Join/Scan page (never auto-open Admin)
        context.go(AppRoutes.scan);
        return;
      }

      final service = GameService();
      final game = await service.getGame(lastCode);
      if (!mounted) return;
      if (game == null) {
        await prefs.remove('last_game_code');
        // Unknown/cleared game – take user to Join/Scan page
        context.go(AppRoutes.scan);
        return;
      }

      final isMember = game.players.any((p) => p.id == uid);
      final isHost = game.hostId == uid;

      switch (game.status) {
        case GameStatus.playing:
          if (isMember) {
            provider.watchGameByCode(game.code);
            context.go(AppRoutes.game);
          } else {
            // Not a member of a playing game – send to join page
            context.go(AppRoutes.scan);
          }
          break;
        case GameStatus.waiting:
          // We cannot reliably infer admin/participant here – always go to Join/Scan
          context.go(AppRoutes.scan);
          break;
        case GameStatus.finished:
          // Finished sessions shouldn’t auto-open Admin; send to Join/Scan
          context.go(AppRoutes.scan);
          break;
      }
    } catch (e) {
      debugPrint('Startup routing failed: $e');
      if (!mounted) return;
      // On error, default to Join/Scan page
      context.go(AppRoutes.scan);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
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
                Wrap(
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
                      icon: Icon(Icons.group, color: cs.primary),
                      label: const Text('Game Lobby'),
                      onPressed: () => context.push(AppRoutes.lobby),
                    ),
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
                ),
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
