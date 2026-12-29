import 'package:ateliya/api/mall_api.dart';
import 'package:ateliya/data/models/mall_modele_boutique.dart';
import 'package:ateliya/tools/extensions/future.dart';
import 'package:ateliya/tools/widgets/messages/c_snackbar.dart';
import 'package:ateliya/views/controllers/abstract/auth_view_controller.dart';

class MallModelesVctl extends AuthViewController {
  final _api = MallApi();
  List<MallModeleBoutique> modeles = [];
  List<MallModeleBoutique> modelesArchives = [];
  List<MallModeleBoutique> promotions = [];
  List<MallModeleBoutique> nouveautes = [];

  /// Chargement de l'onglet courant (nouveautés/promotions affichées).
  bool loading = false;

  /// Chargement du catalogue complet (`modeles`), pour les boutons flottants
  /// "Nouveauté"/"Promotion" — indépendant de [loading] : les deux appels
  /// partent en parallèle au démarrage et ne finissent pas en même temps.
  bool loadingModeles = false;

  /// 0 = Nouveautés, 1 = Promotions. Pas d'onglet "Tous" : cet écran sert à
  /// gérer ce qui est mis en avant sur le Mall, pas à parcourir le catalogue
  /// complet (`modeles` reste chargé pour les actions "Nouveauté"/"Promotion"
  /// du bouton flottant, et pour les archives).
  int tabIndex = 0;
  String searchQuery = '';
  int? selectedBoutiqueId;

  /// Toutes les boutiques de l'entreprise (depuis le catalogue complet, pas
  /// seulement celles qui ont déjà une nouveauté/promotion), pour pouvoir
  /// choisir une boutique qui n'a encore rien avant d'y créer sa première.
  List<MallBoutiqueInfo> get boutiqueOptions {
    final seen = <int>{};
    return modeles
        .where((m) => m.boutique != null && seen.add(m.boutique!.id))
        .map((m) => m.boutique!)
        .toList();
  }

  /// Modèles du catalogue complet pour la boutique active (ou tout le
  /// catalogue si "Toutes les boutiques" est sélectionné) : c'est ce lot qui
  /// est proposé dans les écrans "Nouveauté"/"Promotion", pour ne pas mélanger
  /// les boutiques dans un même lot.
  List<MallModeleBoutique> get modelesBoutiqueActive =>
      selectedBoutiqueId == null
          ? modeles
          : modeles.where((m) => m.boutique?.id == selectedBoutiqueId).toList();

  void setBoutique(int? id) {
    selectedBoutiqueId = id;
    update();
  }

  void setTab(int i) {
    tabIndex = i;
    searchQuery = '';
    selectedBoutiqueId = null;
    update();
    if (i == 0 && nouveautes.isEmpty) _loadNouveautes();
    if (i == 1 && promotions.isEmpty) _loadPromotions();
  }

  void setSearch(String v) {
    searchQuery = v;
    update();
  }

  List<MallModeleBoutique> get filtered {
    final source = tabIndex == 1 ? promotions : nouveautes;
    var list = source;
    if (selectedBoutiqueId != null) {
      list = list.where((m) => m.boutique?.id == selectedBoutiqueId).toList();
    }
    if (searchQuery.isEmpty) return list;
    return list
        .where(
          (m) => (m.modele?.libelle ?? '').toLowerCase().contains(
            searchQuery.toLowerCase(),
          ),
        )
        .toList();
  }

  String? get _codeMarchand => user.entreprise?.codeMarchand;

  Future<void> loadModeles() async {
    loadingModeles = true;
    update();
    final res = await _api.getMyModeles().load();
    if (res.status) {
      modeles = res.data!.where((m) => m.isActive).toList();
      modelesArchives = res.data!.where((m) => !m.isActive).toList();
      // Une boutique active par défaut : évite de mélanger les boutiques
      // dans un même lot de nouveautés/promotions sans y penser.
      if (selectedBoutiqueId == null && boutiqueOptions.isNotEmpty) {
        selectedBoutiqueId = boutiqueOptions.first.id;
      }
    } else {
      CSnackbar.show(message: res.message);
    }
    loadingModeles = false;
    update();
  }

  Future<void> _loadNouveautes() async {
    final code = _codeMarchand;
    if (code == null || code.isEmpty) return;
    loading = true;
    update();
    final res = await _api.getNouveautes(code).load();
    if (res.status) {
      nouveautes = res.data!;
    } else {
      CSnackbar.show(message: res.message);
    }
    loading = false;
    update();
  }

  Future<void> _loadPromotions() async {
    final code = _codeMarchand;
    if (code == null || code.isEmpty) return;
    loading = true;
    update();
    final res = await _api.getPromotions(code).load();
    if (res.status) {
      promotions = res.data!;
    } else {
      CSnackbar.show(message: res.message);
    }
    loading = false;
    update();
  }

  /// Après la création d'un lot de nouveautés/promotions : tout recharger
  /// (le nouvel élément doit apparaître sans sortir et revenir sur l'écran).
  /// Séquentiel, pas en parallèle, pour la même raison que [_loadInitial].
  Future<void> refreshApresLot() async {
    await loadModeles();
    await _loadNouveautes();
    await _loadPromotions();
  }

  Future<void> reactiverModele(int id) async {
    final res = await _api.updateModeleVisibility(id).load();
    if (res.status) {
      CSnackbar.show(message: 'Modèle réactivé avec succès', isSuccess: true);
      await loadModeles();
    } else {
      CSnackbar.show(message: res.message);
    }
  }

  @override
  void onReady() {
    super.onReady();
    _loadInitial();
  }

  /// Chargements séquentiels, pas en parallèle : les deux passent par le même
  /// indicateur de chargement global (`.load()`), qui se mélange si deux
  /// appels se chevauchent et reste bloqué affiché indéfiniment.
  Future<void> _loadInitial() async {
    await loadModeles();
    await _loadNouveautes();
  }
}
