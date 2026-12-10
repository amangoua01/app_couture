import 'package:flutter/material.dart';
import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/data/models/accueil_data.dart';
import 'package:ateliya/data/models/atelier.dart';
import 'package:ateliya/data/models/entreprise.dart';
import 'package:ateliya/data/models/mesure.dart';
import 'package:ateliya/data/models/type_user.dart';
import 'package:ateliya/data/models/user.dart';
import 'package:ateliya/tools/constants/cache_key.dart';
import 'package:ateliya/views/controllers/home/home_page_vctl.dart';
import 'package:ateliya/views/static/home/home_page/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'store_harness.dart';

class _Ctl extends HomePageVctl {
  @override
  void onReady() {}
  @override
  Future<void> loadData() async {}
  @override
  Future<void> loadUnreadCount() async {}
}

Mesure _m(int id, String prenom, String nom, String retrait, double avance, double total, List<List<String>> pieces) => Mesure.fromJson({
      'id': id,
      'dateDepot': '2026-12-01T09:00:00+00:00',
      'dateRetrait': retrait,
      'avance': avance,
      'montantTotal': total,
      'resteArgent': total - avance,
      'etatFacture': 'NONTERMINEE',
      'client': {'id': id, 'nom': nom, 'prenom': prenom},
      'mesures': [
        for (final p in pieces) {'id': id * 10, 'nom': prenom, 'montant': total / pieces.length, 'etat': p[1], 'typeMesure': {'id': 1, 'libelle': p[0]}},
      ],
    });

void main() {
  testWidgets('accueil atelier', (t) async {
    await loadStoreFonts();
    Get.put<User>(
      User(id: 1, nom: 'Koné', prenoms: 'Aminata', type: TypeUser(id: 1, code: 'SADM'), entreprise: Entreprise(id: 1, libelle: 'Atelier Aminata', codeMarchand: 'AMINATA')),
      permanent: true,
    );
    Get.put<Rx<EntiteEntreprise>>(Rx<EntiteEntreprise>(Atelier(id: 12, libelle: 'Atelier Aminata')), tag: CacheKey.entite.name, permanent: true);
    final ctl = _Ctl()
      ..data = AccueilData(caisse: 735000, depenses: 94000, commandes: [
        _m(1, 'Awa', 'Traoré', '2026-12-10T10:00:00+00:00', 40000, 90000, [['Robe wax', 'En cours'], ['Pagne brodé', 'En cours']]),
        _m(2, 'Mariam', 'Diallo', '2026-12-12T10:00:00+00:00', 25000, 55000, [['Boubou femme', 'Non commencée']]),
        _m(3, 'Fatou', 'Coulibaly', '2026-12-15T10:00:00+00:00', 60000, 60000, [['Ensemble pagne', 'Terminée']]),
        _m(4, 'Salimata', 'Bamba', '2026-12-18T10:00:00+00:00', 30000, 75000, [['Robe de soirée', 'En cours']]),
      ]);
    ctl.travauxEnCours = 11;
    ctl.travauxTerminees = 38;
    ctl.isFirstLoad = false;
    ctl.obscureBalance = false;
    Get.put<HomePageVctl>(ctl);
    await shoot(t, 'atelier', phoneApp(const HomePage(), navIndex: 0), afterSettle: () async => t.drag(find.byType(ListView).first, const Offset(0, -16)));
  });
}
