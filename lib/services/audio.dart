import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'storage.dart';

enum Sfx { tap, eat, march, win, fail, star, hint, undo }

/// Sound effects, music and haptics. Silent until [init] runs so widget tests
/// never touch the audio plugin.
class Audio {
  Audio._();
  static final instance = Audio._();
  bool _ready = false;
  AudioPool? _eat;

  Future<void> init() async {
    try {
      // Mixes with the player's own music and respects the iOS silent switch.
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
      await FlameAudio.audioCache.loadAll([for (final s in Sfx.values) '${s.name}.wav']);
      _eat = await FlameAudio.createPool('eat.wav', maxPlayers: 4);
      FlameAudio.bgm.initialize(); // pauses music while the app is in background
      _ready = true;
      refreshMusic();
    } catch (e) {
      debugPrint('Audio unavailable: $e'); // the game still works silently
    }
  }

  void play(Sfx s) {
    if (!_ready || !Storage.instance.sfx) return;
    if (s == Sfx.eat) {
      unawaited(_eat?.start(volume: 0.5).catchError((_) => () async {}));
    } else {
      unawaited(FlameAudio.play('${s.name}.wav', volume: 0.7).then((_) {}, onError: (_) {}));
    }
  }

  void refreshMusic() {
    if (!_ready) return;
    if (Storage.instance.music) {
      if (!FlameAudio.bgm.isPlaying) unawaited(FlameAudio.bgm.play('music.m4a', volume: 0.35));
    } else {
      unawaited(FlameAudio.bgm.stop());
    }
  }

  void buzz() {
    if (Storage.instance.haptics) HapticFeedback.lightImpact();
  }
}
