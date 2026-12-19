import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../game/ant_feast_game.dart';
import '../logic/levels.dart';
import '../services/achievements.dart';
import '../services/storage.dart';
import '../widgets/ui.dart';
import 'overlays.dart';

/// Plays one numbered level, or the daily challenge when [daily] is set.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, this.levelNumber = 1, this.daily});
  final int levelNumber;
  final DateTime? daily;
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final Level level = widget.daily != null ? buildDaily(widget.daily!) : buildLevel(widget.levelNumber);
  late final game = AntFeastGame(level, onEnd: _onEnd);
  EndReason? _end;
  bool _paused = false;
  WinSummary? _win;

  Storage get s => Storage.instance;

  void _onEnd(EndReason r) {
    if (r == EndReason.won) {
      final before = {for (final a in achievements) if (a.done(s)) a.id};
      final stars = level.starsFor(game.state.moves);
      final clean = !game.usedHelp;
      final score = game.totalFood * 10 + stars * 100 + (clean ? 50 : 0);
      final save = widget.daily != null
          ? s.recordDaily(widget.daily!, clean: clean)
          : s.recordWin(level.number, stars, score, clean: clean);
      save.then((_) {
        if (!mounted) return;
        setState(() {
          _win = WinSummary(stars, score, [for (final a in achievements) if (a.done(s) && !before.contains(a.id)) a]);
          _end = r;
        });
      });
    } else {
      // Let the last nibble land before the card shows.
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _end = r);
      });
    }
  }

  void _setPaused(bool p) {
    setState(() => _paused = p);
    p ? game.pauseEngine() : game.resumeEngine();
  }

  void _restart() {
    game.restart();
    game.resumeEngine();
    setState(() {
      _end = null;
      _win = null;
      _paused = false;
    });
  }

  void _hint() {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (s.hints <= 0) {
      messenger.showSnackBar(const SnackBar(content: Text('No hints left. Win a daily challenge to earn one!')));
      return;
    }
    if (game.showHint()) s.hints = s.hints - 1;
    setState(() {});
  }

  void _next() {
    final n = level.number + 1;
    if (widget.daily != null || n > levelCount) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(context, fadeRoute(GameScreen(levelNumber: n)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.daily != null ? 'Daily Challenge' : 'Level ${level.number}';
    Widget? overlay;
    if (_end == EndReason.won && _win != null) {
      overlay = LevelCompleteOverlay(
        key: const ValueKey('win'),
        summary: _win!,
        isDaily: widget.daily != null,
        isLast: level.number >= levelCount,
        onNext: _next,
        onReplay: _restart,
        onHome: () => Navigator.pop(context),
      );
    } else if (_end != null && _end != EndReason.won) {
      overlay = LevelFailedOverlay(
        key: const ValueKey('fail'),
        reason: _end!,
        onUndo: game.canUndo
            ? () {
                game.undo();
                setState(() => _end = null);
              }
            : null,
        onRetry: _restart,
        onHome: () => Navigator.pop(context),
      );
    } else if (_paused) {
      overlay = PauseOverlay(
        key: const ValueKey('pause'),
        onResume: () => _setPaused(false),
        onRestart: _restart,
        onHome: () => Navigator.pop(context),
      );
    }

    return PopScope(
      canPop: _paused || _end != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setPaused(true); // system back pauses first
      },
      child: Scaffold(
        body: GameBackground(
          maxWidth: 820, // bigger board on tablets
          child: Stack(
            children: [
              Column(
                children: [
                  _TopBar(game: game, title: title, subtitle: level.name, onPause: () => _setPaused(true)),
                  if (level.number == 1 && widget.daily == null)
                    ValueListenableBuilder(
                      valueListenable: game.changed,
                      builder: (_, _, _) => AnimatedOpacity(
                        opacity: game.state.moves == 0 ? 1 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text('Tap a colony at the bottom to send it marching!',
                              style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.purple)),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Semantics(
                      label: 'Game board. Tap a colony to send its ants around the food.',
                      child: GameWidget(game: game),
                    ),
                  ),
                  _BottomBar(game: game, hints: s.hints, onHint: _hint, onRestart: _restart),
                ],
              ),
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  reverseDuration: const Duration(milliseconds: 180),
                  switchInCurve: easeOut,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(scale: Tween(begin: 0.95, end: 1.0).animate(a), child: child),
                  ),
                  child: overlay ?? const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.game, required this.title, required this.subtitle, required this.onPause});
  final AntFeastGame game;
  final String title, subtitle;
  final VoidCallback onPause;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Row(
          children: [
            RoundButton(Icons.pause_rounded, label: 'Pause', size: 46, onTap: onPause),
            const SizedBox(width: 10),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: game.changed,
                builder: (_, _, _) {
                  final p = game.totalFood == 0 ? 1.0 : game.eatenShown / game.totalFood;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(subtitle,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black45)),
                        ),
                      ]),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: p),
                          duration: const Duration(milliseconds: 200),
                          builder: (_, v, _) => LinearProgressIndicator(
                            value: v,
                            minHeight: 12,
                            backgroundColor: Colors.white,
                            valueColor: const AlwaysStoppedAnimation(AppColors.green),
                            semanticsLabel: 'Food eaten',
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            ValueListenableBuilder(
              valueListenable: game.changed,
              builder: (_, _, _) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  Text('${game.state.moves}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                  const Text('moves', style: TextStyle(fontSize: 11, color: Colors.black45)),
                ]),
              ),
            ),
          ],
        ),
      );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.game, required this.hints, required this.onHint, required this.onRestart});
  final AntFeastGame game;
  final int hints;
  final VoidCallback onHint, onRestart;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
        child: ValueListenableBuilder(
          valueListenable: game.changed,
          builder: (_, _, _) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              RoundButton(Icons.undo_rounded,
                  label: 'Undo', color: AppColors.blue, onTap: game.canUndo ? game.undo : null),
              RoundButton(Icons.lightbulb_rounded,
                  label: 'Hint, $hints left',
                  color: AppColors.orange,
                  badge: '$hints',
                  onTap: game.busy || game.ended ? null : onHint),
              RoundButton(Icons.refresh_rounded, label: 'Restart', color: AppColors.purple, onTap: onRestart),
            ],
          ),
        ),
      );
}
