import 'package:ateliya/views/controllers/modele_boutique/ajout_article_vctl.dart';
import 'package:ateliya/views/static/home/sub_pages/stats/page_boutique/boutique_skeleton.dart';
import 'package:ateliya/views/static/modele_boutique/ajout_article_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'store_harness.dart';

void main() {
  testWidgets('page ajout article', (t) async {
    await loadStoreFonts();
    final ctl = AjoutArticleVctl()
      ..nomCtl.text = 'Robe wax évasée'
      ..prixCtl.text = '15000'
      ..quantiteCtl.text = '6';
    await shoot(t, 'article_ajout', phoneApp(AjoutArticlePage(controller: ctl), pushed: true));
  });

  testWidgets('boutique vide', (t) async {
    await loadStoreFonts();
    await shoot(
      t,
      'article_vide',
      phoneApp(
        Scaffold(
          backgroundColor: const Color(0xFFF8FAF9),
          appBar: AppBar(backgroundColor: const Color(0xFF0A3A30), title: const Text('Boutique', style: TextStyle(color: Colors.white))),
          body: BoutiqueVide(onAjouter: () {}, onRavitailler: () {}),
        ),
        navIndex: 2,
      ),
    );
  });
}
