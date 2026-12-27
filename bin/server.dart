import 'dart:io';

import 'package:pong_duel/server/pong_server.dart';

/// Lance le serveur : dart run bin/server.dart
Future<void> main() async {
  final server = await PongServer.bind();
  stdout.writeln('Serveur Pong Duel démarré (port ${server.port}).');
  stdout.writeln('Adresse à saisir sur les autres appareils du même Wi-Fi :');
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  for (final interface in interfaces) {
    for (final address in interface.addresses) {
      stdout.writeln('  ${address.address}');
    }
  }
  stdout.writeln('Ctrl+C pour arrêter.');
}
