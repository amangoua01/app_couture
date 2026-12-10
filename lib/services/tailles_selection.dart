import 'package:ateliya/data/models/taille_standard.dart';
import 'package:ateliya/services/measure_starter_pack.dart';

/// Rapproche l'ancien texte de taille d'un article (« M », « m, L ») de la liste standard.
abstract class TaillesSelection {
  /// Les morceaux d'un texte saisi à la main : « M, L / XL » donne M, L et XL.
  static List<String> morceaux(String? texte) =>
      (texte ?? '')
          .split(RegExp(r'[,;/|]+'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

  static String _cle(String s) =>
      MeasureStarterPack.normaliser(s).replaceAll(' ', '');

  /// Tailles de la liste qui correspondent au texte, sans casse ni accents ni espaces.
  static List<TailleStandard> depuisTexte(
    List<TailleStandard> liste,
    String? texte,
  ) {
    final parCle = <String, TailleStandard>{};
    for (final t in liste) {
      parCle.putIfAbsent(_cle(t.libelle ?? ''), () => t);
    }
    final trouvees = <TailleStandard>[];
    for (final m in morceaux(texte)) {
      final t = parCle[_cle(m)];
      if (t != null && !trouvees.contains(t)) trouvees.add(t);
    }
    return trouvees;
  }

  /// Morceaux du texte sans équivalent dans la liste.
  static List<String> sansEquivalent(
    List<TailleStandard> liste,
    String? texte,
  ) {
    final connus = {for (final t in liste) _cle(t.libelle ?? '')};
    return morceaux(texte).where((m) => !connus.contains(_cle(m))).toList();
  }

  static String libelles(List<TailleStandard> tailles) =>
      tailles.map((e) => e.libelle ?? '').where((e) => e.isNotEmpty).join(', ');
}
