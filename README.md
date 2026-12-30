# Pong Duel

Jeu de Pong en temps réel, réalisé avec Flutter et Dart. On peut jouer contre
l'ordinateur, à deux sur le même écran ou à deux en réseau. Le premier à
7 points gagne.

Projet de fin de module Flutter, sujet 2 : jeu graphique multijoueur.

## Captures d'écran

| | Mode clair | Mode sombre |
|---|---|---|
| **Accueil** | <img src="docs/images/accueil-clair.png" width="220" alt="Accueil en mode clair"> | <img src="docs/images/accueil-sombre.png" width="220" alt="Accueil en mode sombre"> |
| **Partie** | <img src="docs/images/partie-clair.png" width="220" alt="Partie en mode clair"> | <img src="docs/images/partie-sombre.png" width="220" alt="Partie en mode sombre"> |

## Fonctionnalités

- Trois modes : contre l'ordinateur, à deux sur le même écran, en réseau
- Reprise de la partie après une coupure du réseau
- Quatre commandes : tactile, clavier, manette et inclinaison du téléphone
- Sons, vibrations, étincelles et caméra qui suit la balle
- Français et anglais, modes clair et sombre

## Installation

Il faut Flutter 3.47.3 ou plus récent.

```
git clone https://github.com/sohaila-1/pong_duel.git
cd pong_duel
flutter pub get
flutter run
```

### Sur Android

1. Activer le débogage USB sur le téléphone, puis le brancher.
2. Construire et installer l'application :

```
flutter build apk --release
flutter install --release
```

### Sur iPhone

Il faut un Mac avec Xcode et un compte Apple gratuit.

1. Activer le mode développeur : Réglages > Confidentialité et sécurité.
2. Ouvrir `ios/Runner.xcworkspace` dans Xcode, puis choisir son compte dans
   Runner > Signing & Capabilities > Team.
3. Brancher l'iPhone et lancer `flutter run --release`.

### Variables d'environnement

Aucune : le projet n'utilise ni clé d'API ni service externe.

## Jouer en réseau

1. Lancer le serveur sur un ordinateur :

```
dart run bin/server.dart
```

2. Sur chaque appareil, saisir l'adresse affichée par le serveur, puis choisir
   « Jouer en ligne ».

Les appareils doivent être sur le même Wi-Fi.

## Commandes

| Joueur | Tactile | Clavier | Manette | Inclinaison |
|---|---|---|---|---|
| Haut | Moitié haute de l'écran | Q / D | 2e manette | – |
| Bas | Moitié basse de l'écran | Flèches | 1re manette | Pencher le téléphone |

Contre l'ordinateur et en réseau, toutes les commandes dirigent sa propre
raquette. L'inclinaison s'active sur l'écran d'accueil. Échap ou Start met en
pause, sauf en réseau.

## Architecture

Chaque partie a un seul rôle. Le moteur calcule le jeu sans connaître
l'écran : on peut donc le tester seul, et le serveur utilise le même.

```mermaid
flowchart TD
  Input["Commandes<br/>lib/input"] --> Screen["GameScreen<br/>boucle de jeu"]
  Screen --> Controller["GameController"]
  Controller --> Engine["PongEngine<br/>balle, collisions, score"]
  Controller --> Painter["PongPainter<br/>dessin du terrain"]
  Controller --> Riverpod["Riverpod<br/>lib/state"]
  Riverpod --> Menus["Score et menus"]
  Controller <-->|"WebSocket, en réseau"| Server["PongServer<br/>lib/server"]
```

| Dossier | Rôle |
|---|---|
| `lib/game` | Moteur, règles et ordinateur |
| `lib/input` | Clavier, manette et inclinaison |
| `lib/ui` | Écrans, menus, dessin et caméra |
| `lib/audio` | Sons |
| `lib/state` | Providers Riverpod |
| `lib/net` | Partie en réseau, côté joueur |
| `lib/server`, `bin` | Serveur de jeu |
| `lib/l10n` | Textes en français et en anglais |

## Modèle de données

```mermaid
classDiagram
  class PongEngine {
    +GamePhase phase
    +double ballX, ballY
    +double topPaddleX, bottomPaddleX
    +int topScore, bottomScore
    +update(dt)
  }
  class GameController {
    +tick(dt)
    +steer(player, direction)
  }
  class SoloController
  class OnlineController {
    +Uri serverUri
  }
  class PongServer
  class Snapshot {
    +MatchStatus status
    +toJson()
    +fromJson()
  }
  class GamePhase {
    <<sealed>>
    Menu
    Playing
    Paused
    GameOver
  }

  GameController <|-- SoloController
  GameController <|-- OnlineController
  GameController *-- PongEngine
  PongServer *-- PongEngine
  PongEngine --> GamePhase
  PongServer ..> Snapshot : envoie
  OnlineController ..> Snapshot : reçoit
```

`GamePhase` a aussi quatre états pour le réseau : `Connecting`,
`WaitingOpponent`, `OpponentLost` et `ServerFull`.

## Choix techniques

- **Boucle de jeu avec `Ticker`.** Le jeu avance par petits pas de 1/120 s : il
  va à la même vitesse à 60 et à 120 FPS.
- **Dessin avec `CustomPainter`.** Pong est un jeu simple, un moteur comme Flame
  n'était pas nécessaire.
- **Un seul fichier d'images.** Balle, raquettes et étincelles sont dessinées en
  un seul appel, sans créer d'objets à chaque image.
- **Collisions cercle contre rectangle.** On compare la distance entre la balle
  et le point le plus proche de la raquette.
- **Riverpod** met à jour le score et les menus. La balle est dessinée
  directement, sans reconstruire de widget.
- **Isolate pour l'ordinateur.** Il prévoit la trajectoire de la balle sans
  ralentir l'affichage. Sur le web, le calcul se fait normalement.
- **Le serveur calcule la partie.** Les joueurs n'envoient que la position de
  leur raquette : tout le monde voit la même partie. Après une coupure, un
  joueur a 15 secondes pour revenir.

| Package | Utilisation |
|---|---|
| `flutter_riverpod` | Gestion d'état |
| `web_socket_channel` | Connexion au serveur |
| `shared_preferences` | Enregistrement des réglages |
| `audioplayers` | Sons |
| `gamepads` | Manettes |
| `sensors_plus` | Inclinaison du téléphone |
| `flutter_localizations`, `intl` | Traductions |

## Tests

```
flutter analyze
flutter test
```

Les 50 tests couvrent le moteur, l'ordinateur, le serveur et la reconnexion, la
caméra, les images, les commandes et les menus.

## Performances

Mesures faites en mode profile sur un iPhone 18 Pro, pendant des parties contre
l'ordinateur :

![Flutter DevTools : 120 FPS en moyenne](docs/images/devtools-120fps.png)

| Mesure | Résultat |
|---|---|
| Fréquence moyenne | 120 FPS |
| Calcul d'une image (UI) | 0,2 ms (médiane) |
| Dessin d'une image (Raster) | 0,5 ms (médiane) |
| Images trop lentes (plus de 8,3 ms) | 5 sur 12 243 |

À 120 FPS, chaque image doit être prête en moins de 8,3 ms. Ici, il faut moins
de 1 ms : les barres du graphique sont trop basses pour être visibles.

Pour refaire la mesure, lancer `flutter run --profile` sur un téléphone et
ouvrir l'onglet Performance de Flutter DevTools.

## Équipe

| Membre | Tâches réalisées |
|---|---|
| [sohaila-1](https://github.com/sohaila-1) | Moteur et jeu local, réseau et reconnexion, Riverpod, traductions, sons, vibrations, manette, version iPhone |
| [Joiniko](https://github.com/Joiniko) | Inclinaison, mode solo et Isolate, images et étincelles, caméra, réseau sur Android, README |

## Usage de l'IA

Le code et cette documentation ont été écrits avec l'aide de Claude
(Anthropic).
