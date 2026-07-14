import 'package:shared_preferences/shared_preferences.dart';

/// Simple local persistence for player records.
class GameStorage {
  GameStorage._();

  static const _kBestScore = 'best_score';
  static const _kBestStreak = 'best_streak';
  static const _kScarabs = 'total_scarabs';
  static const _kRounds = 'rounds_completed';
  static const _kBestLevel = 'best_level';

  static Future<PlayerRecords> load() async {
    final prefs = await SharedPreferences.getInstance();
    return PlayerRecords(
      bestScore: prefs.getInt(_kBestScore) ?? 0,
      bestStreak: prefs.getInt(_kBestStreak) ?? 0,
      totalScarabs: prefs.getInt(_kScarabs) ?? 0,
      roundsCompleted: prefs.getInt(_kRounds) ?? 0,
      bestLevel: prefs.getInt(_kBestLevel) ?? 0,
    );
  }

  static Future<PlayerRecords> save({
    required int score,
    required int streak,
    required int scarabsFound,
    required int roundsCompleted,
    required int bestLevel,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final bs = _max(prefs.getInt(_kBestScore) ?? 0, score);
    final bst = _max(prefs.getInt(_kBestStreak) ?? 0, streak);
    final sc = (prefs.getInt(_kScarabs) ?? 0) + scarabsFound;
    final rnd = (prefs.getInt(_kRounds) ?? 0) + roundsCompleted;
    final bl = _max(prefs.getInt(_kBestLevel) ?? 0, bestLevel);

    await prefs.setInt(_kBestScore, bs);
    await prefs.setInt(_kBestStreak, bst);
    await prefs.setInt(_kScarabs, sc);
    await prefs.setInt(_kRounds, rnd);
    await prefs.setInt(_kBestLevel, bl);

    return PlayerRecords(
      bestScore: bs,
      bestStreak: bst,
      totalScarabs: sc,
      roundsCompleted: rnd,
      bestLevel: bl,
    );
  }

  static int _max(int a, int b) => a > b ? a : b;
}

class PlayerRecords {
  const PlayerRecords({
    required this.bestScore,
    required this.bestStreak,
    required this.totalScarabs,
    required this.roundsCompleted,
    required this.bestLevel,
  });

  final int bestScore;
  final int bestStreak;
  final int totalScarabs;
  final int roundsCompleted;
  final int bestLevel;
}
