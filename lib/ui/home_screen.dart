import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../input/tilt_input.dart';
import '../l10n/app_localizations.dart';
import '../net/protocol.dart';
import '../state/game_providers.dart';
import '../state/sound_provider.dart';
import 'game_screen.dart';
import 'language_selector.dart';
import 'sound_switch.dart';
import 'tilt_switch.dart';

/// Écran d'accueil : choix du type de partie.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Dans un navigateur, le serveur est en général sur la machine qui
  // héberge la page.
  final TextEditingController _address = TextEditingController(
    text: kIsWeb ? Uri.base.host : 'localhost',
  );
  bool _isAddressInvalid = false;

  @override
  void initState() {
    super.initState();
    // Précharge les sons avant la première partie.
    ref.read(soundPlayerProvider);
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  void _playSolo() => _open(GameSession(isSolo: true));

  void _playLocal() => _open(GameSession());

  void _playOnline() {
    final host = _address.text.trim();
    final uri = Uri.tryParse('ws://$host:${Protocol.port}');
    final isValid = uri != null && uri.host.isNotEmpty;
    setState(() => _isAddressInvalid = !isValid);
    if (isValid) _open(GameSession(serverUri: uri));
  }

  void _open(GameSession session) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GameScreen(session: session)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Pong Duel',
                    style: Theme.of(context).textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  FilledButton(
                    onPressed: _playSolo,
                    child: Text(texts.playSolo),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _playLocal,
                    child: Text(texts.playLocal),
                  ),
                  const SizedBox(height: 40),
                  TextField(
                    controller: _address,
                    autocorrect: false,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: texts.serverAddress,
                      errorText: _isAddressInvalid
                          ? texts.invalidAddress
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: _playOnline,
                    child: Text(texts.playOnline),
                  ),
                  const SizedBox(height: 40),
                  const LanguageSelector(),
                  const SizedBox(height: 12),
                  const SoundSwitch(),
                  if (TiltInput.isSupported) const TiltSwitch(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
