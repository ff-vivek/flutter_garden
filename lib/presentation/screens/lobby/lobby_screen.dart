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
  final _codeController = TextEditingController();
  bool _hasJoined = false;
  GameStatus? _lastStatus;

  @override
  void initState() {
    super.initState();
    // Load last used player name
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final name = await context.read<GameProvider>().loadLastPlayerName();
      if (!mounted) return;
      if (name != null && name.trim().isNotEmpty) {
        _playerNameController.text = name;
      }
    });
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
    final name = _playerNameController.text.trim();
    if (name.isEmpty || name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid name (min 2 chars).')),
      );
      return;
    }
    provider.setPlayerInfo(playerId, name);
    
    if (widget.gameCode != null) {
      provider.joinGame(widget.gameCode!);
      _hasJoined = true;
    }
  }

  void _createGame() {
    final provider = context.read<GameProvider>();
    final playerId = FirebaseAuth.instance.currentUser?.uid 
        ?? DateTime.now().millisecondsSinceEpoch.toString();
    final name = _playerNameController.text.trim();
    if (name.isEmpty || name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid name (min 2 chars).')),
      );
      return;
    }
    provider.setPlayerInfo(playerId, name);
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: const Text('Game Lobby'),
      ),
      body: Consumer<GameProvider>(
        builder: (context, provider, _) {
          // Error snackbar
          if (provider.error != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(provider.error!)),
              );
            });
          }

          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return _ErrorView(error: provider.error!);
          }

          if (provider.currentGame == null) {
            return _JoinOrCreateView(
              nameController: _playerNameController,
              codeController: _codeController,
              onJoin: _joinGame,
              onCreate: _createGame,
              onJoinByCode: () async {
                final code = _codeController.text.trim();
                final name = _playerNameController.text.trim();
                if (name.isEmpty || name.length < 2) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid name (min 2 chars).')),
                  );
                  return;
                }
                if (code.isEmpty || code.length < 4) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a valid join code.')),
                  );
                  return;
                }
                final provider = context.read<GameProvider>();
                final playerId = FirebaseAuth.instance.currentUser?.uid 
                    ?? DateTime.now().millisecondsSinceEpoch.toString();
                provider.setPlayerInfo(playerId, name);
                await provider.joinGame(code.toUpperCase());
              },
              isLoading: provider.isLoading,
            );
          }

          // Auto-navigation based on status changes
          final game = provider.currentGame!;
          final currentStatus = game.status;
          if (_lastStatus != currentStatus) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              if (_lastStatus != null) {
                if (currentStatus == GameStatus.playing) {
                  context.push(AppRoutes.game);
                } else if (currentStatus == GameStatus.finished) {
                  context.push(AppRoutes.results);
                }
              }
              _lastStatus = currentStatus;
            });
          }

          return _ActiveGameView(game: game);
        },
      ),
    );
  }
}

class _JoinOrCreateView extends StatelessWidget {
  const _JoinOrCreateView({
    required this.nameController,
    required this.codeController,
    required this.onJoin,
    required this.onCreate,
    required this.onJoinByCode,
    required this.isLoading,
  });
  final TextEditingController nameController;
  final TextEditingController codeController;
  final VoidCallback onJoin;
  final VoidCallback onCreate;
  final VoidCallback onJoinByCode;
  final bool isLoading;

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
          const SizedBox(height: AppSpacing.lg),
          Text('Join by code', style: text.titleMedium?.semiBold),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: codeController,
            decoration: const InputDecoration(
              hintText: 'e.g. 4F7K2X',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.tag),
            ),
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.login),
                  label: const Text('Join by Code'),
                  onPressed: onJoinByCode,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                tooltip: 'Clear',
                onPressed: () => codeController.clear(),
                icon: const Icon(Icons.clear),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Create New Game'),
            onPressed: isLoading ? null : onCreate,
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
