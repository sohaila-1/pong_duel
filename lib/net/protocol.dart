import '../game/game_phase.dart';
import '../game/pong_engine.dart';

/// Messages échangés entre le serveur et les joueurs, au format JSON.
/// Ce fichier est utilisé des deux côtés.
///
/// Joueur -> serveur : join, paddle, restart, leave.
/// Serveur -> joueur : welcome, full, state.
abstract final class Protocol {
  static const int port = 8081;

  static const String join = 'join';
  static const String paddle = 'paddle';
  static const String restart = 'restart';
  static const String leave = 'leave';

  static const String welcome = 'welcome';
  static const String full = 'full';
  static const String state = 'state';
}

enum MatchStatus { waiting, playing, opponentLost, over }

/// Photo de la partie à un instant donné, envoyée par le serveur.
class Snapshot {
  const Snapshot({
    required this.status,
    required this.winner,
    required this.ballX,
    required this.ballY,
    required this.ballVx,
    required this.ballVy,
    required this.topPaddleX,
    required this.bottomPaddleX,
    required this.topScore,
    required this.bottomScore,
  });

  factory Snapshot.fromEngine(PongEngine engine, MatchStatus status) {
    final phase = engine.phase;
    return Snapshot(
      status: status,
      winner: phase is GameOver ? phase.winner : null,
      ballX: engine.ballX,
      ballY: engine.ballY,
      ballVx: engine.isServing ? 0 : engine.ballVx,
      ballVy: engine.isServing ? 0 : engine.ballVy,
      topPaddleX: engine.topPaddleX,
      bottomPaddleX: engine.bottomPaddleX,
      topScore: engine.topScore,
      bottomScore: engine.bottomScore,
    );
  }

  factory Snapshot.fromJson(Map<String, dynamic> json) {
    double number(String key) => (json[key] as num).toDouble();
    final winner = json['winner'] as String?;
    return Snapshot(
      status: MatchStatus.values.byName(json['status'] as String),
      winner: winner == null ? null : PlayerSide.values.byName(winner),
      ballX: number('ballX'),
      ballY: number('ballY'),
      ballVx: number('ballVx'),
      ballVy: number('ballVy'),
      topPaddleX: number('topPaddleX'),
      bottomPaddleX: number('bottomPaddleX'),
      topScore: (json['topScore'] as num).toInt(),
      bottomScore: (json['bottomScore'] as num).toInt(),
    );
  }

  final MatchStatus status;
  final PlayerSide? winner;
  final double ballX;
  final double ballY;
  final double ballVx;
  final double ballVy;
  final double topPaddleX;
  final double bottomPaddleX;
  final int topScore;
  final int bottomScore;

  Map<String, dynamic> toJson() => {
        'type': Protocol.state,
        'status': status.name,
        'winner': winner?.name,
        'ballX': ballX,
        'ballY': ballY,
        'ballVx': ballVx,
        'ballVy': ballVy,
        'topPaddleX': topPaddleX,
        'bottomPaddleX': bottomPaddleX,
        'topScore': topScore,
        'bottomScore': bottomScore,
      };
}
