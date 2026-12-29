import 'package:ateliya/services/assistant_speech_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La voix du guide de mise en route : lit une consigne une seule fois, tant que l'utilisateur
/// ne l'a pas coupée. Elle repose sur la synthèse vocale de Sika ; si le téléphone n'en a pas,
/// tout continue de marcher en silence.
abstract class VoixGuide {
  static const _kActive = 'voix_guide.active';
  static const _kDites = 'voix_guide.dites';
  static final _enCours = <String>{};

  static Future<bool> active() async =>
      (await SharedPreferences.getInstance()).getBool(_kActive) ?? true;

  static Future<void> activer(bool valeur) async {
    await (await SharedPreferences.getInstance()).setBool(_kActive, valeur);
    if (!valeur) await arreter();
  }

  static Future<bool> dejaDit(String cle) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_kDites) ?? const []).contains(cle);
  }

  /// Nombre de fois où la bulle de [cle] a déjà été montrée à l'écran.
  static Future<int> nombreDeVues(String cle) async =>
      (await SharedPreferences.getInstance()).getInt('voix_guide.vues.$cle') ?? 0;

  /// Enregistre un nouvel affichage de la bulle [cle].
  static Future<void> enregistrerVue(String cle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('voix_guide.vues.$cle', (prefs.getInt('voix_guide.vues.$cle') ?? 0) + 1);
  }

  /// Au-delà de [seuil] affichages, l'utilisateur connaît déjà cette consigne : la bulle ne
  /// doit plus s'imposer automatiquement, pour ne pas l'encombrer.
  static Future<bool> dejaMaitrise(String cle, {int seuil = 3}) async =>
      (await nombreDeVues(cle)) >= seuil;

  /// Dit [texte] une seule fois pour [cle] (la clé est marquée avant de parler, pour qu'un
  /// double affichage de l'écran ne la répète pas). Rien si la voix est coupée.
  static Future<void> dire(String cle, String texte) async {
    if (_enCours.contains(cle)) return;
    _enCours.add(cle);
    try {
      if (!await active() || await dejaDit(cle)) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kDites, [...?prefs.getStringList(_kDites), cle]);
      await AssistantSpeechService().speak(texte, onDone: () {});
    } catch (_) {
      // Pas de voix disponible : le guide reste utilisable à l'écrit.
    }
  }

  /// Relit [texte] à la demande (bouton haut-parleur), même si la voix automatique est coupée.
  static Future<bool> lire(String texte) async {
    try {
      return await AssistantSpeechService().speak(texte, onDone: () {});
    } catch (_) {
      return false;
    }
  }

  /// Lit [texte] si la voix n'a pas été coupée (choix de l'utilisateur, à chaque fois).
  static Future<void> lireSiActive(String texte) async {
    try {
      if (await active()) await lire(texte);
    } catch (_) {}
  }

  static Future<void> arreter() => AssistantSpeechService().stop();
}
