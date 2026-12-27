import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../game/game_phase.dart';
import '../game/pong_engine.dart';
import '../net/protocol.dart';

/// Place d'un joueur. Elle survit à une coupure réseau : le joueur la
/// retrouve en présentant son [token].
class _Seat {
  _Seat(this.token, this.socket);

  final String token;
  WebSocket? socket;
  Timer? expiry;
}

/// Serveur de jeu pour une partie à deux.
///
/// Il fait autorité : c'est son moteur qui calcule la balle et le score.
/// Les joueurs n'envoient que la position de leur raquette.
class PongServer {
  PongServer._(this._http, this.reconnectDelay) {
    _http.listen(_onRequest);
    _clock.start();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  static Future<PongServer> bind({
    int port = Protocol.port,
    Duration reconnectDelay = const Duration(seconds: 15),
  }) async {
    final http = await HttpServer.bind(InternetAddress.anyIPv4, port);
    return PongServer._(http, reconnectDelay);
  }

  final HttpServer _http;

  /// Temps pendant lequel la place d'un joueur déconnecté est gardée.
  final Duration reconnectDelay;

  final PongEngine _engine = PongEngine();
  final Map<PlayerSide, _Seat> _seats = {};
  final Stopwatch _clock = Stopwatch();
  final Random _random = Random.secure();
  late final Timer _timer;

  int get port => _http.port;

  Future<void> close() async {
    _timer.cancel();
    for (final seat in _seats.values.toList()) {
      seat.expiry?.cancel();
      await seat.socket?.close();
    }
    await _http.close(force: true);
  }

  Future<void> _onRequest(HttpRequest request) async {
    if (!WebSocketTransformer.isUpgradeRequest(request)) {
      request.response.write('Serveur Pong Duel');
      await request.response.close();
      return;
    }
    final socket = await WebSocketTransformer.upgrade(request);
    // Un joueur qui ne répond plus aux pings est considéré déconnecté.
    socket.pingInterval = const Duration(seconds: 2);
    socket.listen(
      (data) => _onMessage(socket, data),
      onDone: () => _onClosed(socket),
      onError: (Object _) {},
    );
  }

  void _onMessage(WebSocket socket, Object? data) {
    final Object? message;
    try {
      message = jsonDecode(data as String);
    } catch (_) {
      return; // Message illisible : on l'ignore.
    }
    if (message is! Map<String, dynamic>) return;

    final side = _sideOf(socket);
    switch (message['type']) {
      case Protocol.join when side == null:
        _join(socket, message['token']);
      case Protocol.paddle when side != null:
        final x = message['x'];
        if (x is num && x.isFinite) _engine.movePaddleTo(side, x.toDouble());
      case Protocol.restart when _status == MatchStatus.over:
        _engine.start();
      case Protocol.leave when side != null:
        _removeSeat(side);
    }
  }

  void _join(WebSocket socket, Object? token) {
    for (final MapEntry(key: side, value: seat) in _seats.entries) {
      if (seat.token == token) {
        // Le joueur revient après une coupure.
        final oldSocket = seat.socket;
        seat.socket = socket;
        seat.expiry?.cancel();
        oldSocket?.close();
        _welcome(side, seat);
        return;
      }
    }

    for (final side in [PlayerSide.bottom, PlayerSide.top]) {
      if (!_seats.containsKey(side)) {
        final seat = _Seat(_random.nextInt(1 << 32).toRadixString(16), socket);
        _seats[side] = seat;
        _welcome(side, seat);
        return;
      }
    }

    _send(socket, {'type': Protocol.full});
    socket.close();
  }

  void _welcome(PlayerSide side, _Seat seat) {
    _send(seat.socket, {
      'type': Protocol.welcome,
      'side': side.name,
      'token': seat.token,
    });
    final everyoneHere =
        _seats.length == 2 && _seats.values.every((s) => s.socket != null);
    if (!everyoneHere) return;
    if (_engine.phase is Paused) {
      _engine.resume();
    } else if (_engine.phase is Menu) {
      _engine.start();
    }
  }

  void _onClosed(WebSocket socket) {
    final side = _sideOf(socket);
    if (side == null) return;
    final phase = _engine.phase;
    if (phase is Playing || phase is Paused) {
      // Coupure en pleine partie : on gèle le jeu et on garde la place.
      _engine.pause();
      final seat = _seats[side]!;
      seat.socket = null;
      seat.expiry = Timer(reconnectDelay, () => _removeSeat(side));
    } else {
      _removeSeat(side);
    }
  }

  void _removeSeat(PlayerSide side) {
    _seats.remove(side)?.expiry?.cancel();
    _engine.backToMenu();
  }

  PlayerSide? _sideOf(WebSocket socket) {
    for (final MapEntry(key: side, value: seat) in _seats.entries) {
      if (identical(seat.socket, socket)) return side;
    }
    return null;
  }

  MatchStatus get _status {
    if (_seats.length < 2) return MatchStatus.waiting;
    if (_seats.values.any((seat) => seat.socket == null)) {
      return MatchStatus.opponentLost;
    }
    return _engine.phase is GameOver ? MatchStatus.over : MatchStatus.playing;
  }

  /// Boucle de jeu du serveur, environ 60 fois par seconde.
  void _tick() {
    final dt = _clock.elapsedMicroseconds / 1000000;
    _clock.reset();
    _engine.update(dt);
    if (_seats.isEmpty) return;
    final snapshot = Snapshot.fromEngine(_engine, _status).toJson();
    for (final seat in _seats.values) {
      _send(seat.socket, snapshot);
    }
  }

  void _send(WebSocket? socket, Map<String, dynamic> message) {
    if (socket == null || socket.readyState != WebSocket.open) return;
    socket.add(jsonEncode(message));
  }
}
