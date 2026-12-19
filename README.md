<p align="center"><img src="store/android/icon_512.png" width="140" alt="Ant Feast icon"></p>
<h1 align="center">Ant Feast: Pixel Food Puzzle</h1>
<p align="center">Send colourful ant colonies to munch pixel-art food.<br><b>Free · Offline · No ads · No tracking</b></p>

<p align="center"><img src="store/android/feature_graphic_1024x500.png" width="640" alt="Feature graphic"></p>

## Screenshots

| | | |
|---|---|---|
| <img src="store/ios/screenshots_6.9/01_home.png" width="240"> | <img src="store/ios/screenshots_6.9/02_play.png" width="240"> | <img src="store/ios/screenshots_6.9/03_win.png" width="240"> |
| <img src="store/ios/screenshots_6.9/04_levels.png" width="240"> | <img src="store/ios/screenshots_6.9/05_daily.png" width="240"> | <img src="store/ios/screenshots_6.9/06_tutorial.png" width="240"> |

Android (1080×1920) screenshots: [`store/android/screenshots`](store/android/screenshots) ·
iPad 13" screenshots: [`store/ios/screenshots_ipad_13`](store/ios/screenshots_ipad_13)

## About

Ant colonies wait in lanes below a pixel-art treat. Tap the colony at the front of a lane and its ants march once
around the board; each ant eats one pixel of its own colour — the first one it can see in that row or column.
Leftover ants rest in the nest; if the nest overflows, the level is lost. Clear every pixel to win.

- 120 levels (18 original pixel foods), generated deterministically and **all verified solvable by tests**
- Daily challenge (new each day, +1 hint reward)
- Stars, score, 9 achievements, undo, restart, hints
- 10 screens: Splash, Home, Level Select, Gameplay, Pause, Level Complete, Level Failed, Settings, Tutorial, Daily
- Original graphics (drawn in code) and original music/sound effects (synthesised in code)
- Phones and tablets, portrait

Store listing text, categories and ratings: [`store/listing.md`](store/listing.md)

## Privacy

No ads, no analytics, no accounts, no network, no permissions. Progress is stored only on the device
(SharedPreferences). Privacy policy: https://sameer348.github.io/FOOD-HUNT-GAME/privacy-policy.html ([PDF](docs/privacy-policy.pdf))
Contact: jaanzunair18@gmail.com

## Tech

Flutter + Dart, [Flame](https://flame-engine.org) for gameplay, `flame_audio`, `shared_preferences`.

```
lib/
  core/       colours
  logic/      rules (game_state), food art, level generator + solver   ← no Flutter
  game/       Flame game: board, marching ants, particles; ant painter
  screens/    all screens and overlays
  widgets/    shared UI
  services/   storage, audio, achievements
tool/         audio synth, icon + store art generators, screenshot renderer
docs/         GitHub Pages site and privacy policy
```

## Run and test

```bash
flutter pub get
flutter test
flutter run
```

## Build

**Android APK**

```bash
flutter build apk --release
```

**Android App Bundle (Play Store)**

Create `android/key.properties` (never commit it):

```
storeFile=/absolute/path/to/upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

```bash
flutter build appbundle --release
```

Without `key.properties` the release build falls back to the debug key (fine for local testing only).

**iOS**

```bash
flutter build ipa --release
```

Open `ios/Runner.xcworkspace` in Xcode, pick your team under Signing & Capabilities, then upload the IPA
with Xcode Organizer or Transporter.

## Regenerating assets

```bash
dart run tool/generate_audio.dart          # then convert music.wav to music.m4a (see file header)
python3 tool/make_icons.py
flutter test tool/store_shots/shots_test.dart --update-goldens
python3 tool/make_store_art.py
```
