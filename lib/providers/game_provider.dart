import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_garden/models/game.dart';
import 'package:flutter_garden/models/player.dart';
import 'package:flutter_garden/services/game_service.dart';
import 'package:flutter_garden/models/game_event.dart';

/// Provider to manage game state with real-time updates
class GameProvider extends ChangeNotifier {
  final GameService _gameService = GameService();
  
  Game? _currentGame;
  StreamSubscription<Game?>? _gameSubscription;
  bool _isLoading = false;
  String? _error;

  Game? get currentGame => _currentGame;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isHost => _currentGame?.hostId == _currentPlayerId;

  String? _currentPlayerId;
  String? _currentPlayerName;
  String? get currentPlayerId => _currentPlayerId;
  String? get currentPlayerName => _currentPlayerName;

  /// Set current player info
  void setPlayerInfo(String playerId, String playerName) {
    _currentPlayerId = playerId;
    _currentPlayerName = playerName;
  }

  /// Create a new game
  Future<void> createGame() async {
    if (_currentPlayerId == null || _currentPlayerName == null) {
      _error = 'Player info not set';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final game = await _gameService.createGame(_currentPlayerId!, _currentPlayerName!);
      _watchGame(game.code);
    } catch (e) {
      _error = 'Failed to create game: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Record a tree planting action for current player
  Future<void> recordTreeEvent(TreeType type) async {
    if (_currentGame == null || _currentPlayerId == null) return;
    try {
      await _gameService.addTreeEvent(
        code: _currentGame!.code,
        playerId: _currentPlayerId!,
        type: type,
      );
    } catch (e) {
      debugPrint('Failed to record tree event: $e');
    }
  }

  /// Compute and persist final scores based on events
  Future<void> computeFinalScores() async {
    if (_currentGame == null || !isHost) return;
    try {
      await _gameService.computeAndWriteFinalScores(_currentGame!.code);
    } catch (e) {
      _error = 'Failed to compute scores: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// Join an existing game
  Future<void> joinGame(String code) async {
    if (_currentPlayerId == null || _currentPlayerName == null) {
      _error = 'Player info not set';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _gameService.joinGame(code, _currentPlayerId!, _currentPlayerName!);
      _watchGame(code);
    } catch (e) {
      _error = 'Failed to join game: $e';
      debugPrint(_error);
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Start watching a game for real-time updates
  void _watchGame(String code) {
    _gameSubscription?.cancel();
    _gameSubscription = _gameService.watchGame(code).listen(
      (game) {
        _currentGame = game;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Failed to watch game: $e';
        debugPrint(_error);
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Start the game (host only)
  Future<void> startGame() async {
    if (_currentGame == null || !isHost) return;

    try {
      await _gameService.startGame(_currentGame!.code);
    } catch (e) {
      _error = 'Failed to start game: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// Update current player's score
  Future<void> updateScore(int points) async {
    if (_currentGame == null || _currentPlayerId == null) return;

    try {
      await _gameService.updatePlayerScore(_currentGame!.code, _currentPlayerId!, points);
    } catch (e) {
      debugPrint('Failed to update score: $e');
    }
  }

  /// Finish the game
  Future<void> finishGame() async {
    if (_currentGame == null || !isHost) return;

    try {
      await _gameService.finishGame(_currentGame!.code);
    } catch (e) {
      _error = 'Failed to finish game: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// Leave the current game
  void leaveGame() {
    _gameSubscription?.cancel();
    _currentGame = null;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _gameSubscription?.cancel();
    super.dispose();
  }
}
