import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../net/online_controller.dart';
import '../net/protocol.dart';
import 'game_screen.dart';

/// Écran d'accueil : choix entre partie locale et partie en ligne.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Dans un navigateur, le serveur est en général sur la machine qui
  // héberge la page.
  final TextEditingController _address =
      TextEditingController(text: kIsWeb ? Uri.base.host : 'localhost');
  String? _addressError;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  void _playLocal() => _open(GameController()..start());

  void _playOnline() {
    final host = _address.text.trim();
    final uri = Uri.tryParse('ws://$host:${Protocol.port}');
    final isValid = uri != null && uri.host.isNotEmpty;
    setState(() => _addressError = isValid ? null : 'Adresse invalide');
    if (isValid) _open(OnlineController(uri));
  }

  void _open(GameController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    onPressed: _playLocal,
                    child: const Text('Jouer à 2 ici'),
                  ),
                  const SizedBox(height: 40),
                  TextField(
                    controller: _address,
                    autocorrect: false,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: 'Adresse du serveur',
                      errorText: _addressError,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: _playOnline,
                    child: const Text('Jouer en ligne'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
