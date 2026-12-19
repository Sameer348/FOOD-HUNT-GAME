import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../logic/levels.dart';
import '../services/achievements.dart';
import '../services/storage.dart';
import '../widgets/ui.dart';
import 'daily_screen.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';
import 'splash_screen.dart';
import 'tutorial_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Storage get s => Storage.instance;

  Future<void> _open(Widget page) async {
    await Navigator.push(context, fadeRoute(page));
    if (mounted) setState(() {}); // progress may have changed
  }

  Future<void> _play() async {
    if (!s.tutorialSeen) {
      await Navigator.push(context, fadeRoute(const TutorialScreen()));
      if (!mounted) return;
    }
    await _open(GameScreen(levelNumber: s.unlocked));
  }

  void _achievements() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.white,
        showDragHandle: true,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        builder: (_) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                const Heading('Achievements', size: 24),
                const SizedBox(height: 12),
                for (final a in achievements)
                  Builder(builder: (_) {
                    final done = a.done(s);
                    return ListTile(
                      leading: Text(a.icon, style: TextStyle(fontSize: 30, color: done ? null : Colors.black26)),
                      title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text(a.detail),
                      trailing: Icon(done ? Icons.check_circle_rounded : Icons.lock_rounded,
                          color: done ? AppColors.green : Colors.black26),
                    );
                  }),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final done = achievements.where((a) => a.done(s)).length;
    return Scaffold(
      body: GameBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  _Chip(Icons.star_rounded, '${s.totalStars}', AppColors.yellow),
                  const SizedBox(width: 8),
                  _Chip(Icons.lightbulb_rounded, '${s.hints}', AppColors.orange),
                  const Spacer(),
                  RoundButton(Icons.settings_rounded,
                      label: 'Settings', size: 46, onTap: () => _open(const SettingsScreen())),
                ],
              ),
              const Spacer(),
              const Logo(),
              const SizedBox(height: 16),
              const MarchingAnts(height: 36),
              const Spacer(),
              BigButton(
                s.completed >= levelCount ? 'Play Again' : 'Play  •  Level ${s.unlocked}',
                icon: Icons.play_arrow_rounded,
                color: AppColors.pink,
                onTap: _play,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: BigButton('Levels',
                        small: true, icon: Icons.grid_view_rounded, onTap: () => _open(const LevelSelectScreen())),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BigButton('Daily',
                        small: true,
                        icon: Icons.calendar_month_rounded,
                        color: AppColors.blue,
                        onTap: () => _open(const DailyScreen())),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: BigButton('Tutorial',
                        small: true,
                        icon: Icons.school_rounded,
                        color: AppColors.green,
                        onTap: () => _open(const TutorialScreen())),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BigButton('$done/${achievements.length}',
                        small: true, icon: Icons.emoji_events_rounded, color: AppColors.orange, onTap: _achievements),
                  ),
                ],
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.text, this.color);
  final IconData icon;
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.dark)),
        ]),
      );
}
