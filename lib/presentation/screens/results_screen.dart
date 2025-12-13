import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/providers/game_provider.dart';
import 'package:flutter_garden/router/app_routes.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.currentGame;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    if (provider.error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(provider.error!)));
        }
      });
    }
    if (game == null) {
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
          title: const Text('Results'),
        ),
        body: const Center(child: Text('No active game')),
      );
    }
    final players = [...game.players];
    players.sort((a, b) => b.score.compareTo(a.score));
    Color medal(int index) {
      if (index == 0) return Colors.amber; // gold
      if (index == 1) return Colors.grey; // silver
      if (index == 2) return const Color(0xFFCD7F32); // bronze
      return cs.surfaceContainerHighest;
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: const Text('Final Results'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Leaderboard', style: text.titleLarge?.semiBold),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView.builder(
                itemCount: players.length,
                itemBuilder: (context, i) {
                  final p = players[i];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: medal(i),
                        child: Text(p.avatarEmoji),
                      ),
                      title: Text(p.name, style: text.titleMedium),
                      trailing: Text('${p.score}', style: text.titleMedium?.semiBold),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (provider.isHost) ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.replay, color: Colors.white),
                    label: const Text('Play again'),
                    onPressed: () async {
                      await provider.reopenLobby();
                      if (context.mounted) context.go(AppRoutes.lobby);
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.group),
                    label: const Text('Reopen Lobby'),
                    onPressed: () async {
                      await provider.reopenLobby();
                      if (context.mounted) context.go(AppRoutes.lobby);
                    },
                  ),
                ] else ...[
                  OutlinedButton.icon(
                    icon: const Icon(Icons.group),
                    label: const Text('Back to Lobby'),
                    onPressed: () => context.go(AppRoutes.lobby),
                  ),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }
}

