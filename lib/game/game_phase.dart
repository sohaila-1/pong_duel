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

// --- États propres au jeu en ligne ---

/// Connexion (ou reconnexion) au serveur en cours.
class Connecting extends GamePhase {
  const Connecting();
}

class WaitingOpponent extends GamePhase {
  const WaitingOpponent();
}

/// L'adversaire a perdu la connexion : la partie est gelée.
class OpponentLost extends GamePhase {
  const OpponentLost();
}

class ServerFull extends GamePhase {
  const ServerFull();
}
