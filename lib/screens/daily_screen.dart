import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../logic/levels.dart';
import '../services/storage.dart';
import '../widgets/ui.dart';
import 'game_screen.dart';

class DailyScreen extends StatefulWidget {
  const DailyScreen({super.key});
  @override
  State<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends State<DailyScreen> {
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final _today = DateUtils.dateOnly(DateTime.now());
  late final _level = buildDaily(_today);

  @override
  Widget build(BuildContext context) {
    final s = Storage.instance;
    final done = s.dailyCompleted(_today);
    final st = _level.state;
    return Scaffold(
      body: GameBackground(
        child: Column(
          children: [
            const ScreenHeader('Daily Challenge'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Panel(
                    child: Column(children: [
                      Text('${_today.day} ${_months[_today.month - 1]} ${_today.year}',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.purple, fontSize: 16)),
                      const SizedBox(height: 4),
                      Heading(_level.name.replaceFirst('Daily ', ''), size: 28),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 180,
                        child: Center(child: FoodPreview(cells: st.cells, width: st.width, height: st.height)),
                      ),
                      const SizedBox(height: 16),
                      Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                        _Tag(Icons.pest_control_rounded, '${_level.colonies} colonies'),
                        _Tag(Icons.home_rounded, '${st.dock.length} nest slots'),
                        _Tag(Icons.local_fire_department_rounded, '${s.dailyDone.length} daily wins'),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  Panel(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Icon(done ? Icons.check_circle_rounded : Icons.card_giftcard_rounded,
                          color: done ? AppColors.green : AppColors.orange, size: 34),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          done
                              ? 'Done for today! Come back tomorrow for a new treat.'
                              : 'Win today\'s challenge to earn +1 free hint.',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  BigButton(
                    done ? 'Play again' : 'Play today\'s challenge',
                    icon: Icons.play_arrow_rounded,
                    color: AppColors.blue,
                    onTap: () async {
                      await Navigator.push(context, fadeRoute(GameScreen(daily: _today)));
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: AppColors.pink),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );
}
