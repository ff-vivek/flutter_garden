import 'package:cloud_firestore/cloud_firestore.dart';
import 'player.dart';

/// Game status enum
enum GameStatus {
  waiting,
  playing,
  finished;

  static GameStatus fromString(String value) {
    return GameStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => GameStatus.waiting,
    );
  }
}

/// Represents a game session
class Game {
  final String code;
  final String hostId;
  final GameStatus status;
  final List<Player> players;
  final int currentRound;
  final int maxRounds;
  final DateTime createdAt;
  final DateTime updatedAt;

  Game({
    required this.code,
    required this.hostId,
    this.status = GameStatus.waiting,
    this.players = const [],
    this.currentRound = 0,
    this.maxRounds = 3,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Convert from Firestore document
  factory Game.fromJson(Map<String, dynamic> json) {
    final playersList = (json['players'] as List<dynamic>?)
        ?.map((p) => Player.fromJson(p as Map<String, dynamic>))
        .toList() ?? [];

    return Game(
      code: json['code'] as String,
      hostId: json['hostId'] as String,
      status: GameStatus.fromString(json['status'] as String? ?? 'waiting'),
      players: playersList,
      currentRound: json['currentRound'] as int? ?? 0,
      maxRounds: json['maxRounds'] as int? ?? 3,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (json['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toJson() => {
    'code': code,
    'hostId': hostId,
    'status': status.name,
    'players': players.map((p) => p.toJson()).toList(),
    'currentRound': currentRound,
    'maxRounds': maxRounds,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  Game copyWith({
    String? code,
    String? hostId,
    GameStatus? status,
    List<Player>? players,
    int? currentRound,
    int? maxRounds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Game(
    code: code ?? this.code,
    hostId: hostId ?? this.hostId,
    status: status ?? this.status,
    players: players ?? this.players,
    currentRound: currentRound ?? this.currentRound,
    maxRounds: maxRounds ?? this.maxRounds,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
