import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/providers/game_provider.dart';
import 'package:flutter_garden/models/game.dart';
import 'package:flutter_garden/models/game_event.dart';
import 'package:flutter_garden/services/game_service.dart';
import 'package:flutter_garden/router/app_routes.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.currentGame;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final service = GameService();
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Admin Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (game == null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No active game', style: text.titleMedium?.semiBold),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Create a new game to get a join code you can share.',
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text('Create New Game'),
                        onPressed: () async {
                          final playerId = FirebaseAuth
                                  .instance.currentUser?.uid ??
                              DateTime.now().millisecondsSinceEpoch.toString();
                          provider.setPlayerInfo(
                            playerId,
                            provider.currentPlayerName ?? 'Host',
                          );
                          await provider.createGame();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Card(
                color: cs.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Icon(Icons.qr_code, color: cs.onPrimaryContainer),
                      const SizedBox(width: AppSpacing.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Game Code',
                            style: text.labelMedium
                                ?.withColor(cs.onPrimaryContainer),
                          ),
                          SelectableText(
                            game.code,
                            style: text.headlineMedium?.bold.withColor(
                              cs.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text('Players', style: text.titleMedium?.semiBold),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: game?.players.length ?? 0,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final p = game!.players[i];
                  return Chip(
                    avatar: Text(p.avatarEmoji,
                        style: const TextStyle(fontSize: 18)),
                    label: Text('${p.name} (${p.score})'),
                    backgroundColor: cs.surface,
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Event Timeline', style: text.titleMedium?.semiBold),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: StreamBuilder<List<GameEvent>>(
                stream: game != null
                    ? service.watchEvents(game.code)
                    : const Stream.empty(),
                builder: (context, snap) {
                  final events = snap.data ?? [];
                  if (game == null) {
                    return const Center(
                        child: Text('Create a game to see events'));
                  }
                  if (events.isEmpty) {
                    return const Center(child: Text('No events yet'));
                  }
                  return ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, i) {
                      final e = events[i];
                      final p = game.players.firstWhere(
                        (pl) => pl.id == e.playerId,
                        orElse: () => game.players.first,
                      );
                      IconData icon;
                      switch (e.type) {
                        case TreeType.widget:
                          icon = Icons.widgets;
                          break;
                        case TreeType.element:
                          icon = Icons.hub;
                          break;
                        case TreeType.render:
                          icon = Icons.crop_square;
                          break;
                      }
                      return ListTile(
                        leading: Icon(icon, color: cs.primary),
                        title: Text('${p.name} planted ${e.type.name}'),
                        subtitle: Text(e.ts.toLocal().toString()),
                        trailing: Text(
                          p.avatarEmoji,
                          style: const TextStyle(fontSize: 18),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(scrollDirection: Axis.horizontal,child: Row(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.calculate, color: Colors.white),
                  label: const Text('Run Scoring Algorithm'),
                  onPressed: () async {
                    await provider.computeFinalScores();
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(
                          const SnackBar(content: Text('Scores computed')));
                    }
                  },
                ),
                const SizedBox(width: AppSpacing.md),
                OutlinedButton.icon(
                  icon: const Icon(Icons.bar_chart),
                  label: const Text('Live Review'),
                  onPressed: () => context.push(AppRoutes.review),
                ),
                const SizedBox(width: AppSpacing.md),
                OutlinedButton.icon(
                  icon: const Icon(Icons.flag),
                  label: const Text('Finish & Results'),
                  onPressed: () async {
                    await provider.computeFinalScores();
                    await provider.finishGame();
                    if (context.mounted) context.push(AppRoutes.results);
                  },
                ),
              ],
            ),
          )
            ],
        ),
      ),
    );
  }
}
