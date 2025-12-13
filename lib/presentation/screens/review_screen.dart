import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_garden/theme.dart';
import 'package:flutter_garden/services/game_service.dart';
import 'package:flutter_garden/providers/game_provider.dart';
import 'package:fl_chart/fl_chart.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.currentGame;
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
            onPressed: () => context.pop(),
          ),
          title: const Text('Review'),
        ),
        body: const Center(child: Text('No active game')),
      );
    }
    final service = GameService();
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: const Text('Live Review'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: StreamBuilder<Map<String, int>>(
          stream: service.watchLiveScores(game.code),
          builder: (context, snap) {
            final scores = snap.data ?? {};
            final players = [...game.players];
            players.sort((a, b) => (scores[b.id] ?? 0).compareTo(scores[a.id] ?? 0));
            final maxScore = (scores.values.isEmpty)
                ? 1
                : scores.values.reduce((a, b) => a > b ? a : b);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Live Standings', style: text.titleLarge?.semiBold),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 || i >= players.length) return const SizedBox.shrink();
                              final p = players[i];
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(p.avatarEmoji),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < players.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: (scores[players[i].id] ?? 0).toDouble(),
                                color: Theme.of(context).colorScheme.primary,
                                width: 18,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(6),
                                  topRight: Radius.circular(6),
                                ),
                              ),
                            ],
                          )
                      ],
                      maxY: (maxScore.toDouble() * 1.2).clamp(1, double.infinity),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: ListView.builder(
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
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

