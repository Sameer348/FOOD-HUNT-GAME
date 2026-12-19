import 'dart:math';

import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../game/ant_painter.dart';
import '../services/audio.dart';

const easeOut = Cubic(0.23, 1, 0.32, 1);

/// Fade + slight rise between screens.
Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, a, _, child) {
        final c = CurvedAnimation(parent: a, curve: easeOut);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(c),
            child: child,
          ),
        );
      },
    );

/// Screen background: soft gradient, centred and width-capped for tablets.
class GameBackground extends StatelessWidget {
  const GameBackground({super.key, required this.child, this.maxWidth = 560});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
          ),
        ),
      );
}

/// Anything pressable: scales down a touch, clicks and buzzes.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.label});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) => setState(() => _down = v);
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTap: enabled
            ? () {
                Audio.instance.play(Sfx.tap);
                Audio.instance.buzz();
                widget.onTap!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? 0.95 : 1,
          duration: const Duration(milliseconds: 140),
          curve: easeOut,
          child: AnimatedOpacity(
            opacity: enabled ? 1 : 0.45,
            duration: const Duration(milliseconds: 150),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Chunky rounded gradient button with a 3D base.
class BigButton extends StatelessWidget {
  const BigButton(this.text, {super.key, this.icon, this.color = AppColors.purple, this.onTap, this.small = false});
  final String text;
  final IconData? icon;
  final Color color;
  final VoidCallback? onTap;
  final bool small;
  @override
  Widget build(BuildContext context) {
    final h = small ? 50.0 : 62.0;
    return Pressable(
      onTap: onTap,
      label: text,
      child: Container(
        height: h,
        decoration: BoxDecoration(
          color: Color.lerp(color, AppColors.dark, 0.3),
          borderRadius: BorderRadius.circular(h / 2),
        ),
        padding: const EdgeInsets.only(bottom: 5),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(color, Colors.white, 0.25)!, color],
            ),
            borderRadius: BorderRadius.circular(h / 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, color: Colors.white, size: small ? 22 : 26), const SizedBox(width: 10)],
              Flexible(
                child: Text(
                  text,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: small ? 18 : 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round icon button (pause, settings, back...).
class RoundButton extends StatelessWidget {
  const RoundButton(this.icon,
      {super.key, required this.label, this.onTap, this.color = Colors.white, this.badge, this.size = 52});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final String? badge;
  final double size;
  @override
  Widget build(BuildContext context) {
    final fg = color == Colors.white ? AppColors.dark : Colors.white;
    return Pressable(
      onTap: onTap,
      label: label,
      child: SizedBox(
        width: size + 6,
        height: size + 6,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: Color(0x2229243A), offset: Offset(0, 4), blurRadius: 0)],
              ),
              child: Icon(icon, color: fg, size: size * 0.5),
            ),
            if (badge != null)
              Positioned(
                right: 0,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.pink, borderRadius: BorderRadius.circular(10)),
                  child: Text(badge!,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// White rounded card.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(20)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [BoxShadow(color: Color(0x1F29243A), offset: Offset(0, 8), blurRadius: 24)],
        ),
        // Material (not a coloured box) so list tiles inside show their ink.
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          child: Padding(padding: padding, child: child),
        ),
      );
}

class Stars extends StatelessWidget {
  const Stars(this.count, {super.key, this.size = 16});
  final int count;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(Icons.star_rounded, size: size, color: i < count ? AppColors.yellow : const Color(0x2629243A)),
        ],
      );
}

/// Title text with a coloured outline, used for headings.
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.size = 30});
  final String text;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: AppColors.dark, letterSpacing: -0.5),
      );
}

/// A static ant in a widget tree.
class AntIcon extends StatelessWidget {
  const AntIcon({super.key, this.color = AppColors.purple, this.size = 40, this.angle = 0, this.phase = 0});
  final Color color;
  final double size, angle, phase;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _AntPainter(color, angle, phase)),
      );
}

class _AntPainter extends CustomPainter {
  _AntPainter(this.color, this.angle, this.phase);
  final Color color;
  final double angle, phase;
  @override
  void paint(Canvas canvas, Size size) =>
      drawAnt(canvas, size.center(Offset.zero), size.width, color, angle: angle, phase: phase);
  @override
  bool shouldRepaint(_AntPainter o) => o.color != color || o.angle != angle || o.phase != phase;
}

/// A line of colourful ants marching across, looping forever.
class MarchingAnts extends StatefulWidget {
  const MarchingAnts({super.key, this.height = 44});
  final double height;
  @override
  State<MarchingAnts> createState() => _MarchingAntsState();
}

class _MarchingAntsState extends State<MarchingAnts> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          size: Size.infinite,
          painter: _MarchPainter(still ? 0.3 : _c.value, widget.height),
        ),
      ),
    );
  }
}

class _MarchPainter extends CustomPainter {
  _MarchPainter(this.t, this.h);
  final double t, h;
  @override
  void paint(Canvas canvas, Size size) {
    const n = 6;
    final span = size.width + h * n;
    for (var i = 0; i < n; i++) {
      final x = (t * span + i * h * 1.1) % span - h;
      final y = size.height / 2 + sin(t * pi * 16 + i) * 2;
      drawAnt(canvas, Offset(x, y), h * 0.9, AppColors.food[i % 6], phase: t * 120 + i);
    }
  }

  @override
  bool shouldRepaint(_MarchPainter o) => o.t != t;
}

/// Small rendering of a food board, for previews.
class FoodPreview extends StatelessWidget {
  const FoodPreview({super.key, required this.cells, required this.width, required this.height});
  final List<int> cells;
  final int width, height;
  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: width / height,
        child: CustomPaint(painter: _FoodPainter(cells, width, height)),
      );
}

class _FoodPainter extends CustomPainter {
  _FoodPainter(this.cells, this.w, this.h);
  final List<int> cells;
  final int w, h;
  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width / w, size.height / h);
    for (var i = 0; i < cells.length; i++) {
      if (cells[i] < 0) continue;
      drawPixel(canvas, Rect.fromLTWH((i % w) * s, (i ~/ w) * s, s, s), AppColors.food[cells[i]]);
    }
  }

  @override
  bool shouldRepaint(_FoodPainter o) => o.cells != cells;
}

/// Top bar with a back button and a title.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          children: [
            RoundButton(Icons.arrow_back_rounded, label: 'Back', size: 46, onTap: () => Navigator.pop(context)),
            Expanded(child: Heading(title, size: 26)),
            trailing ?? const SizedBox(width: 52),
          ],
        ),
      );
}
