import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/particles.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../logic/game_state.dart';
import '../logic/levels.dart';
import '../services/audio.dart';
import 'ant_painter.dart';

enum EndReason { won, nestFull, noMoves }

/// Gameplay: renders the food board, the nest and the colony lanes, plays
/// marching laps, and reports the end of the level. Rules live in [GameState].
class AntFeastGame extends FlameGame {
  AntFeastGame(this.level, {required this.onEnd}) : _initial = level.state.copy() {
    state = level.state;
    visible = List.of(state.cells);
  }

  final Level level;
  final GameState _initial;
  final void Function(EndReason reason) onEnd;
  late GameState state;

  /// What is drawn: lags behind [state] while ants are still walking.
  late List<int> visible;
  final _history = <GameState>[];
  final changed = ValueNotifier(0);
  bool usedHelp = false;
  bool ended = false;
  Move? hint;
  _March? _march;
  final _fading = <int, double>{};
  double _t = 0;
  late _Layout _l;

  int get totalFood => _initial.remaining;
  int get eatenShown => totalFood - visible.where((c) => c >= 0).length;
  bool get busy => _march != null;
  bool get canUndo => _history.isNotEmpty && !busy;

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async => add(_BoardView());

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _l = _Layout(size.toSize(), state);
  }

  void _notify() => changed.value++;

  void tapMove(Move m) {
    if (busy || ended || state.colonyFor(m) == null) return;
    final from = m.fromLane ? _l.laneFront(m.index).center : _l.dock(m.index).center;
    _history.add(state.copy());
    final colonyBefore = state.colonyFor(m)!.copy();
    final result = state.apply(m);
    hint = null;
    final to = result.slot >= 0 ? _l.dock(result.slot).center : _l.exit;
    _march = _March(_l, state, from, to, colonyBefore, result);
    Audio.instance.play(Sfx.march);
    Audio.instance.buzz();
    _notify();
  }

  void undo() {
    if (!canUndo) return;
    state = _history.removeLast();
    visible = List.of(state.cells);
    _fading.clear();
    ended = false;
    usedHelp = true;
    hint = null;
    Audio.instance.play(Sfx.undo);
    _notify();
  }

  void restart() {
    _march = null;
    state = _initial.copy();
    visible = List.of(state.cells);
    _history.clear();
    _fading.clear();
    ended = false;
    usedHelp = false;
    hint = null;
    _notify();
  }

  /// Highlights a good colony; returns false if there is nothing to show.
  bool showHint() {
    if (busy || ended) return false;
    hint = hintFor(state);
    if (hint == null) return false;
    usedHelp = true;
    Audio.instance.play(Sfx.hint);
    _notify();
    return true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    _fading.updateAll((_, v) => v - dt);
    _fading.removeWhere((_, v) => v <= 0);
    final m = _march;
    if (m == null) return;
    m.dist += m.speed * dt * (m.ants == 0 ? 3 : 1); // finished colonies hurry home
    while (m.next < m.events.length && m.events[m.next].$1 <= m.dist) {
      final e = m.events[m.next++].$2;
      final i = e.row * state.width + e.col;
      final color = AppColors.food[visible[i]];
      visible[i] = -1;
      _fading[i] = 0.25;
      m.ants--;
      _burst(_l.cell(e.row, e.col).center, color);
      Audio.instance.play(Sfx.eat);
      _notify();
    }
    if (m.dist >= m.length + m.spacing * m.shown) {
      _march = null;
      visible = List.of(state.cells); // exact sync after the animation
      if (m.result.overflow) {
        _end(EndReason.nestFull);
      } else if (state.won) {
        _end(EndReason.won);
      } else if (state.stuck) {
        _end(EndReason.noMoves);
      }
      _notify();
    }
  }

  void _end(EndReason r) {
    ended = true;
    Audio.instance.play(r == EndReason.won ? Sfx.win : Sfx.fail);
    if (r == EndReason.won) _confetti();
    onEnd(r);
  }

  final _rng = Random();

  void _burst(Offset at, Color color) {
    add(ParticleSystemComponent(
      position: Vector2(at.dx, at.dy),
      particle: Particle.generate(
        count: 10,
        lifespan: 0.55,
        generator: (i) {
          final a = _rng.nextDouble() * pi * 2;
          final v = 40 + _rng.nextDouble() * 90;
          return AcceleratedParticle(
            acceleration: Vector2(0, 260),
            speed: Vector2(cos(a) * v, sin(a) * v - 60),
            child: CircleParticle(
              radius: 1.5 + _rng.nextDouble() * 2.5,
              paint: Paint()..color = i.isEven ? color : Colors.white,
            ),
          );
        },
      ),
    ));
  }

  void _confetti() {
    final w = size.x;
    add(ParticleSystemComponent(
      particle: Particle.generate(
        count: 90,
        lifespan: 2.2,
        generator: (i) {
          final c = AppColors.food[i % 6];
          return AcceleratedParticle(
            position: Vector2(_rng.nextDouble() * w, -10),
            acceleration: Vector2(0, 220),
            speed: Vector2((_rng.nextDouble() - 0.5) * 160, _rng.nextDouble() * 120),
            child: ComputedParticle(
              renderer: (canvas, p) {
                canvas.rotate(p.progress * 12);
                canvas.drawRect(const Rect.fromLTWH(-3, -4.5, 6, 9), Paint()..color = c);
              },
            ),
          );
        },
      ),
    ));
  }
}

/// Screen positions for everything, recomputed on resize.
class _Layout {
  _Layout(Size size, GameState s)
      : w = size.width,
        h = size.height,
        cols = s.width,
        rows = s.height,
        lanes = s.lanes.length,
        slots = s.dock.length {
    const pad = 14.0;
    slot = min(64.0, (w - 2 * pad - (slots - 1) * 10) / slots);
    laneW = min(110.0, (w - 2 * pad - (lanes - 1) * 12) / lanes);
    chip = min(laneW, 78.0);
    final lanesH = chip + 2 * chip * 0.55 + 16;
    final boardArea = max(120.0, h - lanesH - slot - 46);
    // Room for the trail and placemat (1.3 cells) on every side.
    cellSize = min((w - 2 * pad) / (cols + 3.2), boardArea / (rows + 3.2));
    final bw = cellSize * cols, bh = cellSize * rows;
    board = Rect.fromLTWH((w - bw) / 2, max(cellSize * 1.5, (boardArea - bh) / 2), bw, bh);
    trail = board.inflate(cellSize * 0.75);
    dockY = boardArea + 14;
    lanesY = dockY + slot + 22;
  }

  final double w, h;
  final int cols, rows, lanes, slots;
  late final double slot, laneW, chip, cellSize, dockY, lanesY;
  late final Rect board, trail;

  double get antSize => (cellSize * 1.1).clamp(12.0, 28.0);
  Rect cell(int r, int c) => Rect.fromLTWH(board.left + c * cellSize, board.top + r * cellSize, cellSize, cellSize);

  Rect dock(int i) {
    final total = slots * slot + (slots - 1) * 10;
    return Rect.fromLTWH((w - total) / 2 + i * (slot + 10), dockY, slot, slot);
  }

  double laneX(int i) {
    final total = lanes * laneW + (lanes - 1) * 12;
    return (w - total) / 2 + i * (laneW + 12) + laneW / 2;
  }

  Rect laneFront(int i) => Rect.fromCenter(center: Offset(laneX(i), lanesY + chip / 2), width: chip, height: chip);

  Rect laneQueued(int i, int k) {
    final s = chip * 0.55;
    return Rect.fromCenter(center: Offset(laneX(i), lanesY + chip + 8 + s * (k - 0.5)), width: s * 1.6, height: s - 4);
  }

  Offset get exit => Offset(trail.left - cellSize * 2, trail.bottom + cellSize);
}

/// One colony's lap around the board, as distances along a path.
class _March {
  _March(_Layout l, GameState s, Offset from, Offset to, Colony colony, this.result)
      : color = AppColors.food[colony.color],
        ants = colony.ants,
        shown = min(colony.ants, 7) {
    final bl = l.trail.bottomLeft, br = l.trail.bottomRight, tr = l.trail.topRight, tl = l.trail.topLeft;
    points = [from, bl, br, tr, tl, bl, to];
    var acc = 0.0;
    cum = [0];
    for (var i = 1; i < points.length; i++) {
      acc += (points[i] - points[i - 1]).distance;
      cum.add(acc);
    }
    length = acc;
    final lap = l.trail.width * 2 + l.trail.height * 2;
    speed = max(260.0, lap / 2.1);
    spacing = l.antSize * 0.8;
    final w = s.width, h = s.height;
    double arcOf(int stop) {
      if (stop < w) return cum[1] + (l.cell(0, stop).center.dx - bl.dx);
      if (stop < w + h) return cum[2] + (br.dy - l.cell(h - 1 - (stop - w), 0).center.dy);
      if (stop < 2 * w + h) return cum[3] + (tr.dx - l.cell(0, w - 1 - (stop - w - h)).center.dx);
      return cum[4] + (l.cell(stop - 2 * w - h, 0).center.dy - tl.dy);
    }

    events = [for (final e in result.events) (arcOf(e.stop), e)];
    antSize = l.antSize;
  }

  final MoveResult result;
  final Color color;
  int ants;
  final int shown;
  late final List<Offset> points;
  late final List<double> cum;
  late final double length, speed, spacing, antSize;
  late final List<(double, EatEvent)> events;
  int next = 0;
  double dist = 0;

  (Offset, double) at(double d) {
    d = d.clamp(0, length);
    var i = 1;
    while (i < cum.length - 1 && cum[i] < d) {
      i++;
    }
    final a = points[i - 1], b = points[i];
    final seg = cum[i] - cum[i - 1];
    final t = seg == 0 ? 0.0 : (d - cum[i - 1]) / seg;
    final dir = b - a;
    return (Offset.lerp(a, b, t)!, atan2(dir.dy, dir.dx));
  }
}

class _BoardView extends PositionComponent with TapCallbacks, HasGameReference<AntFeastGame> {
  static final _count = TextPaint(
    style: const TextStyle(fontFamily: 'Roboto', color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, shadows: [
      Shadow(color: Color(0x6629243A), offset: Offset(0, 1.5), blurRadius: 2),
    ]),
  );
  static final _small = TextPaint(
    style: const TextStyle(fontFamily: 'Roboto', color: AppColors.dark, fontWeight: FontWeight.w800, fontSize: 12),
  );

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void onTapDown(TapDownEvent event) {
    final p = event.localPosition.toOffset();
    final g = game;
    final l = g._l;
    for (var i = 0; i < g.state.lanes.length; i++) {
      if (l.laneFront(i).inflate(6).contains(p)) return g.tapMove(Move.lane(i));
    }
    for (var i = 0; i < g.state.dock.length; i++) {
      if (l.dock(i).inflate(4).contains(p)) return g.tapMove(Move.dock(i));
    }
  }

  @override
  void render(Canvas canvas) {
    final g = game;
    final l = g._l;
    final s = g.state;
    final t = g._t;

    // Placemat and ant trail.
    final mat = RRect.fromRectAndRadius(l.trail.inflate(l.cellSize * 0.55), Radius.circular(l.cellSize * 1.2));
    canvas.drawRRect(mat.shift(const Offset(0, 5)), Paint()..color = const Color(0x1A29243A));
    canvas.drawRRect(mat, Paint()..color = Colors.white);
    final dot = Paint()..color = const Color(0x33A0673F);
    final per = 2 * (l.trail.width + l.trail.height);
    final n = (per / 9).floor();
    for (var i = 0; i < n; i++) {
      canvas.drawCircle(_perimeterPoint(l.trail, i * per / n), 1.6, dot);
    }
    final grid = Paint()..color = const Color(0x0F29243A);
    for (var r = 0; r < s.height; r++) {
      for (var c = 0; c < s.width; c++) {
        final rect = l.cell(r, c);
        final v = g.visible[r * s.width + c];
        if (v >= 0) {
          drawPixel(canvas, rect, AppColors.food[v]);
        } else {
          canvas.drawCircle(rect.center, l.cellSize * 0.08, grid);
          final f = g._fading[r * s.width + c];
          if (f != null) {
            // Pixel shrinks away just after it is eaten.
            final k = f / 0.25;
            canvas.drawCircle(rect.center, l.cellSize * 0.5 * k, Paint()..color = Colors.white.withValues(alpha: k));
          }
        }
      }
    }

    // Nest slots.
    for (var i = 0; i < s.dock.length; i++) {
      final r = l.dock(i);
      final rr = RRect.fromRectAndRadius(r, Radius.circular(r.width * 0.3));
      canvas.drawRRect(rr, Paint()..color = const Color(0x1429243A));
      // A colony still walking its lap only appears in the nest once it arrives.
      final c = g._march?.result.slot == i ? null : s.dock[i];
      if (c != null) {
        _chip(canvas, r, c, t, highlight: g.hint == Move.dock(i));
      } else {
        canvas.drawRRect(
          rr.deflate(3),
          Paint()
            ..color = const Color(0x3329243A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }

    // Lanes: front colony is tappable, the next ones wait below.
    for (var i = 0; i < s.lanes.length; i++) {
      final lane = s.lanes[i];
      if (lane.isEmpty) {
        final r = l.laneFront(i);
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.deflate(6), Radius.circular(r.width * 0.3)),
          Paint()..color = const Color(0x0F29243A),
        );
        continue;
      }
      _chip(canvas, l.laneFront(i), lane.first, t, highlight: g.hint == Move.lane(i), bob: true);
      for (var k = 1; k < min(3, lane.length); k++) {
        final r = l.laneQueued(i, k);
        final c = AppColors.food[lane[k].color];
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, Radius.circular(r.height / 2)),
          Paint()..color = c.withValues(alpha: k == 1 ? 0.85 : 0.5),
        );
        _count.render(canvas, '${lane[k].ants}', Vector2(r.center.dx, r.center.dy), anchor: Anchor.center);
      }
      if (lane.length > 3) {
        final r = l.laneQueued(i, 3);
        _small.render(canvas, '+${lane.length - 3}', Vector2(r.center.dx, r.top + 4), anchor: Anchor.topCenter);
      }
    }

    // Marching colony.
    final m = g._march;
    if (m != null) {
      for (var k = 0; k < m.shown; k++) {
        final (p, a) = m.at(m.dist - k * m.spacing);
        drawAnt(canvas, p, m.antSize, m.color, angle: a, phase: t * 18 + k);
      }
      final (head, _) = m.at(m.dist);
      final badge = Rect.fromCenter(center: head + Offset(0, -m.antSize * 0.9), width: 30, height: 20);
      canvas.drawRRect(RRect.fromRectAndRadius(badge, const Radius.circular(10)), Paint()..color = AppColors.dark);
      _count.render(canvas, '${m.ants}', Vector2(badge.center.dx, badge.center.dy), anchor: Anchor.center);
    }
  }

  void _chip(Canvas canvas, Rect r, Colony c, double t, {bool highlight = false, bool bob = false}) {
    final color = AppColors.food[c.color];
    final y = bob ? sin(t * 3 + r.left) * 2 : 0.0;
    final rect = r.shift(Offset(0, y)).deflate(3);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(rect.width * 0.28));
    canvas.drawRRect(rr.shift(const Offset(0, 4)), Paint()..color = Color.lerp(color, AppColors.dark, 0.35)!);
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(color, Colors.white, 0.3)!, color],
        ).createShader(rect),
    );
    if (highlight) {
      final pulse = 0.5 + 0.5 * sin(t * 8);
      canvas.drawRRect(
        rr.inflate(4 + pulse * 3),
        Paint()
          ..color = AppColors.dark.withValues(alpha: 0.4 + pulse * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    drawAnt(canvas, rect.center + Offset(0, -rect.height * 0.12), rect.width * 0.62,
        Color.lerp(color, Colors.white, 0.6)!,
        angle: -pi / 2, phase: bob ? t * 6 : 0);
    _count.render(canvas, '${c.ants}', Vector2(rect.center.dx, rect.bottom - rect.height * 0.2),
        anchor: Anchor.center);
  }

  static Offset _perimeterPoint(Rect r, double d) {
    if (d < r.width) return Offset(r.left + d, r.bottom);
    d -= r.width;
    if (d < r.height) return Offset(r.right, r.bottom - d);
    d -= r.height;
    if (d < r.width) return Offset(r.right - d, r.top);
    d -= r.width;
    return Offset(r.left, r.top + d);
  }
}
