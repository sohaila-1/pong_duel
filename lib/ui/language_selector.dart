import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../state/locale_provider.dart';

/// Choix de la langue : français ou anglais.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      label: AppLocalizations.of(context).language,
      child: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'fr', label: Text('Français')),
          ButtonSegment(value: 'en', label: Text('English')),
        ],
        selected: {Localizations.localeOf(context).languageCode},
        onSelectionChanged: (selection) =>
            ref.read(localeProvider.notifier).select(selection.first),
      ),
    );
  }
}
