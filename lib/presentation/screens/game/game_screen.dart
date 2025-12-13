import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/services/game_service.dart';
import 'package:flutter_garden/models/game_event.dart';
import 'package:flutter_garden/providers/game_provider.dart';
import 'package:flutter_garden/presentation/widgets/garden_painter.dart';
import 'package:flutter_garden/presentation/widgets/garden_trees_painter.dart';
import 'package:flutter_garden/presentation/widgets/tree_action_button.dart';
import 'package:flutter_garden/router/app_routes.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.currentGame;
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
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
            onPressed: () => context.pop(),
          ),
          title: const Text('Game'),
        ),
        body: const Center(child: Text('No active game')),
      );
    }

    final service = GameService();
    final playerId = provider.currentPlayerId;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: const Text('Garden Playfield'),
        actions: [
          IconButton(
            onPressed: () =>
                _showCountersDialog(context, service, game.code, playerId),
            icon: Icon(Icons.countertops, color: cs.primary),
            tooltip: 'My Tree Counters',
          ),
          if (!provider.isHost)
            IconButton(
              onPressed: () => _showEndForMeSheet(context),
              icon: Icon(Icons.logout, color: cs.error),
              tooltip: 'End for me',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Background grid
                    CustomPaint(
                      painter: GardenPainter(Theme.of(context).colorScheme),
                      child: const SizedBox.expand(),
                    ),
                    // Live trees overlay
                    StreamBuilder<List<GameEvent>>(
                      stream: service.watchEvents(game.code),
                      builder: (context, snapshot) {
                        final events = snapshot.data ?? const <GameEvent>[];
                        return CustomPaint(
                          painter: GardenTreesPainter(
                            events: events,
                            cs: Theme.of(context).colorScheme,
                          ),
                          child: const SizedBox.expand(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SingleChildScrollView(
              child: Row(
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
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  void _showEndForMeSheet(BuildContext context) {
    final provider = context.read<GameProvider>();
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.logout, color: cs.error),
                  const SizedBox(width: AppSpacing.sm),
                  Text('End game for me',
                      style: Theme.of(context).textTheme.titleLarge?.semiBold),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'You will leave this game. Others can continue playing without you.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                      ),
                      onPressed: () async {
                        final ok = await provider.endForMe();
                        if (!context.mounted) return;
                        if (ok) {
                          context.pop();
                          context.go(AppRoutes.lobby);
                        } else {
                          context.pop();
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Leave Game'),
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  void _showCountersDialog(BuildContext context, GameService service,
      String code, String? playerId) {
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
                int widgets =
                    mine.where((e) => e.type == TreeType.widget).length;
                int elements =
                    mine.where((e) => e.type == TreeType.element).length;
                int renders =
                    mine.where((e) => e.type == TreeType.render).length;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Trees',
                        style:
                            Theme.of(context).textTheme.titleLarge?.semiBold),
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
