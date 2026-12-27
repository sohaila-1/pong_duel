import 'game_phase.dart';
import 'pong_engine.dart';

/// Moment marquant d'une partie, à accompagner d'un son ou d'une vibration.
sealed class GameEvent {
  const GameEvent();
}

class WallBounce extends GameEvent {
  const WallBounce();
}

class PaddleHit extends GameEvent {
  const PaddleHit(this.side);
  final PlayerSide side;
}

class PointScored extends GameEvent {
  const PointScored(this.side);
  final PlayerSide side;
}

class GameWon extends GameEvent {
  const GameWon(this.side);
  final PlayerSide side;
}

/// Déduit les événements en comparant l'état du moteur à l'état précédent.
///
/// Cela marche de la même façon en local et en ligne, sans ajouter de message
/// réseau : un rebond se voit au changement de sens de la balle.
class GameEventDetector {
  GamePhase _phase = const Menu();
  double _ballVx = 0;
  double _ballVy = 0;
  int _topScore = 0;
  int _bottomScore = 0;

  GameEvent? detect(PongEngine engine) {
    final wasPlaying = _phase is Playing;
    final bouncedOnWall = _ballVx * engine.ballVx < 0;
    final bouncedOnPaddle = _ballVy * engine.ballVy < 0;
    final topScored = engine.topScore > _topScore;
    final bottomScored = engine.bottomScore > _bottomScore;

    final phase = engine.phase;
    _phase = phase;
    _ballVx = engine.ballVx;
    _ballVy = engine.ballVy;
    _topScore = engine.topScore;
    _bottomScore = engine.bottomScore;

    if (!wasPlaying) return null;
    if (phase is GameOver) return GameWon(phase.winner);
    if (phase is! Playing) return null;
    if (topScored) return const PointScored(PlayerSide.top);
    if (bottomScored) return const PointScored(PlayerSide.bottom);
    if (bouncedOnPaddle) {
      return engine.ballVy > 0
          ? const PaddleHit(PlayerSide.top)
          : const PaddleHit(PlayerSide.bottom);
    }
    return bouncedOnWall ? const WallBounce() : null;
  }
}
