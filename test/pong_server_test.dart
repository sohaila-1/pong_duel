import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/net/protocol.dart';
import 'package:pong_duel/server/pong_server.dart';

/// Faux joueur, connecté au vrai serveur.
class TestPlayer {
  TestPlayer._(this._socket)
      : _messages = _socket
            .map((data) => jsonDecode(data as String) as Map<String, dynamic>)
            .asBroadcastStream();

  final WebSocket _socket;
  final Stream<Map<String, dynamic>> _messages;

  static Future<TestPlayer> connect(int port) async =>
      TestPlayer._(await WebSocket.connect('ws://localhost:$port'));

  Future<Map<String, dynamic>> join([String? token]) {
    final answer = _next((m) => m['type'] != Protocol.state);
    send({'type': Protocol.join, 'token': token});
    return answer;
  }

  void send(Map<String, dynamic> message) => _socket.add(jsonEncode(message));

  Future<Map<String, dynamic>> waitForStatus(MatchStatus status) =>
      _next((m) => m['status'] == status.name);

  Future<Map<String, dynamic>> _next(
    bool Function(Map<String, dynamic>) matches,
  ) =>
      _messages.firstWhere(matches).timeout(const Duration(seconds: 5));

  Future<void> close() => _socket.close();
}

void main() {
  late PongServer server;

  setUp(() async => server = await PongServer.bind(port: 0));
  tearDown(() => server.close());

  test('la partie démarre quand deux joueurs sont là', () async {
    final first = await TestPlayer.connect(server.port);
    expect((await first.join())['side'], 'bottom');
    await first.waitForStatus(MatchStatus.waiting);

    final second = await TestPlayer.connect(server.port);
    expect((await second.join())['side'], 'top');
    await first.waitForStatus(MatchStatus.playing);
    await second.waitForStatus(MatchStatus.playing);
  });

  test('un troisième joueur est refusé', () async {
    for (var i = 0; i < 2; i++) {
      await (await TestPlayer.connect(server.port)).join();
    }
    final third = await TestPlayer.connect(server.port);
    expect((await third.join())['type'], Protocol.full);
  });

  test('un joueur déconnecté retrouve sa place', () async {
    final first = await TestPlayer.connect(server.port);
    await first.join();
    final second = await TestPlayer.connect(server.port);
    final token = (await second.join())['token'] as String;
    await first.waitForStatus(MatchStatus.playing);

    await second.close();
    await first.waitForStatus(MatchStatus.opponentLost);

    final back = await TestPlayer.connect(server.port);
    expect((await back.join(token))['side'], 'top');
    await first.waitForStatus(MatchStatus.playing);
  });
}
