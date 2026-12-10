import 'package:ateliya/views/controllers/modele_boutique/ajout_article_vctl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ctl = AjoutArticleVctl();

  test('le nom est obligatoire', () {
    expect(ctl.validerNom(''), isNotNull);
    expect(ctl.validerNom('   '), isNotNull);
    expect(ctl.validerNom('Robe wax'), isNull);
  });

  test('le prix doit être un nombre positif', () {
    expect(ctl.validerPrix(''), isNotNull);
    expect(ctl.validerPrix('0'), isNotNull);
    expect(ctl.validerPrix('15000'), isNull);
  });

  test('la quantité peut être zéro mais pas vide', () {
    expect(ctl.validerQuantite(''), isNotNull);
    expect(ctl.validerQuantite('0'), isNull);
    expect(ctl.validerQuantite('12'), isNull);
  });

  test('prix et quantité sont lus comme des entiers', () {
    ctl.prixCtl.text = ' 15000 ';
    ctl.quantiteCtl.text = '6';
    expect(ctl.prix, 15000);
    expect(ctl.quantite, 6);
    ctl.prixCtl.text = 'abc';
    expect(ctl.prix, 0);
  });
}
