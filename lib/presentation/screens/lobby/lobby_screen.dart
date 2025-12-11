import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/providers/game_provider.dart';
import 'package:flutter_garden/models/game.dart';
import 'package:flutter_garden/router/app_routes.dart';
import 'package:flutter_garden/presentation/widgets/status_chip.dart';

class GameLobbyPage extends StatefulWidget {
  const GameLobbyPage({super.key, this.gameCode});
  final String? gameCode;

  @override
  State<GameLobbyPage> createState() => _GameLobbyPageState();
}

class _GameLobbyPageState extends State<GameLobbyPage> {
  final _playerNameController = TextEditingController(text: 'Player');
  bool _hasJoined = false;

  @override
  void initState() {
    super.initState();
    // Auto-join if code provided
    if (widget.gameCode != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _joinGame();
      });
    }
  }

  void _joinGame() {
    if (_hasJoined) return;
    final provider = context.read<GameProvider>();
    final playerId = FirebaseAuth.instance.currentUser?.uid 
        ?? DateTime.now().millisecondsSinceEpoch.toString();
    provider.setPlayerInfo(playerId, _playerNameController.text);
    
    if (widget.gameCode != null) {
      provider.joinGame(widget.gameCode!);
      _hasJoined = true;
    }
  }

  void _createGame() {
    final provider = context.read<GameProvider>();
    final playerId = FirebaseAuth.instance.currentUser?.uid 
        ?? DateTime.now().millisecondsSinceEpoch.toString();
    provider.setPlayerInfo(playerId, _playerNameController.text);
    provider.createGame();
  }

  @override
  void dispose() {
    _playerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Game Lobby'),
      ),
      body: Consumer<GameProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return _ErrorView(error: provider.error!);
          }

          if (provider.currentGame == null) {
            return _JoinOrCreateView(
              nameController: _playerNameController,
              onJoin: _joinGame,
              onCreate: _createGame,
            );
          }

          return _ActiveGameView(game: provider.currentGame!);
        },
      ),
    );
  }
}

class _JoinOrCreateView extends StatelessWidget {
  const _JoinOrCreateView({
    required this.nameController,
    required this.onJoin,
    required this.onCreate,
  });
  final TextEditingController nameController;
  final VoidCallback onJoin;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Enter your name', style: text.titleMedium?.semiBold),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              hintText: 'Player name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Create New Game'),
            onPressed: onCreate,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: cs.error, size: 48),
                const SizedBox(height: AppSpacing.md),
                Text('Error', style: text.titleLarge?.semiBold),
                const SizedBox(height: AppSpacing.sm),
                Text(error, style: text.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveGameView extends StatelessWidget {
  const _ActiveGameView({required this.game});
  final Game game;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<GameProvider>();

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                      Text('Game Code', style: text.labelMedium?.withColor(cs.onPrimaryContainer)),
                      SelectableText(
                        game.code,
                        style: text.headlineMedium?.bold.withColor(cs.onPrimaryContainer),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Text('Status: ', style: text.titleMedium?.semiBold),
              StatusChip(status: game.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Players (${game.players.length})',
            style: text.titleMedium?.semiBold,
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ListView.builder(
              itemCount: game.players.length,
              itemBuilder: (context, index) {
                final player = game.players[index];
                final isHost = player.id == game.hostId;
                return Card(
                  child: ListTile(
                    leading: Text(player.avatarEmoji, style: const TextStyle(fontSize: 32)),
                    title: Text(player.name),
                    subtitle: Text('Score: ${player.score}'),
                    trailing: isHost
                        ? Chip(
                            label: const Text('Host'),
                            backgroundColor: cs.primaryContainer,
                          )
                        : null,
                  ),
                );
              },
            ),
          ),
          if (!provider.isHost) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              icon: Icon(Icons.logout, color: cs.error),
              label: const Text('End for me'),
              onPressed: () async {
                final ok = await context.read<GameProvider>().endForMe();
                if (!context.mounted) return;
                if (ok) {
                  context.go(AppRoutes.lobby);
                }
              },
            ),
          ],
          if (provider.isHost && game.status == GameStatus.waiting) ...[
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow, color: Colors.white),
              label: const Text('Start Game'),
              onPressed: () => provider.startGame(),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              icon: const Icon(Icons.admin_panel_settings),
              label: const Text('Admin Dashboard'),
              onPressed: () => context.push(AppRoutes.admin),
            ),
          ],
          if (game.status == GameStatus.playing) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Round ${game.currentRound} / ${game.maxRounds}',
              style: text.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              icon: const Icon(Icons.videogame_asset, color: Colors.white),
              label: const Text('Enter Game'),
              onPressed: () => context.push(AppRoutes.game),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              icon: const Icon(Icons.bar_chart),
              label: const Text('Live Review'),
              onPressed: () => context.push(AppRoutes.review),
            ),
          ],
          if (game.status == GameStatus.finished) ...[
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              icon: const Icon(Icons.emoji_events, color: Colors.white),
              label: const Text('View Results'),
              onPressed: () => context.push(AppRoutes.results),
            ),
          ]
        ],
      ),
    );
  }
}
