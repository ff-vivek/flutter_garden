import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/services/game_service.dart';
import 'package:flutter_garden/models/game_event.dart';
import 'package:flutter_garden/providers/game_provider.dart';
import 'package:flutter_garden/presentation/widgets/garden_painter.dart';
import 'package:flutter_garden/presentation/widgets/tree_action_button.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.currentGame;
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    if (game == null) {
      return Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('Game')),
        body: const Center(child: Text('No active game')),
      );
    }

    final service = GameService();
    final playerId = provider.currentPlayerId;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Garden Playfield'),
        actions: [
          IconButton(
            onPressed: () => _showCountersDialog(context, service, game.code, playerId),
            icon: Icon(Icons.countertops, color: cs.primary),
            tooltip: 'My Tree Counters',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: CustomPaint(
                  painter: GardenPainter(Theme.of(context).colorScheme),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TreeActionButton(
                  color: cs.primary,
                  icon: Icons.widgets,
                  label: 'Widget 🌱',
                  onPressed: () => provider.recordTreeEvent(TreeType.widget),
                ),
                TreeActionButton(
                  color: cs.tertiary,
                  icon: Icons.hub,
                  label: 'Element 🌳',
                  onPressed: () => provider.recordTreeEvent(TreeType.element),
                ),
                TreeActionButton(
                  color: cs.secondary,
                  icon: Icons.crop_square,
                  label: 'Render 🌲',
                  onPressed: () => provider.recordTreeEvent(TreeType.render),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  void _showCountersDialog(BuildContext context, GameService service, String code, String? playerId) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: StreamBuilder<List<GameEvent>>(
              stream: service.watchEvents(code),
              builder: (context, snap) {
                final events = snap.data ?? [];
                final mine = playerId == null
                    ? <GameEvent>[]
                    : events.where((e) => e.playerId == playerId).toList();
                int widgets = mine.where((e) => e.type == TreeType.widget).length;
                int elements = mine.where((e) => e.type == TreeType.element).length;
                int renders = mine.where((e) => e.type == TreeType.render).length;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Trees', style: Theme.of(context).textTheme.titleLarge?.semiBold),
                    const SizedBox(height: AppSpacing.md),
                    Text('Widget 🌱: $widgets'),
                    Text('Element 🌳: $elements'),
                    Text('Render 🌲: $renders'),
                    const SizedBox(height: AppSpacing.lg),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton(
                        onPressed: () => context.pop(),
                        child: const Text('Close'),
                      ),
                    )
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
