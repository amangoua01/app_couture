import 'package:ateliya/data/models/modele_boutique.dart';
import 'package:ateliya/data/models/taille_standard.dart';
import 'package:ateliya/services/tailles_selection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final liste = [
    TailleStandard(id: 1, libelle: 'S'),
    TailleStandard(id: 2, libelle: 'M'),
    TailleStandard(id: 3, libelle: 'XL'),
    TailleStandard(id: 4, libelle: 'Taille unique'),
  ];

  test("l'ancien texte est rapproché sans tenir compte de la casse ni des espaces", () {
    final r = TaillesSelection.depuisTexte(liste, ' m , xl / S ');
    expect(r.map((e) => e.id), [2, 3, 1]);
  });

  test('doublons ignorés, texte vide = aucune taille', () {
    expect(TaillesSelection.depuisTexte(liste, 'M, m, M').length, 1);
    expect(TaillesSelection.depuisTexte(liste, null), isEmpty);
    expect(TaillesSelection.depuisTexte(liste, '  '), isEmpty);
  });

  test("les saisies sans équivalent sont signalées, pas perdues", () {
    expect(TaillesSelection.sansEquivalent(liste, 'M, 42, XXL'), ['42', 'XXL']);
  });

  test('envoi : ids seulement si la liste est gérée, texte toujours', () {
    final a = ModeleBoutique(taille: 'M', tailleStandards: [liste[1]]);
    expect(a.toJson()['tailleStandards'], [2]);
    final b = ModeleBoutique(taille: 'M');
    expect(b.toJson().containsKey('tailleStandards'), isFalse);
    expect(b.toJson()['taille'], 'M');
  });

  test("lecture : tailleStandards absent = liste vide, affichage retombe sur l'ancien texte", () {
    final m = ModeleBoutique.fromJson({'taille': 'L'});
    expect(m.tailleStandards, isEmpty);
    expect(m.tailleLabel, 'L');
    final n = ModeleBoutique.fromJson({
      'taille': 'M, XL',
      'tailleStandards': [
        {'id': 2, 'libelle': 'M'},
        {'id': 3, 'libelle': 'XL'}
      ]
    });
    expect(n.tailleLabel, 'M, XL');
  });
}
