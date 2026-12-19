import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../logic/levels.dart';
import '../services/storage.dart';
import '../widgets/ui.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});
  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Storage.instance;
    return Scaffold(
      body: GameBackground(
        child: Column(
          children: [
            ScreenHeader('Levels',
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.star_rounded, color: AppColors.yellow),
                  Text('${s.totalStars}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                ])),
            Expanded(
              child: LayoutBuilder(builder: (context, box) {
                final cols = box.maxWidth > 420 ? 5 : 4;
                final tile = (box.maxWidth - 32 - (cols - 1) * 12) / cols;
                // Open scrolled to the current level.
                _scroll ??= ScrollController(
                  initialScrollOffset: ((s.unlocked - 1) ~/ cols) * (tile + 12) - box.maxHeight / 3,
                );
                return GridView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: levelCount,
                  itemBuilder: (_, i) {
                    final n = i + 1;
                    final open = n <= s.unlocked;
                    final color = AppColors.food[i ~/ 20 % 6];
                    return Pressable(
                      label: open ? 'Level $n, ${s.stars(n)} stars' : 'Level $n locked',
                      onTap: open
                          ? () async {
                              await Navigator.push(context, fadeRoute(GameScreen(levelNumber: n)));
                              if (mounted) setState(() {});
                            }
                          : null,
                      child: Container(
                        decoration: BoxDecoration(
                          color: open ? color : const Color(0xFFE4DDEE),
                          borderRadius: BorderRadius.circular(20),
                          border: n == s.unlocked ? Border.all(color: AppColors.dark, width: 3) : null,
                          boxShadow: [
                            BoxShadow(
                              color: open ? Color.lerp(color, AppColors.dark, 0.35)! : const Color(0xFFCBC2DA),
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (open)
                              Text('$n',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900))
                            else
                              const Icon(Icons.lock_rounded, color: Color(0xFFA79CBB)),
                            if (open) Stars(s.stars(n), size: 14),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
