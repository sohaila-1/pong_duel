import 'game_config.dart';

/// Position et vitesse de la balle à un instant donné.
///
/// Un record ne contient que des nombres : il se copie sans problème d'un
/// Isolate à l'autre, qui ne partagent pas leur mémoire.
typedef BallShot = ({double x, double y, double vx, double vy});

/// Prévoit où la balle, en montant, arrivera à la hauteur [targetY].
///
/// On rejoue la trajectoire avec les mêmes pas et les mêmes rebonds que le
/// moteur. La fonction ne dépend de rien d'autre que ses paramètres : c'est
/// ce qui permet de l'exécuter dans un Isolate.
double predictBallX(({BallShot shot, double targetY}) request) {
  final (:shot, :targetY) = request;
  // La balle ne monte pas : elle n'arrivera jamais.
  if (shot.vy >= 0) return shot.x;

  const minX = GameConfig.ballRadius;
  const maxX = GameConfig.worldWidth - GameConfig.ballRadius;
  var x = shot.x;
  var y = shot.y;
  var vx = shot.vx;
  while (y > targetY) {
    x += vx * GameConfig.fixedStep;
    y += shot.vy * GameConfig.fixedStep;
    if (x < minX) {
      x = minX;
      vx = vx.abs();
    } else if (x > maxX) {
      x = maxX;
      vx = -vx.abs();
    }
  }
  return x;
}
