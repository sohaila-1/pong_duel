import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../game/game_config.dart';
import '../game/game_controller.dart';
import '../game/game_phase.dart';
import 'protocol.dart';

/// Partie en ligne : le serveur calcule le jeu, cet appareil l'affiche.
///
/// Le moteur local ne sert ici qu'à stocker les positions à dessiner.
class OnlineController extends GameController {
  OnlineController(this.serverUri) {
    _setPhase(const Connecting());
    _connect();
  }

  final Uri serverUri;

  static const Duration _connectTimeout = Duration(seconds: 3);
  static const Duration _retryDelay = Duration(seconds: 1);

  /// Sans nouvelles du serveur après ce délai (secondes), on se reconnecte.
  static const double _maxSilence = 3;

  /// Durée maximale pendant laquelle on devine la position de la balle.
  static const double _maxPrediction = 0.1;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _retryTimer;
  PlayerSide _side = PlayerSide.bottom;
  String? _token;
  double _silence = 0;
  double _lastSentX = -1;
  bool _stopped = false;

  @override
  PlayerSide get localSide => _side;

  @override
  bool get canPause => false;

  // --- Connexion ---

  Future<void> _connect() async {
    final channel = WebSocketChannel.connect(serverUri);
    try {
      await channel.ready.timeout(_connectTimeout);
    } catch (_) {
      channel.sink.close().ignore();
      _scheduleRetry();
      return;
    }
    if (_stopped) {
      channel.sink.close().ignore();
      return;
    }
    _channel = channel;
    _silence = 0;
    _subscription = channel.stream.listen(
      _onMessage,
      onDone: _onConnectionLost,
      onError: (Object _) => _onConnectionLost(),
    );
    // Le token permet de retrouver sa place après une coupure.
    _send({'type': Protocol.join, 'token': _token});
  }

  void _onConnectionLost() {
    if (_channel == null) return;
    _closeChannel();
    if (_stopped) return;
    _setPhase(const Connecting());
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (_stopped) return;
    _retryTimer = Timer(_retryDelay, _connect);
  }

  void _closeChannel() {
    _subscription?.cancel();
    _channel?.sink.close().ignore();
    _subscription = null;
    _channel = null;
  }

  void _send(Map<String, dynamic> message) =>
      _channel?.sink.add(jsonEncode(message));

  // --- Messages du serveur ---

  void _onMessage(dynamic data) {
    final message = jsonDecode(data as String) as Map<String, dynamic>;
    _silence = 0;
    switch (message['type']) {
      case Protocol.welcome:
        _side = PlayerSide.values.byName(message['side'] as String);
        _token = message['token'] as String;
      case Protocol.full:
        _stopped = true;
        _closeChannel();
        _setPhase(const ServerFull());
      case Protocol.state:
        _applySnapshot(Snapshot.fromJson(message));
    }
  }

  void _applySnapshot(Snapshot snapshot) {
    final wasPlaying = engine.phase is Playing;
    engine
      ..ballX = snapshot.ballX
      ..ballY = snapshot.ballY
      ..ballVx = snapshot.ballVx
      ..ballVy = snapshot.ballVy
      ..topScore = snapshot.topScore
      ..bottomScore = snapshot.bottomScore;

    // En jeu, notre raquette suit nos commandes sans attendre le serveur.
    if (!wasPlaying || _side != PlayerSide.top) {
      engine.topPaddleX = snapshot.topPaddleX;
    }
    if (!wasPlaying || _side != PlayerSide.bottom) {
      engine.bottomPaddleX = snapshot.bottomPaddleX;
    }

    final winner = snapshot.winner;
    switch (snapshot.status) {
      case MatchStatus.waiting:
        _setPhase(const WaitingOpponent());
      case MatchStatus.playing:
        _setPhase(const Playing());
      case MatchStatus.opponentLost:
        _setPhase(const OpponentLost());
      case MatchStatus.over:
        if (winner != null && engine.phase is! GameOver) {
          _setPhase(GameOver(winner));
        }
    }
  }

  void _setPhase(GamePhase newPhase) {
    if (newPhase is! Playing) {
      engine.topDirection = 0;
      engine.bottomDirection = 0;
    }
    engine.phase = newPhase;
    sync();
  }

  // --- Boucle de jeu et commandes ---

  @override
  void tick(double dt) {
    if (_channel != null) {
      _silence += dt < 0.1 ? dt : 0.1;
      if (_silence > _maxSilence) {
        _onConnectionLost();
        return;
      }
    }
    if (engine.phase is! Playing) return;

    engine.movePaddles(dt);
    // Entre deux messages, la balle continue tout droit pour rester fluide.
    if (_silence < _maxPrediction) {
      engine.ballX = (engine.ballX + engine.ballVx * dt).clamp(
        GameConfig.ballRadius,
        GameConfig.worldWidth - GameConfig.ballRadius,
      );
      engine.ballY += engine.ballVy * dt;
    }
    _sendPaddle();
    notifyListeners();
  }

  void _sendPaddle() {
    final x =
        _side == PlayerSide.top ? engine.topPaddleX : engine.bottomPaddleX;
    if (x == _lastSentX) return;
    _lastSentX = x;
    _send({'type': Protocol.paddle, 'x': x});
  }

  /// En ligne, demande une revanche au serveur.
  @override
  void start() => _send({'type': Protocol.restart});

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  void dispose() {
    _stopped = true;
    _retryTimer?.cancel();
    _send({'type': Protocol.leave});
    _closeChannel();
    super.dispose();
  }
}
