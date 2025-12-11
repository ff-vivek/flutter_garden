import 'package:flutter/material.dart';
import 'package:flutter_garden/models/game.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final GameStatus status;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Color bgColor;
    Color fgColor;
    String label;
    switch (status) {
      case GameStatus.waiting:
        bgColor = cs.secondaryContainer;
        fgColor = cs.onSecondaryContainer;
        label = 'Waiting';
        break;
      case GameStatus.playing:
        bgColor = cs.primaryContainer;
        fgColor = cs.onPrimaryContainer;
        label = 'Playing';
        break;
      case GameStatus.finished:
        bgColor = cs.tertiaryContainer;
        fgColor = cs.onTertiaryContainer;
        label = 'Finished';
        break;
    }

    return Chip(
      label: Text(
        label,
        style: TextStyle(color: fgColor),
      ),
      backgroundColor: bgColor,
    );
  }
}
