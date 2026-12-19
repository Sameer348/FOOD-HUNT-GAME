import 'dart:math';

import 'foods.dart';
import 'game_state.dart';

const levelCount = 120;

class Level {
  Level(this.number, this.name, this.state, this.colonies);

  /// 1..levelCount, or 0 for the daily challenge.
  final int number;
  final String name;
  final GameState state;
  final int colonies;

  /// 3 stars for one trip per colony, fewer for extra trips.
  int starsFor(int moves) {
    if (moves <= colonies) return 3;
    if (moves <= colonies + max(2, colonies ~/ 4)) return 2;
    return 1;
  }
}

final _cache = <int, Level>{};

/// Levels are generated deterministically from their number, so every
/// player gets the same puzzle and only the number needs saving.
Level buildLevel(int n) {
  assert(n >= 1 && n <= levelCount);
  final base = _cache[n] ??= _generate(seed: n * 7919 + 13, tier: n, number: n);
  return Level(base.number, base.name, base.state.copy(), base.colonies);
}

int dailySeed(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

Level buildDaily(DateTime day) =>
    _generate(seed: dailySeed(day) * 31, tier: 45 + day.day % 30, number: 0, daily: true);

Level _generate({required int seed, required int tier, required int number, bool daily = false}) {
  final rng = Random(seed);
  for (var i = 0; i < 4; i++) {
    rng.nextInt(1 << 16); // close seeds give alike first draws; skip them
  }
  final pool = daily ? foods.length : min(foods.length, 3 + tier ~/ 6);
  final food = daily ? foods[rng.nextInt(pool)] : foods[(number - 1) * 7 % pool];
  final mirror = number != 1 && rng.nextBool();
  final grid = parseFood(food, mirror: mirror);
  final lanes = tier <= 3 ? 2 : (tier <= 30 ? 3 : 4);
  var dock = tier <= 8 ? 5 : (tier <= 45 ? 4 : 3);
  final maxChunk = tier <= 4 ? 24 : (tier <= 20 ? 12 : (tier <= 60 ? 9 : 7));
  final minChunk = max(2, maxChunk ~/ 2 - 1);

  final counts = <int, int>{};
  for (final c in grid.cells) {
    if (c >= 0) counts[c] = (counts[c] ?? 0) + 1;
  }

  GameState? last;
  for (var attempt = 0; attempt < 60; attempt++) {
    if (attempt > 0 && attempt % 15 == 0) dock = min(7, dock + 1);
    final colonies = <Colony>[];
    final colors = counts.keys.toList()..sort();
    for (final color in colors) {
      var left = counts[color]!;
      while (left > 0) {
        final size = min(left, minChunk + rng.nextInt(maxChunk - minChunk + 1));
        colonies.add(Colony(color, size));
        left -= size;
      }
    }
    colonies.shuffle(rng);
    final laneLists = List.generate(lanes, (_) => <Colony>[]);
    for (var i = 0; i < colonies.length; i++) {
      laneLists[i % lanes].add(colonies[i]);
    }
    final state = GameState(
      width: grid.width,
      height: grid.height,
      cells: List.of(grid.cells),
      lanes: laneLists,
      dock: List.filled(dock, null),
    );
    last = state;
    if (solve(state) != null) {
      final name = daily ? 'Daily ${food.name}' : food.name;
      return Level(number, name, state, colonies.length);
    }
  }
  // Never reached for shipped levels (tests check all of them); keep the game alive anyway.
  return Level(number, food.name, last!, last.lanes.fold(0, (a, l) => a + l.length));
}

/// The move a careful player would make next, or null if none helps.
Move? bestMove(GameState s) {
  Move? best;
  var bestScore = -1 << 30;
  for (final m in s.legalMoves) {
    if (!s.isUseful(m)) continue;
    final c = s.colonyFor(m)!;
    final eats = s.preview(m);
    final left = c.ants - eats;
    var score = eats * 10;
    if (left == 0) score += 40;
    if (m.fromLane && left > 0) score -= 30;
    if (!m.fromLane && left > 0) score -= 5;
    if (score > bestScore) {
      bestScore = score;
      best = m;
    }
  }
  return best;
}

/// Greedy playthrough; returns the moves that clear the board, or null.
/// Always ends: every useful move eats food or empties a lane slot.
List<Move>? solve(GameState start) {
  final s = start.copy();
  final path = <Move>[];
  while (!s.won) {
    final m = bestMove(s);
    if (m == null) return null;
    if (s.apply(m).overflow) return null;
    path.add(m);
  }
  return path;
}

/// Hint: the first move of a winning line from here, else the best guess.
Move? hintFor(GameState s) {
  final path = solve(s);
  return (path != null && path.isNotEmpty) ? path.first : bestMove(s);
}
