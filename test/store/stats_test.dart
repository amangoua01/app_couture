import 'dart:convert';
import 'dart:io';

import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/stats/statistiques_boutique.dart';
import 'package:ateliya/data/models/type_user.dart';
import 'package:ateliya/data/models/user.dart';
import 'package:ateliya/tools/constants/cache_key.dart';
import 'package:ateliya/views/controllers/home/statistique_page_vctl.dart';
import 'package:ateliya/views/static/home/sub_pages/statistique_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'store_harness.dart';

class _Ctl extends StatistiquePageVctl {
  @override
  void onReady() {}
  @override
  Future<void> loadUnreadCount() async {}
}

void main() {
  testWidgets('stats', (t) async {
    await loadStoreFonts();
    Get.put<User>(User(id: 1, nom: 'Koné', prenoms: 'Aminata', type: TypeUser(id: 1, code: 'SADM')), permanent: true);
    Get.put<Rx<EntiteEntreprise>>(Rx<EntiteEntreprise>(Boutique(id: 66, libelle: 'Boutique Cocody')), tag: CacheKey.entite.name, permanent: true);
    final ctl = _Ctl()
      ..seed(1, StatistiquesBoutique.fromJson(jsonDecode(File('test/store/fixtures/stats_mois_riche.json').readAsStringSync())));
    ctl.periodIndex = 1;
    Get.put<StatistiquePageVctl>(ctl);
    await shoot(t, 'stats', phoneApp(const StatistiquePage(), navIndex: 1));
  });
}
