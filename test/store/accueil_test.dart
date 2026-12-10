import 'package:flutter/material.dart';
import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/data/models/accueil_data.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/entreprise.dart';
import 'package:ateliya/data/models/type_user.dart';
import 'package:ateliya/data/models/user.dart';
import 'package:ateliya/data/models/vente.dart';
import 'package:ateliya/tools/constants/cache_key.dart';
import 'package:ateliya/views/controllers/home/home_page_vctl.dart';
import 'package:ateliya/views/static/home/home_page/home_page.dart';
import 'package:flutter/material.dart';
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

void main() {
  testWidgets('accueil', (t) async {
    await loadStoreFonts();
    final user = User(
      id: 1,
      nom: 'Koné',
      prenoms: 'Aminata',
      type: TypeUser(id: 1, code: 'SADM', libelle: 'Admin'),
      entreprise: Entreprise(id: 1, libelle: 'Atelier Aminata', codeMarchand: 'AMINATA'),
    );
    Get.put<User>(user, permanent: true);
    Get.put<Rx<EntiteEntreprise>>(Rx<EntiteEntreprise>(Boutique(id: 66, libelle: 'Boutique Cocody')),
        tag: CacheKey.entite.name, permanent: true);

    Vente v(int i, String ref, double m, String c) => Vente.fromJson({
          'id': i,
          'montant': m,
          'reference': ref,
          'type': 'VENTE',
          'createdAt': '2026-12-0${i}T10:3$i:00+00:00',
          'client': {'id': i, 'nom': c.split(' ')[1], 'prenom': c.split(' ')[0]},
          'paiementBoutiqueLignes': [
            {'id': i, 'quantite': 1 + i % 2, 'montant': m},
          ],
        });

    final ctl = _Ctl()
      ..data = AccueilData(
        caisse: 485000,
        depenses: 62000,
        meilleuresVentes: [
          v(1, 'VNT-2026-0142', 45000, 'Awa Traoré'),
          v(2, 'VNT-2026-0141', 28000, 'Mariam Diallo'),
          v(3, 'VNT-2026-0140', 72000, 'Fatou Coulibaly'),
          v(4, 'VNT-2026-0139', 35000, 'Salimata Bamba'),
        ],
      );
    ctl.isFirstLoad = false;
    ctl.obscureBalance = false;
    Get.put<HomePageVctl>(ctl);

    await shoot(t, 'accueil', phoneApp(const HomePage(), navIndex: 0), afterSettle: () async => t.drag(find.byType(ListView).first, const Offset(0, -16)));
  });
}
