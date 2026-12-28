// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get sounds => 'Sounds';

  @override
  String get tiltControls => 'Tilt to play';

  @override
  String get playSolo => 'Play against the computer';

  @override
  String get playLocal => '2 players here';

  @override
  String get playOnline => 'Play online';

  @override
  String get serverAddress => 'Server address';

  @override
  String get invalidAddress => 'Invalid address';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get quit => 'Quit';

  @override
  String get playAgain => 'Play again';

  @override
  String get connecting => 'Connecting to the server…';

  @override
  String get waitingOpponent => 'Waiting for an opponent…';

  @override
  String get opponentLost => 'Opponent disconnected, waiting for them…';

  @override
  String get serverFull => 'This server already has two players.';

  @override
  String get youWin => 'You win!';

  @override
  String get youLose => 'You lose…';

  @override
  String get topPlayerWins => 'Top player wins!';

  @override
  String get bottomPlayerWins => 'Bottom player wins!';
}
