import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../state/tilt_provider.dart';

/// Active ou coupe le contrôle par inclinaison.
class TiltSwitch extends ConsumerWidget {
  const TiltSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SwitchListTile(
      title: Text(AppLocalizations.of(context).tiltControls),
      value: ref.watch(tiltEnabledProvider),
      onChanged: (_) => ref.read(tiltEnabledProvider.notifier).toggle(),
    );
  }
}
