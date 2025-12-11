import 'package:flutter/material.dart';
import 'package:flutter_garden/models/game.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final GameStatus status;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Color bgColor;
    String label;
    switch (status) {
      case GameStatus.waiting:
        bgColor = cs.secondaryContainer;
        label = 'Waiting';
        break;
      case GameStatus.playing:
        bgColor = cs.primaryContainer;
        label = 'Playing';
        break;
      case GameStatus.finished:
        bgColor = cs.tertiaryContainer;
        label = 'Finished';
        break;
    }

    return Chip(
      label: Text(label),
      backgroundColor: bgColor,
    );
  }
}
