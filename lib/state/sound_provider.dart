import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/sound_player.dart';
import 'locale_provider.dart';

/// Lecteur de bruitages, partagé par toute l'application.
final soundPlayerProvider = Provider<SoundPlayer>((ref) {
  final player = SoundPlayer();
  unawaited(player.preload());
  ref.onDispose(player.dispose);
  return player;
});

/// Son activé ou non. Le choix est enregistré.
final soundEnabledProvider = NotifierProvider<SoundEnabledNotifier, bool>(
  SoundEnabledNotifier.new,
);

class SoundEnabledNotifier extends Notifier<bool> {
  static const String _key = 'sound_enabled';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;

  Future<void> toggle() async {
    state = !state;
    await ref.read(sharedPreferencesProvider).setBool(_key, state);
  }
}
