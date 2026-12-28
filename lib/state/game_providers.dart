import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/game_controller.dart';
import '../game/game_phase.dart';
import '../game/solo_controller.dart';
import '../net/online_controller.dart';

/// Une partie : en ligne si [serverUri] est donné, contre l'ordinateur si
/// [isSolo] est vrai, à deux sur le même écran sinon.
///
/// Chaque objet est unique : relancer une partie crée un nouveau contrôleur.
class GameSession {
  GameSession({this.serverUri, this.isSolo = false});

  final Uri? serverUri;
  final bool isSolo;

  bool get isOnline => serverUri != null;
}

/// Crée le contrôleur d'une partie, et le ferme quand on quitte l'écran.
final gameControllerProvider = Provider.autoDispose
    .family<GameController, GameSession>((ref, session) {
      final uri = session.serverUri;
      final controller = uri == null
          ? ((session.isSolo ? SoloController() : GameController())..start())
          : OnlineController(uri);
      ref.onDispose(controller.dispose);
      return controller;
    });

/// Ce que les widgets affichent par-dessus le terrain.
///
/// La balle et les raquettes n'y sont pas : elles changent à chaque image et
/// sont dessinées directement, sans reconstruire de widget.
typedef HudState = ({
  GamePhase phase,
  int topScore,
  int bottomScore,
  PlayerSide? localSide,
});

final hudProvider = NotifierProvider.autoDispose
    .family<HudNotifier, HudState, GameSession>(HudNotifier.new);

/// Pont entre le moteur et l'interface : publie un nouvel état seulement
/// quand la phase ou le score change.
class HudNotifier extends Notifier<HudState> {
  HudNotifier(this.session);

  final GameSession session;

  @override
  HudState build() {
    final controller = ref.watch(gameControllerProvider(session));
    void update() => state = _read(controller);
    controller.phase.addListener(update);
    controller.score.addListener(update);
    ref.onDispose(() {
      controller.phase.removeListener(update);
      controller.score.removeListener(update);
    });
    return _read(controller);
  }

  HudState _read(GameController controller) => (
    phase: controller.phase.value,
    topScore: controller.score.value.top,
    bottomScore: controller.score.value.bottom,
    localSide: controller.localSide,
  );
}
