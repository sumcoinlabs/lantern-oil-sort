import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'rules/oil_sort_rules.dart';

class LanternProgress {
  LanternProgress({
    required this.completed,
    required this.coins,
    required this.board,
  });

  final bool completed;
  final int coins;
  final List<Lantern>? board;
}

class LanternProgressStore {
  static const _completedKey = 'lantern.completed';
  static const _coinsKey = 'lantern.coins';
  static const _boardKey = 'lantern.board';

  Future<LanternProgress> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_boardKey);
    List<Lantern>? board;
    if (raw != null) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      board = decoded
          .map(
            (item) => Lantern.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    }
    return LanternProgress(
      completed: prefs.getBool(_completedKey) ?? false,
      coins: prefs.getInt(_coinsKey) ?? 0,
      board: board,
    );
  }

  Future<void> saveBoard(List<Lantern> board) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _boardKey,
      jsonEncode(board.map((lantern) => lantern.toJson()).toList()),
    );
  }

  Future<void> markCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey, true);
    await prefs.remove(_boardKey);
  }

  Future<void> clearBoard() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_boardKey);
  }

  /// True once the player pressed Continue on the first-launch age gate.
  Future<bool> hasAnsweredAgeGate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('lantern.ageGateAnswered') ?? false;
  }

  /// The recorded "I am 16 or older" answer, or null before the gate.
  Future<bool?> isSixteenOrOlder() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('lantern.ageGateAnswered') ?? false)) return null;
    return prefs.getBool('lantern.age16OrOlder') ?? true;
  }

  /// Records the age-gate checkbox. Unchecked is stored as not 16 or older.
  Future<void> saveAgeAnswer({required bool sixteenOrOlder}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lantern.age16OrOlder', sixteenOrOlder);
    await prefs.setBool('lantern.ageGateAnswered', true);
  }

  Future<void> setCoins(int coins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_coinsKey, coins);
  }
}
