import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/data/models/accueil_data.dart';
import 'package:ateliya/data/models/atelier.dart';
import 'package:ateliya/data/models/categorie_mesure.dart';
import 'package:ateliya/data/models/entreprise.dart';
import 'package:ateliya/data/models/type_mesure.dart';
import 'package:ateliya/data/models/type_user.dart';
import 'package:ateliya/data/models/user.dart';
import 'package:ateliya/services/measure_starter_pack.dart';
import 'package:ateliya/services/setup_guide.dart';
import 'package:ateliya/tools/constants/cache_key.dart';
import 'package:ateliya/tools/widgets/setup_guide_card.dart';
import 'package:ateliya/views/controllers/home/home_page_vctl.dart';
import 'package:ateliya/views/controllers/home/setup_guide_vctl.dart';
import 'package:ateliya/views/controllers/type_mesure/measure_starter_pack_vctl.dart';
import 'package:ateliya/views/static/home/home_page/home_page.dart';
import 'package:ateliya/views/static/type_mesure/measure_starter_pack_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'store_harness.dart';

class _Home extends HomePageVctl {
  @override
  void onReady() {}
  @override
  Future<void> loadData() async {}
  @override
  Future<void> loadUnreadCount() async {}
}

class _Guide extends SetupGuideVctl {
  @override
  Future<void> charger() async {
    facts = const SetupFacts(isAtelier: true, aDesClients: true);
    update();
  }
}

class _Pack extends MeasureStarterPackVctl {
  @override
  void onReady() {}
}

void main() {
  testWidgets('guide sur l\'accueil atelier', (t) async {
    SharedPreferences.setMockInitialValues({});
    await loadStoreFonts();
    Get.put<User>(User(id: 1, nom: 'Koné', type: TypeUser(id: 1, code: 'SADM'), entreprise: Entreprise(id: 1, libelle: 'Atelier Aminata', codeMarchand: 'A')), permanent: true);
    Get.put<Rx<EntiteEntreprise>>(Rx<EntiteEntreprise>(Atelier(id: 12, libelle: 'Atelier Aminata')), tag: CacheKey.entite.name, permanent: true);
    final home = _Home()..data = AccueilData(caisse: 0);
    home.isFirstLoad = false;
    Get.put<HomePageVctl>(home);
    final g = _Guide();
    await shoot(
      t,
      'guide_accueil',
      phoneApp(
        Scaffold(
          backgroundColor: const Color(0xFFEDF2EF),
          appBar: AppBar(backgroundColor: const Color(0xFF0A3A30), title: const Text('Accueil', style: TextStyle(color: Colors.white))),
          body: ListView(padding: const EdgeInsets.all(12), children: [SetupGuideCard(home: home, controller: g)]),
        ),
        navIndex: 0,
      ),
    );
  });

  testWidgets('écran du pack', (t) async {
    await loadStoreFonts();
    Get.reset();
    CategorieMesure c(int i, String l) => CategorieMesure(id: i, libelle: l);
    final biblio = [c(1, 'Épaule'), c(2, 'Poitrine'), c(3, 'Taille'), c(4, 'Hanches'), c(5, 'Longueur jupe'), c(6, 'Hauteur poitrine'), c(7, 'Longueur manche'), c(8, 'Longueur dos'), c(9, 'Ceinture')];
    final ctl = _Pack()
      ..isLoading = false
      ..items = MeasureStarterPack.plan([
        TypeMesure(id: 1, libelle: 'robe'),
        TypeMesure(id: 2, libelle: 'jupe'),
        TypeMesure(id: 3, libelle: 'boubou femme'),
      ], biblio);
    Get.put<MeasureStarterPackVctl>(ctl);
    await shoot(t, 'guide_pack', phoneApp(const MeasureStarterPackPage(), pushed: true));
  });
}
