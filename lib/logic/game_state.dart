/// Pure puzzle rules, no Flutter: the board of food pixels, the ant colonies
/// waiting in lanes, and the nest (dock) where unfinished colonies rest.
library;

class Colony {
  Colony(this.color, this.ants);
  final int color;
  int ants;
  Colony copy() => Colony(color, ants);
}

/// One pixel eaten by the ant standing at perimeter [stop].
class EatEvent {
  const EatEvent(this.stop, this.row, this.col);
  final int stop, row, col;
}

/// Which colony to send: the front of lane [index], or nest slot [index].
class Move {
  const Move.lane(this.index) : fromLane = true;
  const Move.dock(this.index) : fromLane = false;
  final bool fromLane;
  final int index;
  @override
  bool operator ==(Object other) => other is Move && other.fromLane == fromLane && other.index == index;
  @override
  int get hashCode => Object.hash(fromLane, index);
  @override
  String toString() => fromLane ? 'lane$index' : 'dock$index';
}

class MoveResult {
  MoveResult(this.colony, this.events, this.slot, this.overflow);
  final Colony colony;
  final List<EatEvent> events;

  /// Nest slot the colony rests in afterwards, or -1 if it is all eaten up.
  final int slot;

  /// True when leftovers had no free nest slot: the level is lost.
  final bool overflow;
}

class GameState {
  GameState({
    required this.width,
    required this.height,
    required this.cells,
    required this.lanes,
    required this.dock,
    this.moves = 0,
  }) : assert(cells.length == width * height);

  final int width, height;

  /// Colour id per cell (row-major), -1 = empty.
  final List<int> cells;

  /// Each lane is a queue; index 0 is the colony that can be sent.
  final List<List<Colony>> lanes;
  final List<Colony?> dock;
  int moves;

  GameState copy() => GameState(
        width: width,
        height: height,
        cells: List.of(cells),
        lanes: [for (final l in lanes) [for (final c in l) c.copy()]],
        dock: [for (final c in dock) c?.copy()],
        moves: moves,
      );

  int cell(int r, int c) => cells[r * width + c];
  int get remaining => cells.where((c) => c >= 0).length;
  bool get won => remaining == 0;
  int get freeSlots => dock.where((c) => c == null).length;

  /// Ants walk once around the board, clockwise from the bottom-left corner:
  /// along the bottom (looking up), up the right side (looking left), along
  /// the top (looking down), down the left side (looking right).
  int get stopCount => 2 * width + 2 * height;

  /// The first food pixel an ant at [stop] can see, as row*width+col, or -1.
  int exposedAt(int stop, [List<int>? board]) {
    final b = board ?? cells;
    final w = width, h = height;
    if (stop < w) {
      for (var r = h - 1; r >= 0; r--) {
        if (b[r * w + stop] >= 0) return r * w + stop;
      }
    } else if (stop < w + h) {
      final r = h - 1 - (stop - w);
      for (var c = w - 1; c >= 0; c--) {
        if (b[r * w + c] >= 0) return r * w + c;
      }
    } else if (stop < 2 * w + h) {
      final c = w - 1 - (stop - w - h);
      for (var r = 0; r < h; r++) {
        if (b[r * w + c] >= 0) return r * w + c;
      }
    } else {
      final r = stop - 2 * w - h;
      for (var c = 0; c < w; c++) {
        if (b[r * w + c] >= 0) return r * w + c;
      }
    }
    return -1;
  }

  /// One lap: at each stop, if the visible pixel matches, one ant eats it.
  List<EatEvent> lap(Colony colony, {bool apply = false}) {
    final b = apply ? cells : List.of(cells);
    final out = <EatEvent>[];
    var ants = colony.ants;
    for (var s = 0; s < stopCount && ants > 0; s++) {
      final i = exposedAt(s, b);
      if (i >= 0 && b[i] == colony.color) {
        b[i] = -1;
        ants--;
        out.add(EatEvent(s, i ~/ width, i % width));
      }
    }
    return out;
  }

  Colony? colonyFor(Move m) {
    if (m.fromLane) {
      return m.index < lanes.length && lanes[m.index].isNotEmpty ? lanes[m.index].first : null;
    }
    return m.index < dock.length ? dock[m.index] : null;
  }

  List<Move> get legalMoves => [
        for (var i = 0; i < lanes.length; i++)
          if (lanes[i].isNotEmpty) Move.lane(i),
        for (var i = 0; i < dock.length; i++)
          if (dock[i] != null) Move.dock(i),
      ];

  /// How many pixels [m] would eat, without changing anything.
  int preview(Move m) {
    final c = colonyFor(m);
    return c == null ? 0 : lap(c).length;
  }

  /// A move that cannot overflow the nest and changes something.
  bool isUseful(Move m) {
    final c = colonyFor(m);
    if (c == null) return false;
    final eats = lap(c).length;
    if (!m.fromLane) return eats > 0; // returns to its own slot
    return eats == c.ants || freeSlots > 0;
  }

  /// No move can help any more: the level is lost.
  bool get stuck => !won && !legalMoves.any(isUseful);

  MoveResult apply(Move m) {
    final colony = colonyFor(m);
    if (colony == null) throw ArgumentError('No colony at $m');
    var home = -1;
    if (m.fromLane) {
      lanes[m.index].removeAt(0);
    } else {
      dock[m.index] = null;
      home = m.index;
    }
    final events = lap(colony, apply: true);
    colony.ants -= events.length;
    moves++;
    var slot = -1;
    var overflow = false;
    if (colony.ants > 0) {
      slot = home >= 0 ? home : dock.indexOf(null);
      if (slot < 0) {
        overflow = true;
      } else {
        dock[slot] = colony;
      }
    }
    return MoveResult(colony, events, slot, overflow);
  }
}
