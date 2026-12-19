// ignore_for_file: invalid_use_of_visible_for_testing_member
// Renders store screenshots with real fonts. Run from the project root:
//   flutter test tool/store_shots/shots_test.dart --update-goldens
// then: python3 tool/make_store_art.py
import 'dart:io';

import 'package:ant_feast/game/ant_feast_game.dart';
import 'package:ant_feast/logic/levels.dart';
import 'package:ant_feast/screens/daily_screen.dart';
import 'package:ant_feast/screens/game_screen.dart';
import 'package:ant_feast/screens/home_screen.dart';
import 'package:ant_feast/screens/level_select_screen.dart';
import 'package:ant_feast/screens/tutorial_screen.dart';
import 'package:ant_feast/services/storage.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _fonts() async {
  final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(Future.value(ByteData.sublistView(File('$dir/Roboto-$w.ttf').readAsBytesSync())));
  }
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(File('$dir/MaterialIcons-Regular.otf').readAsBytesSync())));
  await icons.load();
}

const sizes = {'ios': (Size(1320, 2868), 3.0), 'android': (Size(1080, 1920), 2.625), 'ipad': (Size(2064, 2752), 2.0)};

void main() {
  setUpAll(_fonts);
  setUp(() async {
    final prefs = <String, Object>{'tutorialSeen': true, 'unlocked': 18, 'hints': 3, 'cleanWin': true};
    for (var n = 1; n < 18; n++) {
      prefs['stars_$n'] = n % 4 == 0 ? 2 : 3;
    }
    SharedPreferences.setMockInitialValues(prefs);
    await Storage.init();
  });

  for (final MapEntry(key: platform, value: (px, dpr)) in sizes.entries) {
    Future<void> frames(WidgetTester t, int n) async {
      for (var i = 0; i < n; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> shot(WidgetTester t, String name, Widget page, [Future<void> Function()? drive]) async {
      t.view.physicalSize = px;
      t.view.devicePixelRatio = dpr;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
        home: page,
      ));
      await frames(t, 30);
      if (drive != null) await drive();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('raw/${platform}_$name.png'));
    }

    AntFeastGame game(WidgetTester t) =>
        t.widget<GameWidget<AntFeastGame>>(find.byType(GameWidget<AntFeastGame>)).game!;

    Future<void> settle(WidgetTester t, AntFeastGame g) async {
      for (var i = 0; i < 400 && g.busy; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('$platform home', (t) => shot(t, '1_home', const HomeScreen()));
    testWidgets('$platform play', (t) => shot(t, '2_play', const GameScreen(levelNumber: 60), () async {
          final g = game(t);
          final path = solve(g.state)!;
          for (final m in path.take(2)) {
            g.tapMove(m);
            await settle(t, g);
          }
          g.tapMove(path[2]);
          await frames(t, 16);
        }));
    testWidgets('$platform win', (t) => shot(t, '3_win', const GameScreen(levelNumber: 18), () async {
          final g = game(t);
          for (final m in solve(g.state)!) {
            g.tapMove(m);
            await settle(t, g);
          }
          await frames(t, 40);
        }));
    testWidgets('$platform levels', (t) => shot(t, '4_levels', const LevelSelectScreen()));
    testWidgets('$platform daily', (t) => shot(t, '5_daily', const DailyScreen()));
    testWidgets('$platform tutorial', (t) => shot(t, '6_tutorial', const TutorialScreen(), () async {
          await t.tap(find.text('Next'));
          await frames(t, 20);
        }));
  }
}
