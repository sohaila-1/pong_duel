import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum GameSound { paddle, wall, point, win }

/// Joue les bruitages.
///
/// Chaque son est chargé à l'avance dans un [AudioPool], qui réutilise ses
/// lecteurs : rien n'est lu sur le disque pendant la partie.
class SoundPlayer {
  final Map<GameSound, AudioPool> _pools = {};

  Future<void> preload() async {
    try {
      if (!kIsWeb) {
        // Ne coupe pas la musique que le joueur écoute déjà.
        await AudioPlayer.global.setAudioContext(
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
              .build(),
        );
      }
      for (final sound in GameSound.values) {
        _pools[sound] = await AudioPool.createFromAsset(
          path: 'audio/${sound.name}.wav',
          maxPlayers: 3,
        );
      }
    } catch (error) {
      // Sans son, le jeu reste jouable.
      debugPrint('Sons indisponibles : $error');
    }
  }

  void play(GameSound sound) {
    final pool = _pools[sound];
    if (pool == null) return;
    unawaited(pool.start().then<void>((_) {}, onError: (Object _) {}));
  }

  Future<void> dispose() async {
    for (final pool in _pools.values) {
      await pool.dispose();
    }
    _pools.clear();
  }
}
