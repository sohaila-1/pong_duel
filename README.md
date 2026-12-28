# Pong Duel

Jeu de Pong en temps réel, réalisé avec Flutter et Dart 3. On peut jouer contre
l'ordinateur, à deux sur le même écran, ou à deux en réseau. Le premier à
7 points gagne.

Projet de fin de module Flutter, sujet 2 : jeu graphique multijoueur.

## Sommaire

- [Captures d'écran](#captures-décran)
- [Fonctionnalités](#fonctionnalités)
- [Installation](#installation)
- [Construire l'application](#construire-lapplication)
- [Jouer en réseau](#jouer-en-réseau)
- [Contrôles](#contrôles)
- [Variables d'environnement](#variables-denvironnement)
- [Architecture](#architecture)
- [Modèle de données](#modèle-de-données)
- [Choix techniques](#choix-techniques)
- [Performances](#performances)
- [Tests](#tests)
- [Équipe](#équipe)
- [Usage de l'IA](#usage-de-lia)

## Captures d'écran

| | Mode clair | Mode sombre |
|---|---|---|
| **Accueil** | <img src="docs/images/accueil-clair.png" width="240" alt="Accueil en mode clair"> | <img src="docs/images/accueil-sombre.png" width="240" alt="Accueil en mode sombre"> |
| **Partie** | <img src="docs/images/partie-clair.png" width="240" alt="Partie en mode clair"> | <img src="docs/images/partie-sombre.png" width="240" alt="Partie en mode sombre"> |

L'application suit le mode clair ou sombre de l'appareil.

## Fonctionnalités

- **Trois modes de jeu :** contre l'ordinateur, à deux sur le même écran, en
  réseau.
- **Réseau :** serveur qui fait autorité, et reprise de la partie après une
  coupure.
- **Commandes :** tactile, clavier, manette et inclinaison du téléphone.
- **Rendu :** sprites, étincelles, caméra qui suit la balle et tremble à chaque
  point.
- **Sons et vibrations**, plus ou moins forts selon l'événement.
- **Français et anglais.** La langue, le son et l'inclinaison choisis sont
  gardés d'un lancement à l'autre.

## Installation

Il faut :

- Flutter 3.47.4 (Dart 3.13.3) ou plus récent, sur le canal stable ;
- pour Android : Android Studio et un JDK 17 ;
- pour iPhone : un Mac avec Xcode, et un appareil sous iOS 15 ou plus récent.

`flutter doctor` indique ce qui manque.

```
git clone https://github.com/sohaila-1/pong_duel.git
cd pong_duel
flutter pub get
flutter run
```

`flutter devices` liste les appareils disponibles, et `flutter run -d chrome`
lance le jeu dans le navigateur.

## Construire l'application

### Android

1. Activer les options pour les développeurs et le débogage USB sur le
   téléphone, puis le brancher.
2. Construire et installer l'application :

   ```
   flutter build apk --release
   flutter install --release
   ```

Le fichier obtenu est `build/app/outputs/flutter-apk/app-release.apk`. Il est
signé avec la clé de debug : cela suffit pour l'installer soi-même, mais pas
pour le publier sur le Play Store.

### iPhone

Il faut un compte Apple (gratuit).

1. Brancher l'iPhone et activer le mode développeur : Réglages >
   Confidentialité et sécurité > Mode développeur.
2. Ouvrir `ios/Runner.xcworkspace` dans Xcode, puis choisir son équipe dans
   Runner > Signing & Capabilities.
3. Lancer `flutter run --release` et choisir l'iPhone.

Au premier lancement, accepter l'accès au réseau local : il sert à joindre le
serveur de jeu.

### Web

```
flutter build web
```

## Jouer en réseau

1. Un ordinateur lance le serveur :

   ```
   dart run bin/server.dart
   ```

2. Le serveur affiche son adresse. Chaque joueur la saisit sur l'écran
   d'accueil, puis choisit « Jouer en ligne ».

Les appareils doivent être sur le même Wi-Fi, et le pare-feu de l'ordinateur
doit laisser passer le port 8081.

## Contrôles

| Joueur | Tactile | Clavier (AZERTY) | Manette | Inclinaison |
|---|---|---|---|---|
| Haut | Glisser dans la moitié haute | Q / D | 2e manette | – |
| Bas | Glisser dans la moitié basse | Flèches gauche / droite | 1re manette | Pencher le téléphone |

- Contre l'ordinateur et en ligne, chacun a sa raquette en bas et peut utiliser
  toutes ces commandes.
- À la manette, on joue au stick gauche ou à la croix. Start met en pause.
- L'inclinaison existe sur téléphone et tablette. Elle s'active sur l'écran
  d'accueil. Un doigt posé sur l'écran est prioritaire.
- Échap met en pause, sauf en ligne.

## Variables d'environnement

Aucune : le projet n'utilise ni clé d'API ni service externe. L'adresse du
serveur se saisit dans l'application, et le port est fixé par `Protocol.port`
dans `lib/net/protocol.dart`.

## Architecture

Le moteur ne connaît ni l'affichage ni les commandes. L'interface lit son état
pour le dessiner, et lui transmet les commandes par un contrôleur.

```mermaid
flowchart TB
  subgraph UI["Interface · lib/ui"]
    Screen["GameScreen<br/>boucle de jeu (Ticker)"]
    Hud["ScoreView, GameOverlay<br/>score et menus"]
    Painter["PongPainter<br/>Camera, Sparks, SpriteBatch"]
  end
  subgraph Inputs["Commandes · lib/input"]
    Gamepad["GamepadInput"]
    Tilt["TiltInput"]
  end
  subgraph State["État · lib/state"]
    Providers["Providers Riverpod"]
  end
  subgraph Game["Jeu · lib/game"]
    Controller["GameController<br/>SoloController"]
    Engine["PongEngine"]
    Predictor["predictBallX<br/>dans un Isolate"]
  end
  subgraph Net["Réseau · lib/net"]
    Online["OnlineController"]
  end
  subgraph Server["Serveur · lib/server"]
    PongServer["PongServer<br/>avec son propre PongEngine"]
  end

  Inputs --> Screen
  Screen -->|"tick(dt), commandes"| Controller
  Controller -->|"update(dt)"| Engine
  Controller --> Predictor
  Controller -->|"phase, score"| Providers
  Providers --> Hud
  Controller -->|"à chaque image"| Painter
  Online -.->|"hérite de"| Controller
  Online <-->|"WebSocket, JSON"| PongServer
```

| Dossier | Rôle |
|---|---|
| `lib/game` | Moteur, réglages, états du jeu et ordinateur |
| `lib/input` | Manettes et inclinaison |
| `lib/audio` | Bruitages préchargés |
| `lib/state` | Providers Riverpod : partie, score, langue, son, inclinaison |
| `lib/ui` | Écrans, menus, dessin et caméra |
| `lib/l10n` | Textes en français et en anglais |
| `lib/net` | Messages réseau et partie en ligne |
| `lib/server`, `bin` | Serveur WebSocket |

### Partie en ligne

Le serveur calcule la balle et le score. Les joueurs n'envoient que la position
de leur raquette. Après une coupure, la partie est gelée et le joueur a
15 secondes pour revenir, grâce à un jeton.

```mermaid
sequenceDiagram
  participant A as Joueur A
  participant S as Serveur
  participant B as Joueur B
  A->>S: join
  S->>A: welcome (côté, jeton)
  B->>S: join
  S->>B: welcome (côté, jeton)
  loop environ 60 fois par seconde
    A->>S: paddle (position)
    B->>S: paddle (position)
    S->>A: state (balle, raquettes, score)
    S->>B: state (balle, raquettes, score)
  end
  Note over A,S: A perd la connexion
  S->>B: state (adversaire déconnecté)
  A->>S: join (jeton)
  S->>A: welcome, la partie reprend
```

## Modèle de données

```mermaid
classDiagram
  class PongEngine {
    +GamePhase phase
    +double ballX, ballY
    +double ballVx, ballVy
    +double topPaddleX, bottomPaddleX
    +int topScore, bottomScore
    +start()
    +pause()
    +resume()
    +update(dt)
    +movePaddleTo(side, worldX)
  }
  class GameController {
    +PlayerSide localSide
    +Stream~GameEvent~ events
    +tick(dt)
    +steer(player, direction)
  }
  class SoloController {
    -BallPredictor predictor
  }
  class OnlineController {
    +Uri serverUri
  }
  class PongServer {
    +Duration reconnectDelay
    +bind()
    +close()
  }
  class Snapshot {
    +MatchStatus status
    +PlayerSide winner
    +fromEngine()
    +fromJson()
    +toJson()
  }
  class GameSession {
    +Uri serverUri
    +bool isSolo
  }
  class GamePhase {
    <<sealed>>
    Menu
    Playing
    Paused
    GameOver(winner)
    Connecting
    WaitingOpponent
    OpponentLost
    ServerFull
  }
  class GameEvent {
    <<sealed>>
    WallBounce
    PaddleHit(side)
    PointScored(side)
    GameWon(side)
  }

  GameController <|-- SoloController
  GameController <|-- OnlineController
  GameController *-- PongEngine
  PongServer *-- PongEngine
  PongEngine --> GamePhase
  GameController ..> GameEvent : signale
  GameSession ..> GameController : choisit
  PongServer ..> Snapshot : envoie
  OnlineController ..> Snapshot : reçoit
```

`GamePhase` et `GameEvent` sont des classes `sealed` : les lignes de leur bloc
sont leurs sous-classes.

## Choix techniques

- **Boucle de jeu à pas fixe.** Un `Ticker` donne le temps écoulé entre deux
  images. Le moteur le découpe en pas de 1/120 s : le jeu va à la même vitesse
  à 60 et à 120 FPS.
- **Moteur en Dart pur.** `PongEngine` n'importe rien de Flutter. Il se teste
  seul, et le serveur utilise exactement le même.
- **Unités monde.** Le terrain fait toujours 900 x 1600. La caméra convertit
  ces unités en pixels pour le dessin, et fait l'inverse pour le tactile.
- **Collisions cercle contre rectangle.** On cherche le point de la raquette le
  plus proche de la balle, puis on compare sa distance au rayon. Un moteur
  physique comme Forge2D serait disproportionné pour un Pong.
- **Classes `sealed`** pour les états et les événements : le compilateur
  vérifie que chaque `switch` traite tous les cas.
- **Riverpod** relie le moteur aux menus et au score, qui ne se reconstruisent
  que s'ils changent. La balle et les raquettes sont dessinées directement,
  sans reconstruire de widget.
- **Isolate pour l'ordinateur.** `compute` prévoit la trajectoire hors du fil
  principal, une fois par balle. Le calcul est court : l'intérêt est de garantir
  que l'affichage ne l'attend jamais. Sur le web, il s'exécute normalement.
- **WebSocket** plutôt qu'UDP : il marche partout, web compris, et suffit sur
  un réseau local. Entre deux messages, l'application prolonge la trajectoire
  de la balle pour rester fluide.

### Packages

| Package | Utilisation |
|---|---|
| `flutter_riverpod` | Gestion d'état |
| `web_socket_channel` | Connexion au serveur, sur mobile et sur le web |
| `shared_preferences` | Choix du joueur : langue, son, inclinaison |
| `audioplayers` | Bruitages, avec des lecteurs préchargés et réutilisés |
| `gamepads` | Manettes |
| `sensors_plus` | Accéléromètre, pour l'inclinaison |
| `flutter_localizations`, `intl` | Textes en français et en anglais |

## Performances

- L'image des sprites est chargée avant le premier écran, et les sons dès
  l'accueil.
- Les raquettes, la balle et les étincelles sont dessinées en un seul appel,
  `drawRawAtlas`.
- Les `Paint`, les tableaux de sprites et les étincelles sont créés une fois,
  puis réutilisés.
- Un `RepaintBoundary` isole le terrain du reste de l'interface.

Pour mesurer la fluidité, brancher un téléphone, lancer l'application en mode
profile, puis ouvrir l'onglet Performance de Flutter DevTools :

```
flutter run --profile
```

## Tests

```
flutter analyze
flutter test
```

Les 46 tests couvrent :

| Fichier | Ce qui est testé |
|---|---|
| `pong_engine_test.dart` | Vitesse, rebonds, score, pause |
| `game_event_test.dart` | Détection des rebonds, des points et de la victoire |
| `solo_controller_test.dart` | Prévision, Isolate, parties gagnées et perdues |
| `pong_server_test.dart` | Début de partie, serveur plein, reconnexion |
| `camera_test.dart` | Précision du tactile, terrain toujours visible |
| `sprites_test.dart` | Atlas, placement, étincelles |
| `gamepad_input_test.dart`, `tilt_input_test.dart` | Manette et inclinaison |
| `widget_test.dart` | Menus, langue et réglages |

## Équipe

| Membre | Tâches réalisées |
|---|---|
| [sohaila-1](https://github.com/sohaila-1) | Moteur et jeu local, multijoueur en réseau et reconnexion, Riverpod et traductions, sons, vibrations et manette, configuration iOS |
| [Joiniko](https://github.com/Joiniko) | Inclinaison, mode solo et Isolate, sprites et étincelles, caméra, permission réseau Android, README |

Chaque tâche a sa branche, fusionnée dans `main` par Pull Request. Les messages
de commit suivent la convention [Conventional Commits](https://www.conventionalcommits.org/fr/).

## Usage de l'IA

Le code et cette documentation ont été écrits avec l'aide de Claude
(Anthropic).
