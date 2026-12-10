import 'dart:async';
import 'dart:convert';

import 'package:ateliya/api/boutique_api.dart';
import 'package:ateliya/api/client_api.dart';
import 'package:ateliya/api/modele_api.dart';
import 'package:ateliya/api/type_mesure_api.dart';
import 'package:ateliya/services/setup_guide.dart';
import 'package:ateliya/tools/components/cache.dart';
import 'package:ateliya/tools/constants/entite_entreprise_type.dart';
import 'package:ateliya/views/controllers/abstract/auth_view_controller.dart';
import 'package:flutter/foundation.dart';

/// Suit l'avancement de la mise en route d'un espace (boutique ou atelier).
///
/// Chaque étape se coche d'après les données réellement présentes : rien à
/// cocher à la main. Le dernier état connu est gardé sur l'appareil, pour que
/// la carte s'affiche tout de suite à l'ouverture de l'accueil.
class SetupGuideVctl extends AuthViewController {
  SetupFacts? facts;
  bool masque = false;
  bool _enCours = false;

  /// Espace pour lequel [facts] a été calculé (type:id).
  String? _cle;

  String _cleEspace() {
    final e = getEntite().value;
    return '${user.entreprise?.id ?? 0}:${e.type.name}:${e.id ?? 0}';
  }

  String get _cleCache => 'setup_guide.facts.${_cleEspace()}';
  String get _cleMasque => 'setup_guide.hidden.${_cleEspace()}';

  @override
  void onReady() {
    charger();
    super.onReady();
  }

  /// Relit l'avancement quand l'utilisateur passe à une autre boutique ou
  /// à un autre atelier.
  void verifierEspace() {
    if (!_enCours && getEntite().value.isNotEmpty && _cle != _cleEspace()) {
      charger();
    }
  }

  /// À appeler à l'affichage et au retour d'une étape.
  Future<void> charger() async {
    final entite = getEntite().value;
    if (entite.isEmpty || _enCours) return;
    final cle = _cleEspace();
    if (_cle != cle) {
      _cle = cle;
      facts = null;
      masque = (await Cache.getBool(_cleMasque)) ?? false;
      final brut = await Cache.getString(_cleCache);
      if (brut != null) {
        try {
          facts = SetupFacts.fromJson(jsonDecode(brut) as Map<String, dynamic>);
        } catch (_) {}
      }
      update();
    }
    if (masque) return;

    _enCours = true;
    try {
      final frais = entite.type == EntiteEntrepriseType.succursale
          ? await _lireAtelier(facts)
          : await _lireBoutique(entite.id!, facts);
      if (_cle != cle) return; // l'utilisateur a changé d'espace entre-temps
      facts = frais;
      await Cache.setString(_cleCache, jsonEncode(frais.toJson()));
      if (buildSetupSteps(frais).termine) {
        // Tout est fait : la carte n'a plus de raison d'être.
        masque = true;
        await Cache.setBool(_cleMasque, true);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('SetupGuide: $e');
    } finally {
      _enCours = false;
      update();
    }
  }

  /// « Plus tard » : on ne remontre pas la carte avant une prochaine
  /// réinstallation ; l'utilisateur la retrouve pas à pas dans Options.
  Future<void> cacher() async {
    masque = true;
    await Cache.setBool(_cleMasque, true);
    update();
  }

  // Une lecture qui échoue garde la valeur précédente : pas de recul de
  // l'avancement affiché à cause d'un réseau faible.
  Future<SetupFacts> _lireAtelier(SetupFacts? avant) async {
    var mesures = avant?.mesuresPretes ?? false;
    var clients = avant?.aDesClients ?? false;
    await Future.wait([
      TypeMesureApi().typeMesureWithCategories().then((r) {
        if (r.status) mesures = r.data!.any((t) => t.categories.isNotEmpty);
      }),
      ClientApi().list(page: 1).then((r) {
        if (r.status) clients = r.data!.items.isNotEmpty;
      }),
    ]);
    return SetupFacts(
      isAtelier: true,
      mesuresPretes: mesures,
      aDesClients: clients,
      aUneCommande: avant?.aUneCommande ?? false,
    );
  }

  Future<SetupFacts> _lireBoutique(int boutiqueId, SetupFacts? avant) async {
    var modeles = avant?.aDesModeles ?? false;
    var stock = avant?.aDuStock ?? false;
    await Future.wait([
      ModeleApi().list(page: 1).then((r) {
        if (r.status) modeles = r.data!.items.isNotEmpty;
      }),
      BoutiqueApi().getModeleBoutiqueByBoutiqueId(boutiqueId).then((r) {
        if (r.status) stock = r.data!.any((e) => e.quantiteBoutique > 0);
      }),
    ]);
    return SetupFacts(
      isAtelier: false,
      aDesModeles: modeles,
      aDuStock: stock,
      aUneVente: avant?.aUneVente ?? false,
    );
  }
}
