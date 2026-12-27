/// Les deux joueurs, selon leur position sur l'écran.
enum PlayerSide { top, bottom }

/// État global de la partie (machine à états finis).
///
/// Une classe `sealed` oblige le compilateur à vérifier que chaque `switch`
/// traite tous les cas.
sealed class GamePhase {
  const GamePhase();
}

class Menu extends GamePhase {
  const Menu();
}

class Playing extends GamePhase {
  const Playing();
}

class Paused extends GamePhase {
  const Paused();
}

class GameOver extends GamePhase {
  const GameOver(this.winner);
  final PlayerSide winner;
}
