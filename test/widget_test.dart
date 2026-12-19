import 'package:ant_feast/main.dart';
import 'package:ant_feast/screens/game_screen.dart';
import 'package:ant_feast/screens/settings_screen.dart';
import 'package:ant_feast/services/storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });

  testWidgets('splash leads to home with play button', (t) async {
    await t.pumpWidget(const AntFeastApp());
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 3))
        .catchError((_) => 0); // marching ants loop forever
    expect(find.textContaining('Level 1'), findsOneWidget);
    expect(find.text('Levels'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);
  });

  testWidgets('game screen shows HUD and pauses', (t) async {
    await t.pumpWidget(const MaterialApp(home: GameScreen(levelNumber: 1)));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Level 1'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Pause'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Paused'), findsOneWidget);
  });

  testWidgets('settings toggles persist', (t) async {
    await t.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await t.tap(find.text('Music'));
    await t.pump();
    expect(Storage.instance.music, isFalse);
  });

  test('a win unlocks the next level and keeps best stars', () async {
    final s = Storage.instance;
    await s.recordWin(1, 2, 500, clean: false);
    expect(s.unlocked, 2);
    await s.recordWin(1, 1, 100, clean: false);
    expect(s.stars(1), 2);
    expect(s.totalScore, 500);
  });

  test('daily win gives one hint once', () async {
    final s = Storage.instance;
    final d = DateTime(2027, 3, 4);
    final h = s.hints;
    await s.recordDaily(d, clean: true);
    await s.recordDaily(d, clean: true);
    expect(s.hints, h + 1);
    expect(s.cleanWin, isTrue);
  });
}
