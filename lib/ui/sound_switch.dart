import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../state/sound_provider.dart';

/// Active ou coupe les bruitages.
class SoundSwitch extends ConsumerWidget {
  const SoundSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SwitchListTile(
      title: Text(AppLocalizations.of(context).sounds),
      value: ref.watch(soundEnabledProvider),
      onChanged: (_) => ref.read(soundEnabledProvider.notifier).toggle(),
    );
  }
}
