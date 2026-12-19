import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../game/ant_feast_game.dart';
import '../services/achievements.dart';
import '../services/audio.dart';
import '../widgets/ui.dart';
import 'settings_screen.dart';

class WinSummary {
  WinSummary(this.stars, this.score, this.newAchievements);
  final int stars, score;
  final List<Achievement> newAchievements;
}

/// Dimmed backdrop with a centred card.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0x9929243A),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Panel(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(mainAxisSize: MainAxisSize.min, children: children),
              ),
            ),
          ),
        ),
      );
}

class PauseOverlay extends StatefulWidget {
  const PauseOverlay({super.key, required this.onResume, required this.onRestart, required this.onHome});
  final VoidCallback onResume, onRestart, onHome;
  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay> {
  @override
  Widget build(BuildContext context) => _Sheet(children: [
        const AntIcon(color: AppColors.blue, size: 70, angle: -1.2),
        const Heading('Paused'),
        const SizedBox(height: 8),
        SoundToggles(onChanged: () => setState(() {})),
        const SizedBox(height: 12),
        BigButton('Resume', icon: Icons.play_arrow_rounded, color: AppColors.green, onTap: widget.onResume),
        const SizedBox(height: 12),
        BigButton('Restart', small: true, icon: Icons.refresh_rounded, onTap: widget.onRestart),
        const SizedBox(height: 12),
        BigButton('Home', small: true, icon: Icons.home_rounded, color: AppColors.pink, onTap: widget.onHome),
      ]);
}

class LevelCompleteOverlay extends StatefulWidget {
  const LevelCompleteOverlay({
    super.key,
    required this.summary,
    required this.isDaily,
    required this.isLast,
    required this.onNext,
    required this.onReplay,
    required this.onHome,
  });
  final WinSummary summary;
  final bool isDaily, isLast;
  final VoidCallback onNext, onReplay, onHome;
  @override
  State<LevelCompleteOverlay> createState() => _LevelCompleteOverlayState();
}

class _LevelCompleteOverlayState extends State<LevelCompleteOverlay> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  int _played = 0;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      // A chime as each earned star lands.
      final landed = (_c.value * 3.6).floor().clamp(0, widget.summary.stars);
      if (landed > _played) {
        _played = landed;
        Audio.instance.play(Sfx.star);
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    return _Sheet(children: [
      Heading(widget.isDaily ? 'Daily Feast Done!' : 'Yummy!', size: 34),
      const SizedBox(height: 4),
      Text(widget.isDaily ? '+1 hint earned' : 'Level complete',
          style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black54)),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 3; i++)
            AnimatedBuilder(
              animation: _c,
              builder: (_, _) {
                final t = ((_c.value * 3.6 - i)).clamp(0.0, 1.0);
                final on = i < s.stars;
                return Transform.translate(
                  offset: Offset(0, i == 1 ? -14 : 0),
                  child: Transform.scale(
                    scale: on ? 0.6 + 0.4 * easeOut.transform(t) : 1,
                    child: Icon(Icons.star_rounded,
                        size: 68,
                        color: on && t > 0 ? AppColors.yellow : const Color(0x2229243A),
                        semanticLabel: i == 0 ? '${s.stars} of 3 stars' : null),
                  ),
                );
              },
            ),
        ],
      ),
      const SizedBox(height: 8),
      TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: s.score),
        duration: const Duration(milliseconds: 900),
        curve: easeOut,
        builder: (_, v, _) => Text('Score $v',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.purple)),
      ),
      for (final a in s.newAchievements)
        Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            Text(a.icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Achievement unlocked!',
                    style: TextStyle(fontSize: 12, color: AppColors.pink, fontWeight: FontWeight.w800)),
                Text(a.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ]),
            ),
          ]),
        ),
      const SizedBox(height: 20),
      BigButton(
        widget.isDaily || widget.isLast ? 'Done' : 'Next level',
        icon: Icons.arrow_forward_rounded,
        color: AppColors.green,
        onTap: widget.onNext,
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: BigButton('Replay', small: true, icon: Icons.refresh_rounded, onTap: widget.onReplay)),
        const SizedBox(width: 12),
        Expanded(
          child: BigButton('Home', small: true, icon: Icons.home_rounded, color: AppColors.pink, onTap: widget.onHome),
        ),
      ]),
    ]);
  }
}

class LevelFailedOverlay extends StatelessWidget {
  const LevelFailedOverlay({
    super.key,
    required this.reason,
    required this.onUndo,
    required this.onRetry,
    required this.onHome,
  });
  final EndReason reason;
  final VoidCallback? onUndo;
  final VoidCallback onRetry, onHome;
  @override
  Widget build(BuildContext context) => _Sheet(children: [
        const AntIcon(color: AppColors.orange, size: 80, angle: 1.5708),
        const Heading('Oh crumbs!'),
        const SizedBox(height: 8),
        Text(
          reason == EndReason.nestFull
              ? 'The nest was full, so those hungry ants had nowhere to rest.'
              : 'No colony can reach its food any more.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, height: 1.4),
        ),
        const SizedBox(height: 20),
        if (onUndo != null) ...[
          BigButton('Undo last move', icon: Icons.undo_rounded, color: AppColors.blue, onTap: onUndo),
          const SizedBox(height: 12),
        ],
        BigButton('Try again', small: true, icon: Icons.refresh_rounded, color: AppColors.green, onTap: onRetry),
        const SizedBox(height: 12),
        BigButton('Home', small: true, icon: Icons.home_rounded, color: AppColors.pink, onTap: onHome),
      ]);
}
