# Pong Duel

Jeu de Pong à 2 joueurs, réalisé avec Flutter.

## Lancer le projet

```
flutter pub get
flutter run
```

## Installer sur un iPhone

Il faut un Mac avec Xcode, et un compte Apple (gratuit).

1. Brancher l'iPhone et activer le mode développeur : Réglages >
   Confidentialité et sécurité > Mode développeur.
2. Ouvrir `ios/Runner.xcworkspace` dans Xcode, puis choisir son équipe dans
   Runner > Signing & Capabilities.
3. Lancer `flutter run --release` et choisir l'iPhone.

Au premier lancement, accepter l'accès au réseau local : il sert à joindre le
serveur de jeu.

## Jouer en réseau

Un ordinateur lance le serveur :

```
dart run bin/server.dart
```

Chaque joueur choisit « Jouer en ligne » et saisit l'adresse affichée par le
serveur. Les appareils doivent être sur le même Wi-Fi.

## Architecture

| Dossier | Rôle |
|---|---|
| `lib/game` | Moteur, réglages et états du jeu |
| `lib/audio` | Bruitages préchargés |
| `lib/input` | Manettes |
| `lib/state` | Providers Riverpod : partie, affichage, langue |
| `lib/ui` | Écrans, menus et dessin |
| `lib/l10n` | Textes en français et en anglais |
| `lib/net` | Messages réseau et partie en ligne |
| `lib/server`, `bin` | Serveur WebSocket |

Le serveur fait autorité : il calcule la balle et le score. Les joueurs
n'envoient que la position de leur raquette. Après une coupure, la partie est
gelée et le joueur a 15 secondes pour revenir, grâce à un jeton.

## Contrôles

| Joueur | Tactile | Clavier (AZERTY) | Manette |
|---|---|---|---|
| Haut | Glisser dans la moitié haute | Q / D | 2e manette |
| Bas | Glisser dans la moitié basse | Flèches gauche / droite | 1re manette |

En ligne, chacun voit sa raquette en bas et peut utiliser toutes ces touches.

À la manette, on joue au stick gauche ou à la croix, et Start met en pause.
Échap met le jeu en pause (partie locale seulement). Le premier à 7 points gagne.

## Tests

```
flutter test
```

## Usage de l'IA

Le code a été écrit avec l'aide de Claude (Anthropic).
