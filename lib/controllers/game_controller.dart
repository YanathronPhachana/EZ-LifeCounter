import 'dart:async';
import 'dart:collection';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/player.dart';
import '../widgets/card_pattern_painter.dart';

class GameController extends ChangeNotifier {
  int _defaultStartingHp = 10;

  static List<Color> get defaultColors => PlayerPalettes.all;

  // Default starting list has 2 players
  final List<Player> _players = [
    Player(id: 'p1', name: 'Tomson', color: const Color(0xFF00A3E0), startingLife: 10),
    Player(id: 'p2', name: 'Eddy', color: const Color(0xFFD32F2F), startingLife: 10),
  ];

  late UnmodifiableListView<Player> _unmodifiablePlayers = UnmodifiableListView(_players);
  late final UnmodifiableListView<HistoryEntry> _unmodifiableHistory =
      UnmodifiableListView(_history);

  final Map<String, int> _playerLives = {};
  final Map<String, ValueNotifier<int>> _lifeNotifiers = {};
  final Map<String, int> _playerDiceValues = {};

  String _diceType = 'd6'; // 'd6' or 'd20'
  final List<HistoryEntry> _history = [];

  // Fine-grained Notifiers to eliminate whole-app & cross-card rebuilds
  final ValueNotifier<String> themeModeNotifier = ValueNotifier<String>('gray');
  final ValueNotifier<int> layoutVersionNotifier = ValueNotifier<int>(0);
  final ValueNotifier<bool> diceModeNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<int> diceTickNotifier = ValueNotifier<int>(0);

  // Reusable CSPRNG instance
  late final Random _secureRandom = _createSecureRandom();

  // Dice Mode states
  bool _showDiceMode = false;
  bool _isDiceRolling = false;
  Timer? _diceTimer;
  int _resetEpoch = 0;

  GameController() {
    _initLivesAndDice();
  }

  void _initLivesAndDice() {
    for (final p in _players) {
      final initialHp = _playerLives.putIfAbsent(p.id, () => p.startingLife);
      _lifeNotifiers.putIfAbsent(p.id, () => ValueNotifier<int>(initialHp));
      _playerDiceValues.putIfAbsent(p.id, () => 1);
    }
  }

  /// Fine-grained per-player life notifier so tapping one card only rebuilds that card.
  ValueNotifier<int> lifeNotifierOf(String playerId) {
    return _lifeNotifiers.putIfAbsent(
      playerId,
      () => ValueNotifier<int>(_playerLives[playerId] ?? _defaultStartingHp),
    );
  }

  void _setLifeInternal(String playerId, int value) {
    _playerLives[playerId] = value;
    final notifier = _lifeNotifiers[playerId];
    if (notifier != null) {
      notifier.value = value;
    } else {
      _lifeNotifiers[playerId] = ValueNotifier<int>(value);
    }
  }

  @override
  void dispose() {
    _diceTimer?.cancel();
    for (final notifier in _lifeNotifiers.values) {
      notifier.dispose();
    }
    themeModeNotifier.dispose();
    layoutVersionNotifier.dispose();
    diceModeNotifier.dispose();
    diceTickNotifier.dispose();
    super.dispose();
  }

  // Getters (Zero-allocation cached views)
  List<Player> get players => _unmodifiablePlayers;
  List<Player> get activePlayers => _unmodifiablePlayers;
  int get playerCount => _players.length;

  // Backward compatibility getters
  Player get player1 =>
      _players.isNotEmpty ? _players[0] : Player(id: 'p1', name: 'P1', color: Colors.blue);
  Player get player2 => _players.length > 1 ? _players[1] : player1;
  int get player1Life => getPlayerLife(player1);
  int get player2Life => getPlayerLife(player2);
  int get player1DiceValue => getPlayerDiceValue(player1);
  int get player2DiceValue => getPlayerDiceValue(player2);

  int get defaultStartingHp => _defaultStartingHp;
  String get diceType => _diceType;
  String get themeMode => themeModeNotifier.value;
  List<HistoryEntry> get history => _unmodifiableHistory;

  bool get showDiceMode => _showDiceMode;
  bool get isDiceRolling => _isDiceRolling;
  int get resetEpoch => _resetEpoch;

  /// Highest dice value rolled among active players (0 if not in settled dice mode).
  int get highestDiceRoll {
    if (!_showDiceMode || _isDiceRolling || _players.isEmpty) return 0;
    int maxVal = 0;
    for (final p in _players) {
      final v = getPlayerDiceValue(p);
      if (v > maxVal) maxVal = v;
    }
    return maxVal;
  }

  /// Number of players tied for the highest dice roll.
  int get diceWinnerCount {
    final maxVal = highestDiceRoll;
    if (maxVal <= 0) return 0;
    int count = 0;
    for (final p in _players) {
      if (getPlayerDiceValue(p) == maxVal) count++;
    }
    return count;
  }

  /// Whether there is a tie for the highest roll.
  bool get isDiceTie => diceWinnerCount > 1;

  /// Whether [player] achieved the highest roll in the completed dice roll.
  bool isDiceWinner(Player player) {
    final maxVal = highestDiceRoll;
    if (maxVal <= 0) return false;
    return getPlayerDiceValue(player) == maxVal;
  }

  // Life operations
  int getPlayerLife(Player player) {
    return _playerLives[player.id] ?? _defaultStartingHp;
  }

  int getPlayerDiceValue(Player player) {
    return _playerDiceValues[player.id] ?? 1;
  }

  void changePlayerLife(Player player, int delta) {
    if (_showDiceMode) {
      exitDiceMode();
      return;
    }
    final current = getPlayerLife(player);
    final updated = current + delta;
    _setLifeInternal(player.id, updated);

    _addHistory(
      playerName: player.name,
      change: delta,
      resultingLife: updated,
      description: delta > 0 ? '+$delta แต้มพลังชีวิต' : '$delta แต้มพลังชีวิต',
    );
    notifyListeners();
  }

  void setPlayerLife(Player player, int newLife) {
    if (_showDiceMode) {
      exitDiceMode();
      return;
    }
    final current = getPlayerLife(player);
    final delta = newLife - current;
    _setLifeInternal(player.id, newLife);

    _addHistory(
      playerName: player.name,
      change: delta,
      resultingLife: newLife,
      description: 'กำหนดแต้มพลังชีวิตเป็น $newLife',
    );
    notifyListeners();
  }

  // Backward compatibility methods
  void changePlayer1Life(int delta) => changePlayerLife(player1, delta);
  void changePlayer2Life(int delta) => changePlayerLife(player2, delta);

  void setDefaultStartingHp(int hp) {
    if (hp > 0 && _defaultStartingHp != hp) {
      _defaultStartingHp = hp;
      for (final p in _players) {
        p.startingLife = hp;
        _setLifeInternal(p.id, hp);
      }
      layoutVersionNotifier.value++;
      notifyListeners();
    }
  }

  void resetGame() {
    exitDiceMode();
    _resetEpoch++;
    for (final p in _players) {
      _setLifeInternal(p.id, _defaultStartingHp);
    }
    _history.clear();
    layoutVersionNotifier.value++;
    notifyListeners();
  }

  static Random _createSecureRandom() {
    try {
      return Random.secure();
    } catch (_) {
      return Random(DateTime.now().microsecondsSinceEpoch);
    }
  }

  // Snappy 120Hz Dice roll operations directly on Player Cards (Cryptographically Secure)
  void startDiceRoll() {
    _showDiceMode = true;
    _isDiceRolling = true;
    diceModeNotifier.value = true;
    diceTickNotifier.value++;
    notifyListeners();

    final max = _diceType == 'd20' ? 20 : 6;

    int tickCount = 0;
    _diceTimer?.cancel();
    _diceTimer = Timer.periodic(const Duration(milliseconds: 55), (timer) {
      tickCount++;
      for (final p in _players) {
        _playerDiceValues[p.id] = _secureRandom.nextInt(max) + 1;
      }
      diceTickNotifier.value++;

      if (tickCount >= 12) {
        timer.cancel();
        final results = <String>[];
        for (final p in _players) {
          final rollVal = _secureRandom.nextInt(max) + 1;
          _playerDiceValues[p.id] = rollVal;
          results.add('${p.name}: $rollVal');
        }
        _isDiceRolling = false;

        _addHistory(
          playerName: 'ทอดลูกเต๋า (${_diceType.toUpperCase()})',
          change: 0,
          resultingLife: 0,
          description: results.join(' | '),
        );
        diceTickNotifier.value++;
        notifyListeners();
      }
    });
  }

  void exitDiceMode() {
    _diceTimer?.cancel();
    if (_showDiceMode || _isDiceRolling) {
      _showDiceMode = false;
      _isDiceRolling = false;
      diceModeNotifier.value = false;
      diceTickNotifier.value++;
      notifyListeners();
    }
  }

  int rollDice() {
    final max = _diceType == 'd20' ? 20 : 6;
    return _secureRandom.nextInt(max) + 1;
  }

  void setDiceType(String type) {
    if (_diceType != type) {
      _diceType = type;
      diceTickNotifier.value++;
      notifyListeners();
    }
  }

  void setThemeMode(String mode) {
    if (themeModeNotifier.value != mode) {
      themeModeNotifier.value = mode;
      notifyListeners();
    }
  }

  // Player management: player count changes dynamically based on player list size (min 2, max 6)
  bool get canAddPlayer => _players.length < 6;
  bool get canDeletePlayer => _players.length > 2;

  /// Returns the human-readable tabletop seat position for [index] based on current [playerCount].
  String getSeatPositionLabel(int index) {
    final total = _players.length;
    if (total <= 2) {
      return index == 0 ? 'บน' : 'ล่าง';
    } else if (total == 3) {
      const labels = ['บน', 'ซ้าย', 'ขวา'];
      return labels[index.clamp(0, 2)];
    } else if (total == 4) {
      const labels = ['บน', 'ซ้าย', 'ขวา', 'ล่าง'];
      return labels[index.clamp(0, 3)];
    } else if (total == 5) {
      const labels = ['บน', 'ซ้ายบน', 'ขวา', 'ซ้ายล่าง', 'ล่าง'];
      return labels[index.clamp(0, 4)];
    } else {
      const labels = ['บน', 'ซ้ายบน', 'ขวาบน', 'ซ้ายล่าง', 'ขวาล่าง', 'ล่าง'];
      return labels[index.clamp(0, 5)];
    }
  }

  void addPlayer(
    String name,
    Color color, {
    int? startingLife,
    String pattern = CardPatterns.none,
  }) {
    if (_players.length >= 6) return;

    final nextIndex = _players.length;
    final newPlayer = Player(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'Player ${nextIndex + 1}' : name.trim(),
      color: color,
      startingLife: startingLife ?? _defaultStartingHp,
      pattern: pattern,
    );
    _players.add(newPlayer);
    _unmodifiablePlayers = UnmodifiableListView(_players);
    _setLifeInternal(newPlayer.id, newPlayer.startingLife);
    _playerDiceValues[newPlayer.id] = 1;
    layoutVersionNotifier.value++;
    notifyListeners();
  }

  void updatePlayer(
    String id,
    String name,
    Color color,
    int startingLife, {
    String? pattern,
  }) {
    final index = _players.indexWhere((p) => p.id == id);
    if (index != -1) {
      final updated = _players[index].copyWith(
        name: name.trim().isEmpty ? _players[index].name : name.trim(),
        color: color,
        startingLife: startingLife,
        pattern: pattern,
      );
      _players[index] = updated;
      _unmodifiablePlayers = UnmodifiableListView(_players);
      layoutVersionNotifier.value++;
      notifyListeners();
    }
  }

  void deletePlayer(String id) {
    if (_players.length <= 2) return; // Maintain at least 2 players
    final index = _players.indexWhere((p) => p.id == id);
    if (index != -1) {
      final removed = _players.removeAt(index);
      _unmodifiablePlayers = UnmodifiableListView(_players);
      _playerLives.remove(removed.id);
      _lifeNotifiers.remove(removed.id)?.dispose();
      _playerDiceValues.remove(removed.id);
      layoutVersionNotifier.value++;
      notifyListeners();
    }
  }

  void reorderPlayers(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    reorderPlayerItem(oldIndex, newIndex);
  }

  void reorderPlayerItem(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    final player = _players.removeAt(oldIndex);
    _players.insert(newIndex, player);
    _unmodifiablePlayers = UnmodifiableListView(_players);
    layoutVersionNotifier.value++;
    notifyListeners();
  }

  void _addHistory({
    required String playerName,
    required int change,
    required int resultingLife,
    required String description,
  }) {
    _history.insert(
      0,
      HistoryEntry(
        timestamp: DateTime.now(),
        playerName: playerName,
        change: change,
        resultingLife: resultingLife,
        description: description,
      ),
    );
    if (_history.length > 100) {
      _history.removeLast();
    }
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}
