import 'package:ateliya/data/models/categorie_mesure.dart';
import 'package:ateliya/data/models/type_mesure.dart';
import 'package:ateliya/services/measure_starter_pack.dart';
import 'package:ateliya/services/setup_guide.dart';
import 'package:flutter_test/flutter_test.dart';

CategorieMesure _c(int id, String l) => CategorieMesure(id: id, libelle: l);
TypeMesure _t(int id, String l, [List<CategorieMesure> cats = const []]) =>
    TypeMesure(id: id, libelle: l, categories: cats);

void main() {
  group('pack de mesures', () {
    final biblio = [
      _c(1, 'Épaule'), _c(2, 'Poitrine'), _c(3, 'TAILLE'),
      _c(4, 'longueur  manche'), _c(5, 'Hanches'), _c(6, 'Longueur jupe'),
      _c(7, 'Hauteur poitrine'),
    ];

    test('relie les mesures usuelles sans tenir compte des accents ni de la casse', () {
      final plan = MeasureStarterPack.plan([_t(10, 'Robe')], biblio);
      expect(plan, hasLength(1));
      expect(plan.first.categories.map((e) => e.id), [1, 2, 3, 5, 6, 7]);
    });

    test('garde l\'ordre recommandé et signale les mesures absentes', () {
      final plan = MeasureStarterPack.plan([_t(11, 'Chemise Homme')], biblio);
      expect(plan.first.categories.map((e) => e.id), [1, 2, 3, 4]);
      expect(plan.first.introuvables, ['encolure', 'tour de cou']);
    });

    test('ne touche pas un type déjà réglé', () {
      final plan = MeasureStarterPack.plan([_t(10, 'Robe', [_c(1, 'Épaule')])], biblio);
      expect(plan, isEmpty);
    });

    test('ignore un vêtement inconnu et un type sans aucune mesure trouvée', () {
      expect(MeasureStarterPack.plan([_t(1, 'Cape de pluie')], biblio), isEmpty);
      expect(MeasureStarterPack.plan([_t(2, 'Robe')], [_c(9, 'Pointure')]), isEmpty);
    });

    test('une mesure en double dans la bibliothèque n\'est reliée qu\'une fois', () {
      final plan = MeasureStarterPack.plan(
        [_t(10, 'Jupe')],
        [_c(1, 'Taille'), _c(2, 'taille'), _c(3, 'Hanches')],
      );
      expect(plan.first.categories.map((e) => e.id), [1, 3]);
    });
  });

  group('étapes de mise en route', () {
    test('atelier : la prochaine étape est la première non faite', () {
      final s = buildSetupSteps(const SetupFacts(isAtelier: true, aDesClients: true));
      expect(s.map((e) => e.fait), [false, true, false]);
      expect(s.prochaine!.action, SetupAction.mesures);
      expect(s.nbFaits, 1);
    });

    test('boutique : articles puis vente, terminé quand tout est fait', () {
      var s = buildSetupSteps(const SetupFacts(isAtelier: false));
      expect(s.prochaine!.action, SetupAction.article);
      s = buildSetupSteps(const SetupFacts(isAtelier: false, aDuStock: true));
      expect(s.prochaine!.action, SetupAction.vente);
      s = buildSetupSteps(const SetupFacts(isAtelier: false, aDuStock: true, aUneVente: true));
      expect(s.termine, isTrue);
      expect(s.prochaine, isNull);
    });

    test('les faits survivent à l\'enregistrement local', () {
      const f = SetupFacts(isAtelier: true, mesuresPretes: true, aUneCommande: true);
      final r = SetupFacts.fromJson(f.toJson());
      expect(r.isAtelier, isTrue);
      expect(r.mesuresPretes, isTrue);
      expect(r.aUneCommande, isTrue);
      expect(r.aDesClients, isFalse);
    });
  });
}
