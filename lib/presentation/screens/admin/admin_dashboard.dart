import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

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
            if (provider.error != null)
              Builder(
                builder: (context) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(provider.error!)));
                    }
                  });
                  return const SizedBox(height: 0);
                },
              ),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.qr_code, color: cs.onPrimaryContainer),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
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
                          ),
                          IconButton(
                            tooltip: 'Copy',
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: game.code));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Code copied to clipboard')),
                                );
                              }
                            },
                            icon: Icon(Icons.copy, color: cs.onPrimaryContainer),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final base = Uri.base;
                          final link = Uri(
                            scheme: base.scheme,
                            host: base.host,
                            port: base.hasPort ? base.port : null,
                            path: AppRoutes.lobby,
                            queryParameters: {'code': game.code},
                          ).toString();
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              QrImageView(
                                data: link,
                                backgroundColor: Colors.white,
                                size: 120,
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Share & Onboard',
                                        style: text.titleMedium?.semiBold
                                            ?.withColor(cs.onPrimaryContainer)),
                                    const SizedBox(height: AppSpacing.xs),
                                    SelectableText(
                                      link,
                                      style: text.bodyMedium?.withColor(
                                          cs.onPrimaryContainer),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Wrap(
                                      spacing: AppSpacing.sm,
                                      children: [
                                        OutlinedButton.icon(
                                          icon: const Icon(Icons.link),
                                          label: const Text('Copy join link'),
                                          onPressed: () async {
                                            await Clipboard.setData(ClipboardData(text: link));
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Join link copied')),
                                              );
                                            }
                                          },
                                        ),
                                        OutlinedButton.icon(
                                          icon: const Icon(Icons.qr_code_2),
                                          label: const Text('Open lobby'),
                                          onPressed: () => context.push('${AppRoutes.lobby}?code=${Uri.encodeComponent(game.code)}'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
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
                  final isHost = p.id == game.hostId;
                  return InputChip(
                    avatar: Text(p.avatarEmoji, style: const TextStyle(fontSize: 18)),
                    label: Text('${p.name} (${p.score})'),
                    backgroundColor: cs.surface,
                    onDeleted: isHost
                        ? null
                        : () async {
                            await provider.removePlayer(p.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Removed ${p.name}')),
                              );
                            }
                          },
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
            if (game != null) ...[
              Row(
                children: [
                  Chip(
                    label: Text('Status: ${game.status.name}'),
                    backgroundColor: cs.secondaryContainer,
                    labelStyle: text.labelMedium?.withColor(cs.onSecondaryContainer),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  if (game.status == GameStatus.playing)
                    Chip(
                      label: Text('Round ${game.currentRound}/${game.maxRounds}'),
                      backgroundColor: cs.tertiaryContainer,
                      labelStyle: text.labelMedium?.withColor(cs.onTertiaryContainer),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (provider.isHost && game.status == GameStatus.waiting) ...[
                Row(
                  children: [
                    Text('Max Rounds: ', style: text.titleMedium),
                    const SizedBox(width: AppSpacing.sm),
                    DropdownButton<int>(
                      value: game.maxRounds,
                      items: const [1,2,3,4,5,6,7,8,9,10]
                          .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) context.read<GameProvider>().updateMaxRounds(v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (game.status == GameStatus.waiting)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.play_arrow, color: Colors.white),
                        label: const Text('Start Game'),
                        onPressed: () async {
                          await provider.startGame();
                        },
                      ),
                    if (game.status == GameStatus.playing) ...[
                      ElevatedButton.icon(
                        icon: const Icon(Icons.skip_next, color: Colors.white),
                        label: const Text('Advance Round'),
                        onPressed: () async {
                          await provider.advanceRound();
                        },
                      ),
                      const SizedBox(width: AppSpacing.md),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.bar_chart),
                        label: const Text('Live Review'),
                        onPressed: () => context.push(AppRoutes.review),
                      ),
                    ],
                    if (game.status != GameStatus.finished) ...[
                      const SizedBox(width: AppSpacing.md),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.calculate, color: Colors.white),
                        label: const Text('Compute Scores'),
                        onPressed: () async {
                          await provider.computeFinalScores();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Scores computed')),
                            );
                          }
                        },
                      ),
                      const SizedBox(width: AppSpacing.md),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset Scores'),
                        onPressed: () async {
                          await provider.resetScores();
                        },
                      ),
                      const SizedBox(width: AppSpacing.md),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.delete_sweep),
                        label: const Text('Clear Events'),
                        onPressed: () async {
                          await provider.clearEvents();
                        },
                      ),
                    ],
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
                    if (game.status == GameStatus.finished) ...[
                      const SizedBox(width: AppSpacing.md),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.replay),
                        label: const Text('Reopen Lobby'),
                        onPressed: () async {
                          await provider.reopenLobby();
                        },
                      ),
                    ],
                    const SizedBox(width: AppSpacing.md),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete Game'),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete Game?'),
                            content: const Text('This will permanently delete the game and its events.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                              TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await provider.deleteGame();
                          if (context.mounted) context.pop();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
            ],
        ),
      ),
    );
  }
}
