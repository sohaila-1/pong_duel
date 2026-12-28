import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/game_config.dart';
import '../audio/sound_player.dart';
import '../game/game_controller.dart';
import '../game/game_event.dart';
import '../game/game_phase.dart';
import '../input/gamepad_input.dart';
import '../input/tilt_input.dart';
import '../state/game_providers.dart';
import '../state/sound_provider.dart';
import '../state/tilt_provider.dart';
import 'camera.dart';
import 'game_overlay.dart';
import 'pong_painter.dart';
import 'score_view.dart';
import 'sparks.dart';
import 'sprite_atlas.dart';

/// Écran de jeu : boucle de jeu, contrôles et affichage.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, required this.session});

  /// Partie locale ou en ligne à afficher.
  final GameSession session;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin {
  late final GameController _controller = ref.read(
    gameControllerProvider(widget.session),
  );
  final FocusNode _focusNode = FocusNode();
  final Sparks _sparks = Sparks();
  final Camera _camera = Camera();

  /// Raquette contrôlée par chaque doigt posé, et position du doigt : de 0
  /// (bord gauche de l'écran) à 1 (bord droit).
  final Map<int, ({PlayerSide side, double screenX})> _pointers = {};

  late final Ticker _ticker;
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<GameEvent> _events;
  late final GamepadInput _gamepads;
  TiltInput? _tilt;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    // Pause automatique si l'application passe en arrière-plan.
    _lifecycle = AppLifecycleListener(onHide: _controller.pause);
    _events = _controller.events.listen(_onGameEvent);
    _gamepads = GamepadInput(
      onMove: _controller.steer,
      onStart: _onGamepadStart,
    );
    if (TiltInput.isSupported && ref.read(tiltEnabledProvider)) {
      _tilt = TiltInput(onMove: _onTilt);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _lifecycle.dispose();
    _events.cancel();
    _gamepads.dispose();
    _tilt?.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Appelé par Flutter à chaque image : dt = temps depuis la précédente.
  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000;
    _lastElapsed = elapsed;
    if (_controller.phase.value is Playing) {
      final engine = _controller.engine;
      _sparks.update(dt);
      _camera.update(dt, engine.ballX, engine.ballY);
      _followFingers();
    }
    _controller.tick(dt);
  }

  /// Accompagne chaque événement d'un son, d'une vibration plus ou moins
  /// forte selon son importance, et d'étincelles pour les raquettes.
  void _onGameEvent(GameEvent event) {
    switch (event) {
      case WallBounce():
        _playSound(GameSound.wall);
      case PaddleHit(:final side):
        _playSound(GameSound.paddle);
        _sparks.burst(
          _controller.engine.ballX,
          _controller.engine.ballY,
          side == PlayerSide.top ? 1 : -1,
        );
        // En ligne, on ne vibre que pour sa propre raquette.
        if ((_controller.localSide ?? side) == side) {
          HapticFeedback.lightImpact();
        }
      case PointScored():
        _camera.shake();
        _playSound(GameSound.point);
        HapticFeedback.mediumImpact();
      case GameWon():
        _playSound(GameSound.win);
        HapticFeedback.heavyImpact();
    }
  }

  void _playSound(GameSound sound) {
    if (ref.read(soundEnabledProvider)) {
      ref.read(soundPlayerProvider).play(sound);
    }
  }

  /// L'inclinaison dirige le joueur du bas, ou sa propre raquette en ligne.
  /// Un doigt posé sur cette raquette est prioritaire.
  void _onTilt(double direction) {
    final side = _controller.localSide ?? PlayerSide.bottom;
    final isTouched = _pointers.values.any((finger) => finger.side == side);
    _controller.steer(side, isTouched ? 0 : direction);
  }

  /// Bouton Start : pause, reprise ou nouvelle partie.
  void _onGamepadStart() {
    switch (_controller.phase.value) {
      case Playing():
        _controller.pause();
      case Paused():
        _resume();
      case GameOver():
        _start();
      default:
        break;
    }
  }

  void _start() {
    _sparks.clear();
    _camera.reset();
    _controller.start();
    _focusNode.requestFocus();
  }

  void _resume() {
    _controller.resume();
    _focusNode.requestFocus();
  }

  void _quit() => Navigator.of(context).pop();

  void _onPointerDown(PointerDownEvent event, Size size) {
    final touchedSide = event.localPosition.dy < size.height / 2
        ? PlayerSide.top
        : PlayerSide.bottom;
    // En ligne, on contrôle sa raquette où que l'on touche.
    _setFinger(event, size, _controller.localSide ?? touchedSide);
  }

  void _onPointerMove(PointerMoveEvent event, Size size) {
    final finger = _pointers[event.pointer];
    if (finger != null) _setFinger(event, size, finger.side);
  }

  void _setFinger(PointerEvent event, Size size, PlayerSide side) {
    _pointers[event.pointer] = (
      side: side,
      screenX: event.localPosition.dx / size.width,
    );
    _followFingers();
  }

  /// Place les raquettes sous les doigts. Appelé aussi à chaque image : si la
  /// caméra bouge, la raquette reste sous un doigt immobile.
  void _followFingers() {
    if (_pointers.isEmpty) return;
    for (final (:side, :screenX) in _pointers.values) {
      _controller.engine.movePaddleTo(
        side,
        _camera.screenToWorldX(screenX, isFlipped: _controller.isFlipped),
      );
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (_controller.phase.value is! Playing) return KeyEventResult.ignored;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _controller.pause();
      return KeyEventResult.handled;
    }

    // keyA désigne l'emplacement de la touche : c'est « Q » en AZERTY.
    final (PlayerSide, double)? command = switch (event.physicalKey) {
      PhysicalKeyboardKey.keyA => (PlayerSide.top, -1.0),
      PhysicalKeyboardKey.keyD => (PlayerSide.top, 1.0),
      PhysicalKeyboardKey.arrowLeft => (PlayerSide.bottom, -1.0),
      PhysicalKeyboardKey.arrowRight => (PlayerSide.bottom, 1.0),
      _ => null,
    };
    if (command == null) return KeyEventResult.ignored;

    final (keySide, keyDirection) = command;
    final direction = _controller.isFlipped ? -keyDirection : keyDirection;
    final engine = _controller.engine;
    if ((_controller.localSide ?? keySide) == PlayerSide.top) {
      engine.topDirection = _direction(event, direction, engine.topDirection);
    } else {
      engine.bottomDirection = _direction(
        event,
        direction,
        engine.bottomDirection,
      );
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
                  ScoreView(session: widget.session),
                  GameOverlay(
                    session: widget.session,
                    onStart: _start,
                    onPause: _controller.pause,
                    onResume: _resume,
                    onQuit: _quit,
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
          onPointerMove: (event) => _onPointerMove(event, size),
          onPointerUp: (event) => _pointers.remove(event.pointer),
          onPointerCancel: (event) => _pointers.remove(event.pointer),
          child: RepaintBoundary(
            child: ClipRect(
              child: CustomPaint(
                painter: PongPainter(
                  controller: _controller,
                  camera: _camera,
                  sparks: _sparks,
                  atlas: ref.watch(spriteAtlasProvider),
                  colors: Theme.of(context).colorScheme,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
