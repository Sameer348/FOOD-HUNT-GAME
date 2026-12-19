import 'package:ant_feast/logic/foods.dart';
import 'package:ant_feast/logic/game_state.dart';
import 'package:ant_feast/logic/levels.dart';
import 'package:flutter_test/flutter_test.dart';

GameState tiny(List<int> cells, int w, List<List<Colony>> lanes, {int dock = 2}) => GameState(
      width: w,
      height: cells.length ~/ w,
      cells: cells,
      lanes: lanes,
      dock: List.filled(dock, null),
    );

void main() {
  test('exposedAt sees the first pixel from each side', () {
    // 2x2: 0 1 / 2 3
    final s = tiny([0, 1, 2, 3], 2, []);
    expect(s.exposedAt(0), 2); // bottom, col 0 -> row 1
    expect(s.exposedAt(2), 3); // right side, bottom row
    expect(s.exposedAt(4), 1); // top, col 1
    expect(s.exposedAt(7), 2); // left side, row 1
  });

  test('a lap eats only matching visible pixels, one per stop', () {
    final s = tiny([0, 0, 1, 0], 2, [
      [Colony(0, 5)],
    ]);
    final r = s.apply(const Move.lane(0));
    expect(r.events.length, 3);
    expect(s.cells, [-1, -1, 1, -1]);
    expect(r.colony.ants, 2);
    expect(r.slot, 0);
    expect(s.dock[0]!.ants, 2);
  });

  test('leftover ants with a full nest overflow', () {
    final s = tiny([1], 1, [
      [Colony(0, 1), Colony(1, 1)],
    ], dock: 0);
    expect(s.apply(const Move.lane(0)).overflow, isTrue);
  });

  test('stuck when nothing useful is left', () {
    final s = tiny([1], 1, [
      [Colony(0, 1)],
    ], dock: 0);
    expect(s.stuck, isTrue);
  });

  test('copy is independent (undo safety)', () {
    final s = tiny([0], 1, [
      [Colony(0, 1)],
    ]);
    final snap = s.copy();
    s.apply(const Move.lane(0));
    expect(s.won, isTrue);
    expect(snap.won, isFalse);
    expect(snap.lanes[0].first.ants, 1);
  });

  test('every food template parses to a rectangle with food', () {
    for (final f in foods) {
      final g = parseFood(f);
      expect(g.cells.length, g.width * g.height, reason: f.name);
      expect(g.cells.where((c) => c >= 0), isNotEmpty, reason: f.name);
      expect(g.width, lessThanOrEqualTo(14), reason: f.name);
    }
  });

  test('all $levelCount levels are solvable and ant counts match food', () {
    for (var n = 1; n <= levelCount; n++) {
      final l = buildLevel(n);
      final s = l.state;
      final ants = <int, int>{};
      for (final lane in s.lanes) {
        for (final c in lane) {
          ants[c.color] = (ants[c.color] ?? 0) + c.ants;
        }
      }
      final food = <int, int>{};
      for (final c in s.cells) {
        if (c >= 0) food[c] = (food[c] ?? 0) + 1;
      }
      expect(ants, food, reason: 'level $n');
      final path = solve(s);
      expect(path, isNotNull, reason: 'level $n unsolvable');
      expect(l.starsFor(path!.length), greaterThanOrEqualTo(1));
    }
  });

  test('daily challenges for a year are solvable and stable per day', () {
    final d0 = DateTime(2027, 1, 1);
    for (var i = 0; i < 365; i++) {
      final d = d0.add(Duration(days: i));
      expect(solve(buildDaily(d).state), isNotNull, reason: '$d');
    }
    expect(buildDaily(d0).state.cells, buildDaily(d0).state.cells);
  });

  test('hint gives a useful move', () {
    final s = buildLevel(5).state;
    final m = hintFor(s)!;
    expect(s.isUseful(m), isTrue);
  });
}
