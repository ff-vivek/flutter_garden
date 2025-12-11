import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/services/game_service.dart';
import 'package:flutter_garden/providers/game_provider.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.currentGame;
    final text = Theme.of(context).textTheme;
    if (game == null) {
      return Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('Review')),
        body: const Center(child: Text('No active game')),
      );
    }
    final service = GameService();
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Live Review')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: StreamBuilder<Map<String, int>>(
          stream: service.watchLiveScores(game.code),
          builder: (context, snap) {
            final scores = snap.data ?? {};
            final players = [...game.players];
            players.sort((a, b) => (scores[b.id] ?? 0).compareTo(scores[a.id] ?? 0));
            return ListView.builder(
              itemCount: players.length,
              itemBuilder: (context, i) {
                final p = players[i];
                final s = scores[p.id] ?? 0;
                return Card(
                  child: ListTile(
                    leading: Text(p.avatarEmoji, style: const TextStyle(fontSize: 28)),
                    title: Text(p.name, style: text.titleMedium),
                    trailing: Text('$s'),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

