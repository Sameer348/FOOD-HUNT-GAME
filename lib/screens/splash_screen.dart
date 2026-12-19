import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1900), () {
      if (mounted) Navigator.pushReplacement(context, fadeRoute(const HomeScreen()));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: easeOut);
    return Scaffold(
      body: GameBackground(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeTransition(
              opacity: a,
              child: ScaleTransition(
                scale: Tween(begin: 0.9, end: 1.0).animate(a),
                child: const Logo(),
              ),
            ),
            const SizedBox(height: 40),
            const MarchingAnts(),
          ],
        ),
      ),
    );
  }
}

/// Game logo: big ant over the two-colour word mark.
class Logo extends StatelessWidget {
  const Logo({super.key, this.scale = 1});
  final double scale;
  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AntIcon(color: AppColors.purple, size: 110 * scale, angle: -0.3),
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Ant ', style: TextStyle(color: AppColors.purple)),
              const TextSpan(text: 'Feast', style: TextStyle(color: AppColors.pink)),
            ]),
            style: TextStyle(fontSize: 52 * scale, fontWeight: FontWeight.w900, letterSpacing: -1.5, height: 1),
          ),
          const SizedBox(height: 6),
          Text('PIXEL FOOD PUZZLE',
              style: TextStyle(
                  fontSize: 14 * scale, fontWeight: FontWeight.w800, letterSpacing: 4, color: AppColors.dark)),
        ],
      );
}
