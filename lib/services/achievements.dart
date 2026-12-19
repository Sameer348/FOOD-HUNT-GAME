import 'storage.dart';

class Achievement {
  const Achievement(this.id, this.title, this.detail, this.icon, this.done);
  final String id, title, detail, icon;
  final bool Function(Storage s) done;
}

/// Worked out from saved progress, so they can never get out of step.
final achievements = <Achievement>[
  Achievement('first', 'First Bite', 'Finish level 1', '🍒', (s) => s.completed >= 1),
  Achievement('ten', 'Picnic Regular', 'Finish 10 levels', '🧺', (s) => s.completed >= 10),
  Achievement('fifty', 'Feast Master', 'Finish 50 levels', '🍰', (s) => s.completed >= 50),
  Achievement('hundred', 'Colony Legend', 'Finish 100 levels', '👑', (s) => s.completed >= 100),
  Achievement('stars100', 'Star Gatherer', 'Collect 100 stars', '⭐', (s) => s.totalStars >= 100),
  Achievement('stars300', 'Shining Nest', 'Collect 300 stars', '🌟', (s) => s.totalStars >= 300),
  Achievement('daily1', 'Daily Forager', 'Beat a daily challenge', '📅', (s) => s.dailyDone.isNotEmpty),
  Achievement('daily7', 'Week of Treats', 'Beat 7 daily challenges', '🏆', (s) => s.dailyDone.length >= 7),
  Achievement('clean', 'Clean Plate', 'Win without hints or undo', '🍽️', (s) => s.cleanWin),
];
