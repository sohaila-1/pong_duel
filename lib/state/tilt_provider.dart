import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'locale_provider.dart';

/// Contrôle par inclinaison activé ou non. Le choix est enregistré.
final tiltEnabledProvider = NotifierProvider<TiltEnabledNotifier, bool>(
  TiltEnabledNotifier.new,
);

class TiltEnabledNotifier extends Notifier<bool> {
  static const String _key = 'tilt_enabled';

  /// Coupé par défaut : la raquette ne doit pas bouger toute seule.
  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> toggle() async {
    state = !state;
    await ref.read(sharedPreferencesProvider).setBool(_key, state);
  }
}
