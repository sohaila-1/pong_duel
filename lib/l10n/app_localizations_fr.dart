// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get language => 'Langue';

  @override
  String get sounds => 'Sons';

  @override
  String get tiltControls => 'Incliner pour jouer';

  @override
  String get playSolo => 'Jouer contre l\'ordinateur';

  @override
  String get playLocal => 'Jouer à 2 ici';

  @override
  String get playOnline => 'Jouer en ligne';

  @override
  String get serverAddress => 'Adresse du serveur';

  @override
  String get invalidAddress => 'Adresse invalide';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get quit => 'Quitter';

  @override
  String get playAgain => 'Rejouer';

  @override
  String get connecting => 'Connexion au serveur…';

  @override
  String get waitingOpponent => 'En attente d\'un adversaire…';

  @override
  String get opponentLost => 'Adversaire déconnecté, on l\'attend…';

  @override
  String get serverFull => 'Il y a déjà deux joueurs sur ce serveur.';

  @override
  String get youWin => 'Tu as gagné !';

  @override
  String get youLose => 'Tu as perdu…';

  @override
  String get topPlayerWins => 'Le joueur du haut gagne !';

  @override
  String get bottomPlayerWins => 'Le joueur du bas gagne !';
}
