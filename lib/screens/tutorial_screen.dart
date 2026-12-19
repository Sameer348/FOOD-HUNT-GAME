import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../logic/foods.dart';
import '../services/storage.dart';
import '../widgets/ui.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});
  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final _pages = PageController();
  int _page = 0;
  static final _cherry = parseFood(foods.first);

  static final _steps = <(String, String, Widget)>[
    (
      'Feed the colonies',
      'Every level is a pixel-art treat. Clear every last food pixel to win!',
      SizedBox(width: 170, child: FoodPreview(cells: _cherry.cells, width: _cherry.width, height: _cherry.height)),
    ),
    (
      'Tap a colony',
      'Colonies wait in lanes at the bottom. Tap the one at the front of a lane and its ants march once around the board.',
      const Row(mainAxisSize: MainAxisSize.min, children: [
        _Colony(AppColors.red, 6),
        SizedBox(width: 12),
        _Colony(AppColors.green, 3),
        SizedBox(width: 12),
        _Colony(AppColors.brown, 4),
      ]),
    ),
    (
      'Eat matching colours',
      'Walking the trail, each ant eats one pixel of its own colour — the first pixel it can see in that row or column.',
      const Row(mainAxisSize: MainAxisSize.min, children: [
        AntIcon(color: AppColors.red, size: 70),
        Icon(Icons.arrow_forward_rounded, size: 36, color: AppColors.dark),
        _Pixel(AppColors.red),
        _Pixel(AppColors.green),
      ]),
    ),
    (
      'Mind the nest',
      'Ants with nothing left to eat rest in the nest. Tap them later to go again. If the nest is full, the picnic is over — plan ahead!',
      const Row(mainAxisSize: MainAxisSize.min, children: [
        _Colony(AppColors.blue, 2),
        SizedBox(width: 8),
        _Colony(AppColors.pink, 5),
        SizedBox(width: 8),
        _Slot(),
      ]),
    ),
  ];

  void _next() {
    if (_page < _steps.length - 1) {
      _pages.nextPage(duration: const Duration(milliseconds: 300), curve: easeOut);
    } else {
      Storage.instance.tutorialSeen = true;
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GameBackground(
          child: Column(
            children: [
              const ScreenHeader('How to play'),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (p) => setState(() => _page = p),
                  children: [
                    for (final (title, text, art) in _steps)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Panel(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: 180, child: Center(child: art)),
                              const SizedBox(height: 24),
                              Heading(title, size: 26),
                              const SizedBox(height: 12),
                              Text(text,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 17, height: 1.45, color: AppColors.dark)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _steps.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.all(4),
                      width: i == _page ? 24 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: i == _page ? AppColors.purple : const Color(0x3329243A),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: BigButton(_page == _steps.length - 1 ? "Let's eat!" : 'Next',
                    color: AppColors.pink, onTap: _next),
              ),
            ],
          ),
        ),
      );
}

class _Colony extends StatelessWidget {
  const _Colony(this.color, this.count);
  final Color color;
  final int count;
  @override
  Widget build(BuildContext context) => Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Color.lerp(color, AppColors.dark, 0.35)!, offset: const Offset(0, 4))],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AntIcon(color: Color.lerp(color, Colors.white, 0.6)!, size: 42, angle: -1.5708),
          Text('$count', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        ]),
      );
}

class _Pixel extends StatelessWidget {
  const _Pixel(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(9)),
      );
}

class _Slot extends StatelessWidget {
  const _Slot();
  @override
  Widget build(BuildContext context) => Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x4429243A), width: 2),
        ),
        child: const Center(child: Text('empty', style: TextStyle(color: Colors.black38))),
      );
}
