import 'dart:io';

import 'package:flutter/services.dart';

/// Joue la véritable sonnerie d'appel du téléphone (via RingtoneManager côté
/// Android natif), pour que l'alerte "nouvelle commande Mall" sonne comme un
/// appel entrant plutôt qu'un simple bip. Aucun fichier audio à embarquer :
/// on utilise la sonnerie déjà choisie par l'utilisateur dans son téléphone.
abstract class RingtoneService {
  static const _channel = MethodChannel('ateliya/ringtone');

  static Future<void> start() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('start');
    } catch (_) {
      // Pas bloquant : l'alerte reste utilisable sans le son natif.
    }
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('stop');
    } catch (_) {}
  }
}
