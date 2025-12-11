import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_garden/models/game.dart';
import 'package:flutter_garden/models/player.dart';
import 'package:flutter_garden/models/game_event.dart';

/// Service to manage game operations with Firebase Firestore
class GameService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _gamesCollection = 'flutter_garden_games';
  static const String _eventsSubcollection = 'flutter_garden_events';

  /// Create a new game with a unique code
  Future<Game> createGame(String hostId, String hostName) async {
    try {
      // Generate a simple 6-digit game code
      final code = _generateGameCode();
      
      final host = Player(
        id: hostId,
        name: hostName,
        avatarEmoji: '🌳',
      );

      final game = Game(
        code: code,
        hostId: hostId,
        players: [host],
      );

      await _firestore.collection(_gamesCollection).doc(code).set(game.toJson());
      debugPrint('Created game with code: $code');
      return game;
    } catch (e) {
      debugPrint('Error creating game: $e');
      rethrow;
    }
  }

  /// Get a game by code
  Future<Game?> getGame(String code) async {
    try {
      final doc = await _firestore.collection(_gamesCollection).doc(code).get();
      if (!doc.exists) return null;
      return Game.fromJson(doc.data()!);
    } catch (e) {
      debugPrint('Error getting game: $e');
      return null;
    }
  }

  /// Listen to game updates in real-time
  Stream<Game?> watchGame(String code) {
    return _firestore
        .collection(_gamesCollection)
        .doc(code)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return Game.fromJson(doc.data()!);
    });
  }

  /// Join an existing game
  Future<void> joinGame(String code, String playerId, String playerName) async {
    try {
      final gameRef = _firestore.collection(_gamesCollection).doc(code);
      final gameDoc = await gameRef.get();

      if (!gameDoc.exists) {
        throw Exception('Game not found');
      }

      final game = Game.fromJson(gameDoc.data()!);

      if (game.status != GameStatus.waiting) {
        throw Exception('Game already started');
      }

      // Check if player already joined
      if (game.players.any((p) => p.id == playerId)) {
        debugPrint('Player already in game');
        return;
      }

      final newPlayer = Player(
        id: playerId,
        name: playerName,
        avatarEmoji: _getRandomEmoji(),
      );

      await gameRef.update({
        'players': FieldValue.arrayUnion([newPlayer.toJson()]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Player $playerName joined game $code');
    } catch (e) {
      debugPrint('Error joining game: $e');
      rethrow;
    }
  }

  /// Start the game (host only)
  Future<void> startGame(String code) async {
    try {
      await _firestore.collection(_gamesCollection).doc(code).update({
        'status': GameStatus.playing.name,
        'currentRound': 1,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('Game $code started');
    } catch (e) {
      debugPrint('Error starting game: $e');
      rethrow;
    }
  }

  /// Update player score
  Future<void> updatePlayerScore(String code, String playerId, int score) async {
    try {
      final gameRef = _firestore.collection(_gamesCollection).doc(code);
      final gameDoc = await gameRef.get();

      if (!gameDoc.exists) return;

      final game = Game.fromJson(gameDoc.data()!);
      final updatedPlayers = game.players.map((p) {
        if (p.id == playerId) {
          return p.copyWith(score: p.score + score);
        }
        return p;
      }).toList();

      await gameRef.update({
        'players': updatedPlayers.map((p) => p.toJson()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating player score: $e');
      rethrow;
    }
  }

  /// Finish the game
  Future<void> finishGame(String code) async {
    try {
      await _firestore.collection(_gamesCollection).doc(code).update({
        'status': GameStatus.finished.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('Game $code finished');
    } catch (e) {
      debugPrint('Error finishing game: $e');
      rethrow;
    }
  }

  /// Add a tree planting event for a player (logged under games/{code}/events)
  Future<void> addTreeEvent({
    required String code,
    required String playerId,
    required TreeType type,
  }) async {
    try {
      final ref = _firestore
          .collection(_gamesCollection)
          .doc(code)
          .collection(_eventsSubcollection)
          .doc();
      final event = GameEvent(
        id: ref.id,
        playerId: playerId,
        type: type,
        ts: DateTime.now(),
      );
      await ref.set(event.toJson());
    } catch (e) {
      debugPrint('Error adding tree event: $e');
      rethrow;
    }
  }

  /// Watch live events for a game
  Stream<List<GameEvent>> watchEvents(String code) {
    return _firestore
        .collection(_gamesCollection)
        .doc(code)
        .collection(_eventsSubcollection)
        .orderBy('ts', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => GameEvent.fromJson({'id': d.id, ...d.data()}))
            .toList());
  }

  /// Live computed scores from events (weights: widget=1, element=2, render=3)
  Stream<Map<String, int>> watchLiveScores(String code) {
    return watchEvents(code).map((events) {
      final scores = <String, int>{};
      for (final e in events) {
        final weight = _weightForType(e.type);
        scores.update(e.playerId, (v) => v + weight, ifAbsent: () => weight);
      }
      return scores;
    });
  }

  /// Compute final scores from events and write to players in game doc
  Future<void> computeAndWriteFinalScores(String code) async {
    try {
      final eventsSnap = await _firestore
          .collection(_gamesCollection)
          .doc(code)
          .collection(_eventsSubcollection)
          .get();

      final scores = <String, int>{};
      for (final d in eventsSnap.docs) {
        final e = GameEvent.fromJson({'id': d.id, ...d.data()});
        final w = _weightForType(e.type);
        scores.update(e.playerId, (v) => v + w, ifAbsent: () => w);
      }

      final gameRef = _firestore.collection(_gamesCollection).doc(code);
      final gameDoc = await gameRef.get();
      if (!gameDoc.exists) return;
      final game = Game.fromJson(gameDoc.data()!);
      final updatedPlayers = game.players.map((p) {
        final s = scores[p.id] ?? 0;
        return p.copyWith(score: s);
      }).toList();

      await gameRef.update({
        'players': updatedPlayers.map((p) => p.toJson()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error computing final scores: $e');
      rethrow;
    }
  }

  int _weightForType(TreeType type) {
    switch (type) {
      case TreeType.widget:
        return 1;
      case TreeType.element:
        return 2;
      case TreeType.render:
        return 3;
    }
  }

  /// Generate a random 6-digit game code
  String _generateGameCode() {
    final now = DateTime.now();
    return (now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0');
  }

  /// Get random emoji for player avatar
  String _getRandomEmoji() {
    const emojis = ['🌱', '🌳', '🌲', '🍃', '🌿', '🎋', '🎄', '🌴'];
    return emojis[DateTime.now().millisecond % emojis.length];
  }
}
