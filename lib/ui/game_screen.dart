import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../game/game_config.dart';
import '../game/game_controller.dart';
import '../game/game_phase.dart';
import 'game_overlay.dart';
import 'pong_painter.dart';
import 'score_view.dart';

/// Écran de jeu : boucle de jeu, contrôles et affichage.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final GameController _controller = GameController();
  final FocusNode _focusNode = FocusNode();

  /// Associe chaque doigt posé à la raquette qu'il contrôle.
  final Map<int, PlayerSide> _pointers = {};

  late final Ticker _ticker;
  late final AppLifecycleListener _lifecycle;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    // Pause automatique si l'application passe en arrière-plan.
    _lifecycle = AppLifecycleListener(onHide: _controller.pause);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _lifecycle.dispose();
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Appelé par Flutter à chaque image : dt = temps depuis la précédente.
  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000;
    _lastElapsed = elapsed;
    _controller.tick(dt);
  }

  void _start() {
    _controller.start();
    _focusNode.requestFocus();
  }

  void _resume() {
    _controller.resume();
    _focusNode.requestFocus();
  }

  void _onPointerDown(PointerDownEvent event, Size size) {
    _pointers[event.pointer] = event.localPosition.dy < size.height / 2
        ? PlayerSide.top
        : PlayerSide.bottom;
    _movePaddle(event, size);
  }

  void _movePaddle(PointerEvent event, Size size) {
    final side = _pointers[event.pointer];
    if (side == null) return;
    // Conversion écran -> monde.
    final worldX = event.localPosition.dx / size.width * GameConfig.worldWidth;
    _controller.engine.movePaddleTo(side, worldX);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (_controller.phase.value is! Playing) return KeyEventResult.ignored;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _controller.pause();
      return KeyEventResult.handled;
    }

    final engine = _controller.engine;
    final key = event.physicalKey;
    // keyA désigne l'emplacement de la touche : c'est « Q » en AZERTY.
    if (key == PhysicalKeyboardKey.keyA) {
      engine.topDirection = _direction(event, -1, engine.topDirection);
    } else if (key == PhysicalKeyboardKey.keyD) {
      engine.topDirection = _direction(event, 1, engine.topDirection);
    } else if (key == PhysicalKeyboardKey.arrowLeft) {
      engine.bottomDirection = _direction(event, -1, engine.bottomDirection);
    } else if (key == PhysicalKeyboardKey.arrowRight) {
      engine.bottomDirection = _direction(event, 1, engine.bottomDirection);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// Touche enfoncée : on part dans sa direction. Touche relâchée : on
  /// s'arrête, sauf si la touche opposée a pris le relais.
  double _direction(KeyEvent event, double direction, double current) {
    if (event is! KeyUpEvent) return direction;
    return current == direction ? 0 : current;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Focus(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Center(
            child: AspectRatio(
              aspectRatio: GameConfig.worldWidth / GameConfig.worldHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildField(context),
                  ScoreView(score: _controller.score),
                  GameOverlay(
                    phase: _controller.phase,
                    onStart: _start,
                    onPause: _controller.pause,
                    onResume: _resume,
                    onMenu: _controller.backToMenu,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) => _onPointerDown(event, size),
          onPointerMove: (event) => _movePaddle(event, size),
          onPointerUp: (event) => _pointers.remove(event.pointer),
          onPointerCancel: (event) => _pointers.remove(event.pointer),
          child: RepaintBoundary(
            child: CustomPaint(
              painter: PongPainter(
                engine: _controller.engine,
                colors: Theme.of(context).colorScheme,
                repaint: _controller,
              ),
            ),
          ),
        );
      },
    );
  }
}
