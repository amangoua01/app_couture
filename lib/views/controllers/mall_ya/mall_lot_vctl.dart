import 'dart:io';
import 'package:ateliya/api/mall_api.dart';
import 'package:ateliya/api/modele_boutique_api.dart';
import 'package:ateliya/data/models/mall_modele_boutique.dart';
import 'package:ateliya/data/models/modele_boutique_image.dart';
import 'package:ateliya/tools/extensions/future.dart';
import 'package:ateliya/tools/widgets/inputs/c_bottom_image_picker.dart';
import 'package:ateliya/tools/widgets/messages/c_snackbar.dart';
import 'package:ateliya/views/controllers/abstract/auth_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum LotMode { nouveaute, promotion }

/// Même limite que pour un article classique : garder l'écran simple.
const _maxImagesSupplementaires = 2;

/// Une ligne d'un lot (identique à la ligne du formulaire web).
class LigneLot {
  int? boutiqueId;
  MallModeleBoutique? modele;
  File? image;
  final TextEditingController qteCtrl = TextEditingController(text: '1');
  final TextEditingController prixCtrl = TextEditingController();
  final TextEditingController prixUniteCtrl = TextEditingController();
  DateTime? dateFin;
  bool actif = true;

  /// Photos supplémentaires déjà rattachées au modèle boutique choisi (table
  /// de liaison ModeleBoutiqueImage) : affichées et modifiables ici aussi,
  /// pour ne pas forcer un aller-retour vers la fiche article.
  List<ModeleBoutiqueImage> images = [];
  bool isSavingImage = false;

  void dispose() {
    qteCtrl.dispose();
    prixCtrl.dispose();
    prixUniteCtrl.dispose();
  }
}

class MallLotVctl extends AuthViewController {
  final _api = MallApi();
  final _modeleBoutiqueApi = ModeleBoutiqueApi();
  final LotMode mode;
  final List<MallModeleBoutique> modeles;

  MallLotVctl({required this.mode, required this.modeles});

  bool get isPromo => mode == LotMode.promotion;

  late final List<LigneLot> lignes = [LigneLot()..boutiqueId = _boutiqueUnique];

  /// Boutiques distinctes présentes dans les modèles, triées par nom.
  late final List<MallBoutiqueInfo> boutiques = () {
    final map = <int, MallBoutiqueInfo>{};
    for (final m in modeles) {
      if (m.boutique != null) map[m.boutique!.id] = m.boutique!;
    }
    return map.values.toList()..sort((a, b) => a.libelle.compareTo(b.libelle));
  }();

  int? get _boutiqueUnique => boutiques.length == 1 ? boutiques.first.id : null;

  List<MallModeleBoutique> modelesDe(int? boutiqueId) =>
      boutiqueId == null
          ? const []
          : modeles.where((m) => m.boutique?.id == boutiqueId).toList();

  void setBoutique(int index, int? id) {
    final l = lignes[index];
    if (l.boutiqueId != id) {
      l.boutiqueId = id;
      l.modele = null;
    }
    update();
  }

  void addLigne() {
    // La nouvelle ligne reprend la boutique de la précédente.
    lignes.add(LigneLot()..boutiqueId = lignes.last.boutiqueId);
    update();
  }

  void removeLigne(int index) {
    if (lignes.length == 1) return;
    lignes[index].dispose();
    lignes.removeAt(index);
    update();
  }

  void setModele(int index, MallModeleBoutique? m) {
    lignes[index].modele = m;
    lignes[index].images = List.of(m?.images ?? []);
    if (m != null && lignes[index].prixCtrl.text.isEmpty) {
      lignes[index].prixCtrl.text = m.prix.split('.').first;
    }
    update();
  }

  bool peutAjouterImage(int index) =>
      lignes[index].images.length < _maxImagesSupplementaires;

  Future<void> ajouterImageLigne(int index) async {
    final l = lignes[index];
    if (l.modele == null || !peutAjouterImage(index) || l.isSavingImage) return;
    final file = await CBottomImagePicker.show();
    if (file == null) return;

    l.isSavingImage = true;
    update();
    try {
      final res = await _modeleBoutiqueApi.addImages(l.modele!.id, [file]).load();
      if (res.status && res.data != null) {
        l.images = res.data!.images;
      } else {
        CSnackbar.show(message: res.message, isSuccess: false);
      }
    } finally {
      l.isSavingImage = false;
      update();
    }
  }

  Future<void> retirerImageLigne(int index, int imageIndex) async {
    final l = lignes[index];
    if (l.isSavingImage) return;
    final image = l.images[imageIndex];
    if (image.id == null) return;

    l.isSavingImage = true;
    update();
    try {
      final res = await _modeleBoutiqueApi.deleteImage(image.id!).load();
      if (res.status) {
        l.images.removeAt(imageIndex);
      } else {
        CSnackbar.show(message: res.message, isSuccess: false);
      }
    } finally {
      l.isSavingImage = false;
      update();
    }
  }

  void setImage(int index, File? f) {
    lignes[index].image = f;
    update();
  }

  void setDateFin(int index, DateTime? d) {
    lignes[index].dateFin = d;
    update();
  }

  void toggleActif(int index, bool v) {
    lignes[index].actif = v;
    update();
  }

  String _ymd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> soumettre() async {
    if (lignes.any((l) => l.modele == null)) {
      CSnackbar.show(
        message: 'Veuillez sélectionner un modèle pour chaque ligne',
      );
      return;
    }

    final items =
        lignes.map((l) {
          return <String, dynamic>{
            'modeleBoutiqueId': l.modele!.id,
            'quantite': int.tryParse(l.qteCtrl.text) ?? 1,
            'isNouveau': !isPromo,
            'isPromotion': isPromo,
            'isActive': l.actif,
            if (!isPromo && l.prixCtrl.text.isNotEmpty)
              'prixNouveau': l.prixCtrl.text,
            if (isPromo && l.prixCtrl.text.isNotEmpty)
              'prixPromotion': l.prixCtrl.text,
            if (isPromo && l.prixUniteCtrl.text.isNotEmpty)
              'prixUnite': l.prixUniteCtrl.text,
            if (isPromo && l.dateFin != null)
              'dateFinPromotion': '${_ymd(l.dateFin!)} 23:59:59',
          };
        }).toList();

    final res =
        await _api
            .createPromotionsNouveautes(
              items,
              images: lignes.map((l) => l.image).toList(),
            )
            .load();
    if (res.status) {
      CSnackbar.show(
        message:
            isPromo
                ? 'Promotions créées avec succès'
                : 'Nouveautés déclarées avec succès',
        isSuccess: true,
      );
      Get.back(result: true);
    } else {
      CSnackbar.show(message: res.message);
    }
  }

  @override
  void onClose() {
    for (final l in lignes) {
      l.dispose();
    }
    super.onClose();
  }
}
