import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    _persistLastPlayerName(playerName);
  }

  /// Load last used player name from local storage
  Future<String?> loadLastPlayerName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('last_player_name');
    } catch (e) {
      debugPrint('Failed to load last_player_name: $e');
      return null;
    }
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
        _persistLastGameCode(code);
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

  /// Public method to begin watching an existing game by code
  void watchGameByCode(String code) {
    _watchGame(code);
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

  /// Advance to next round
  Future<void> advanceRound() async {
    if (_currentGame == null || !isHost) return;
    try {
      await _gameService.advanceRound(_currentGame!.code);
    } catch (e) {
      _error = 'Failed to advance round: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// Reset all player scores to zero
  Future<void> resetScores() async {
    if (_currentGame == null || !isHost) return;
    try {
      await _gameService.resetScores(_currentGame!.code);
    } catch (e) {
      _error = 'Failed to reset scores: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// Clear all events under this game
  Future<void> clearEvents() async {
    if (_currentGame == null || !isHost) return;
    try {
      await _gameService.clearEvents(_currentGame!.code);
    } catch (e) {
      _error = 'Failed to clear events: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// Remove a player by id (host cannot be removed)
  Future<void> removePlayer(String playerId) async {
    if (_currentGame == null || !isHost) return;
    try {
      await _gameService.removePlayer(_currentGame!.code, playerId);
    } catch (e) {
      _error = 'Failed to remove player: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// Delete game entirely and leave
  Future<void> deleteGame() async {
    if (_currentGame == null || !isHost) return;
    try {
      await _gameService.deleteGame(_currentGame!.code);
      leaveGame();
    } catch (e) {
      _error = 'Failed to delete game: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// Reopen lobby, reset round and scores
  Future<void> reopenLobby() async {
    if (_currentGame == null || !isHost) return;
    try {
      await _gameService.reopenLobby(_currentGame!.code);
    } catch (e) {
      _error = 'Failed to reopen lobby: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }

  /// End the game session for the current participant (self-leave)
  /// This removes the current player from the game in Firestore and
  /// clears the local subscription/state.
  Future<bool> endForMe() async {
    if (_currentGame == null || _currentPlayerId == null) {
      _error = 'No active game or player';
      notifyListeners();
      return false;
    }
    try {
      await _gameService.removePlayer(_currentGame!.code, _currentPlayerId!);
      leaveGame();
      return true;
    } catch (e) {
      _error = 'Failed to leave game: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  /// Leave the current game
  void leaveGame() {
    _gameSubscription?.cancel();
    _currentGame = null;
    _error = null;
    _clearLastGameCode();
    notifyListeners();
  }

  @override
  void dispose() {
    _gameSubscription?.cancel();
    super.dispose();
  }

  // --- Local persistence helpers ---
  Future<void> _persistLastGameCode(String code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_game_code', code);
    } catch (e) {
      debugPrint('Failed to persist last_game_code: $e');
    }
  }

  Future<void> _clearLastGameCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('last_game_code');
    } catch (e) {
      debugPrint('Failed to clear last_game_code: $e');
    }
  }

  Future<void> _persistLastPlayerName(String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_player_name', name);
    } catch (e) {
      debugPrint('Failed to persist last_player_name: $e');
    }
  }

  /// Update max rounds (host only)
  Future<void> updateMaxRounds(int maxRounds) async {
    if (_currentGame == null || !isHost) return;
    try {
      await _gameService.updateMaxRounds(_currentGame!.code, maxRounds);
    } catch (e) {
      _error = 'Failed to update rounds: $e';
      debugPrint(_error);
      notifyListeners();
    }
  }
}
