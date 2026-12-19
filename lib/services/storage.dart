import 'package:shared_preferences/shared_preferences.dart';

import '../logic/levels.dart';

/// All progress and settings, kept only on this device (SharedPreferences).
/// Nothing here is ever sent anywhere.
class Storage {
  Storage._(this._p);
  static late Storage instance;
  final SharedPreferences _p;

  static Future<void> init() async => instance = Storage._(await SharedPreferences.getInstance());

  bool _b(String k, bool d) => _p.getBool(k) ?? d;
  int _i(String k, int d) => _p.getInt(k) ?? d;

  bool get music => _b('music', true);
  set music(bool v) => _p.setBool('music', v);
  bool get sfx => _b('sfx', true);
  set sfx(bool v) => _p.setBool('sfx', v);
  bool get haptics => _b('haptics', true);
  set haptics(bool v) => _p.setBool('haptics', v);
  bool get tutorialSeen => _b('tutorialSeen', false);
  set tutorialSeen(bool v) => _p.setBool('tutorialSeen', v);

  /// Highest level that can be played.
  int get unlocked => _i('unlocked', 1).clamp(1, levelCount);
  int stars(int level) => _i('stars_$level', 0);
  int best(int level) => _i('best_$level', 0);
  int get totalStars => [for (var n = 1; n <= levelCount; n++) stars(n)].fold(0, (a, b) => a + b);
  int get completed => [for (var n = 1; n <= levelCount; n++) if (stars(n) > 0) n].length;
  int get totalScore => _i('totalScore', 0);

  int get hints => _i('hints', 5);
  set hints(int v) => _p.setInt('hints', v.clamp(0, 99));

  List<String> get dailyDone => _p.getStringList('dailyDone') ?? const [];
  bool get cleanWin => _b('cleanWin', false);

  static String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
  bool dailyCompleted(DateTime d) => dailyDone.contains(dayKey(d));

  /// Saves a win and returns true if it improved anything.
  Future<void> recordWin(int level, int stars, int score, {required bool clean}) async {
    if (stars > this.stars(level)) await _p.setInt('stars_$level', stars);
    if (score > best(level)) {
      await _p.setInt('totalScore', totalScore + score - best(level));
      await _p.setInt('best_$level', score);
    }
    if (level == unlocked && level < levelCount) await _p.setInt('unlocked', level + 1);
    if (clean) await _p.setBool('cleanWin', true);
  }

  /// Daily win: remembered for the day and rewards one hint, once.
  Future<void> recordDaily(DateTime d, {required bool clean}) async {
    if (dailyCompleted(d)) return;
    await _p.setStringList('dailyDone', [...dailyDone, dayKey(d)]);
    hints = hints + 1;
    if (clean) await _p.setBool('cleanWin', true);
  }

  Future<void> resetProgress() async {
    for (final k in _p.getKeys().toList()) {
      if (!const {'music', 'sfx', 'haptics'}.contains(k)) await _p.remove(k);
    }
  }
}
