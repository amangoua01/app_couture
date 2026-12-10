import 'package:ateliya/api/categorie_mesure_api.dart';
import 'package:ateliya/api/categorie_type_mesure_api.dart';
import 'package:ateliya/api/type_mesure_api.dart';
import 'package:ateliya/data/dto/create_categorie_type_mesure_dto.dart';
import 'package:ateliya/data/models/categorie_mesure.dart';
import 'package:ateliya/data/models/type_mesure.dart';

/// Une pièce à préparer : le type de vêtement et les mensurations qu'on lui
/// associe d'office.
class StarterPackItem {
  final TypeMesure type;

  /// Mensurations trouvées dans la bibliothèque, dans l'ordre recommandé.
  final List<CategorieMesure> categories;

  /// Mensurations recommandées mais absentes de la bibliothèque.
  final List<String> introuvables;

  const StarterPackItem({
    required this.type,
    required this.categories,
    this.introuvables = const [],
  });
}

class StarterPackResult {
  /// Nombre de types de vêtement qui ont reçu leurs mensurations.
  final int configures;

  /// Libellés des types qui n'ont pas pu être configurés.
  final List<String> echecs;

  const StarterPackResult({required this.configures, this.echecs = const []});

  bool get tout => echecs.isEmpty && configures > 0;
}

/// Pack de mesures de départ de l'atelier.
///
/// Le couturier n'a plus à relier à la main chaque mensuration à chaque
/// vêtement : on lui propose, vêtement par vêtement, les mesures usuelles
/// (épaule, poitrine, taille…). Les types déjà réglés ne sont jamais touchés.
///
/// Les mêmes règles existent côté serveur (`AddCategorie`) mais n'y sont
/// jamais appelées ; l'app les applique donc elle-même, avec les appels
/// existants, sans attendre un déploiement du serveur.
abstract class MeasureStarterPack {
  /// Mensurations recommandées par vêtement, dans l'ordre où on les prend.
  static const recommandations = <String, List<String>>{
    'costume': [
      'épaule', 'poitrine', 'taille', 'longueur dos', 'longueur manche',
      'longueur pantalon', 'ceinture',
    ],
    'chemise homme': [
      'épaule', 'poitrine', 'taille', 'longueur manche', 'encolure',
      'tour de cou',
    ],
    'pantalon homme': [
      'taille', 'hanches', 'longueur pantalon', 'tour de cuisse', 'fourche',
      'ceinture', 'longueur entrejambe',
    ],
    'robe': [
      'épaule', 'poitrine', 'taille', 'hanches', 'longueur jupe',
      'hauteur poitrine',
    ],
    'jupe': [
      'taille', 'hanches', 'longueur jupe', 'tour de jupe', 'ceinture',
    ],
    'boubou homme': [
      'épaule', 'poitrine', 'longueur dos', 'longueur manche', 'largeur dos',
    ],
    'boubou femme': [
      'épaule', 'poitrine', 'longueur dos', 'longueur manche',
      'hauteur poitrine',
    ],
    'kaba': [
      'épaule', 'poitrine', 'taille', 'hanches', 'longueur jupe',
      'hauteur poitrine',
    ],
    't-shirt': ['épaule', 'poitrine', 'longueur manche', 'encolure'],
    'jean': [
      'taille', 'hanches', 'longueur pantalon', 'tour de cuisse', 'fourche',
      'ceinture',
    ],
  };

  /// Compare sans tenir compte des majuscules, des accents ni de la ponctuation.
  static String normaliser(String? s) {
    const accents = {
      'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
      'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u',
      'ç': 'c', 'œ': 'oe',
    };
    final b = StringBuffer();
    for (final c in (s ?? '').toLowerCase().split('')) {
      b.write(accents[c] ?? c);
    }
    return b.toString().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
  }

  /// Ce qu'on installerait : un élément par type encore vide dont on connaît
  /// les mesures usuelles.
  static List<StarterPackItem> plan(
    List<TypeMesure> types,
    List<CategorieMesure> bibliotheque,
  ) {
    final parNom = <String, CategorieMesure>{};
    for (final c in bibliotheque) {
      if (c.id == null || !c.isActive) continue;
      parNom.putIfAbsent(normaliser(c.libelle), () => c);
    }
    final recos = {
      for (final e in recommandations.entries) normaliser(e.key): e.value,
    };

    final items = <StarterPackItem>[];
    for (final type in types) {
      if (type.id == null || type.categories.isNotEmpty) continue;
      final souhaitees = recos[normaliser(type.libelle)];
      if (souhaitees == null) continue;

      final trouvees = <CategorieMesure>[];
      final manquantes = <String>[];
      final vues = <int>{};
      for (final nom in souhaitees) {
        final c = parNom[normaliser(nom)];
        if (c == null) {
          manquantes.add(nom);
        } else if (vues.add(c.id!)) {
          trouvees.add(c);
        }
      }
      if (trouvees.isEmpty) continue;
      items.add(
        StarterPackItem(type: type, categories: trouvees, introuvables: manquantes),
      );
    }
    return items;
  }

  /// Types de l'atelier et bibliothèque de mensurations, prêts à être comparés.
  static Future<List<StarterPackItem>> charger() async {
    final types = await TypeMesureApi().typeMesureWithCategories();
    final cats = await CategorieMesureApi().list();
    if (!types.status || !cats.status) {
      throw Exception(types.status ? cats.message : types.message);
    }
    return plan(types.data!, cats.data!.items);
  }

  /// Installe le pack. Un type qui échoue n'empêche pas les suivants.
  static Future<StarterPackResult> appliquer(List<StarterPackItem> items) async {
    final api = CategorieTypeMesureApi();
    var ok = 0;
    final echecs = <String>[];
    for (final it in items) {
      final res = await api.createInTypeMesure(
        CreateCategorieTypeMesureDto(
          typeMesureId: it.type.id!,
          categories: it.categories.map((e) => e.id!).toList(),
        ),
      );
      if (res.status) {
        ok++;
      } else {
        echecs.add(it.type.libelle ?? 'Type ${it.type.id}');
      }
    }
    // Le sélecteur de pièces ne garde que les types qui ont des mesures.
    await TypeMesureApi().invalidateCache();
    return StarterPackResult(configures: ok, echecs: echecs);
  }
}
