import 'package:cloud_firestore/cloud_firestore.dart';

/// Types of trees users can plant in the game
enum TreeType { widget, element, render }

TreeType treeTypeFromString(String v) {
  return TreeType.values.firstWhere(
    (e) => e.name == v,
    orElse: () => TreeType.widget,
  );
}

/// Game event for tracking a player's planted tree action
class GameEvent {
  final String id;
  final String playerId;
  final TreeType type;
  final DateTime ts;

  GameEvent({
    required this.id,
    required this.playerId,
    required this.type,
    required this.ts,
  });

  factory GameEvent.fromJson(Map<String, dynamic> json) {
    return GameEvent(
      id: json['id'] as String,
      playerId: json['playerId'] as String,
      type: treeTypeFromString(json['type'] as String? ?? 'widget'),
      ts: (json['ts'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'playerId': playerId,
        'type': type.name,
        'ts': Timestamp.fromDate(ts),
      };
}
