import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a player in the game
class Player {
  final String id;
  final String name;
  final String avatarEmoji;
  final int score;
  final DateTime joinedAt;

  Player({
    required this.id,
    required this.name,
    required this.avatarEmoji,
    this.score = 0,
    DateTime? joinedAt,
  }) : joinedAt = joinedAt ?? DateTime.now();

  /// Convert from Firestore document
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarEmoji: json['avatarEmoji'] as String,
      score: json['score'] as int? ?? 0,
      joinedAt: (json['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatarEmoji': avatarEmoji,
    'score': score,
    'joinedAt': Timestamp.fromDate(joinedAt),
  };

  Player copyWith({
    String? id,
    String? name,
    String? avatarEmoji,
    int? score,
    DateTime? joinedAt,
  }) => Player(
    id: id ?? this.id,
    name: name ?? this.name,
    avatarEmoji: avatarEmoji ?? this.avatarEmoji,
    score: score ?? this.score,
    joinedAt: joinedAt ?? this.joinedAt,
  );
}
