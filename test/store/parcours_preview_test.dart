import 'package:ateliya/data/models/accueil_data.dart';
import 'package:ateliya/data/models/entreprise.dart';
import 'package:ateliya/data/models/type_user.dart';
import 'package:ateliya/data/models/user.dart';
import 'package:ateliya/views/controllers/home/home_page_vctl.dart';
import 'package:ateliya/views/static/home/widgets/parcours_demarrage_widget.dart';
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

Widget _ecran(HomePageVctl home) => phoneApp(
      Scaffold(
        backgroundColor: const Color(0xFFEDF2EF),
        appBar: AppBar(backgroundColor: const Color(0xFF0A3A30), title: const Text('Accueil', style: TextStyle(color: Colors.white))),
        body: ParcoursDemarrageWidget(home),
      ),
      navIndex: 0,
    );

void main() {
  for (final etat in ['accueil', 'boutique', 'atelier']) {
    testWidgets('parcours $etat', (t) async {
      SharedPreferences.setMockInitialValues({'voix_guide.active': false});
      await loadStoreFonts();
      Get.reset();
      Get.put<User>(User(id: 1, nom: 'Koné', type: TypeUser(id: 1, code: 'SADM'), entreprise: Entreprise(id: 1, libelle: 'Mon espace', codeMarchand: 'A')), permanent: true);
      final home = _Home()..data = AccueilData(caisse: 0);
      Get.put<HomePageVctl>(home);
      await shoot(
        t,
        'parcours_$etat',
        _ecran(home),
        afterSettle: etat == 'accueil'
            ? null
            : () async {
                await t.tap(find.text(etat == 'boutique' ? 'Une boutique' : 'Un atelier'));
              },
      );
    });
  }
}
