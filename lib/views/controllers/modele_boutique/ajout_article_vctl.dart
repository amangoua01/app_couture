import 'dart:io';

import 'package:ateliya/views/controllers/home/boutique_page_vctl.dart';
import 'package:ateliya/data/models/taille_standard.dart';
import 'package:ateliya/services/tailles_selection.dart';
import 'package:ateliya/api/modele_api.dart';
import 'package:ateliya/api/modele_boutique_api.dart';
import 'package:ateliya/data/models/abstract/fichier.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/fichier_local.dart';
import 'package:ateliya/data/models/modele.dart';
import 'package:ateliya/data/models/modele_boutique.dart';
import 'package:ateliya/tools/constants/entite_entreprise_type.dart';
import 'package:ateliya/tools/extensions/future.dart';
import 'package:ateliya/tools/widgets/inputs/c_bottom_image_picker.dart';
import 'package:ateliya/tools/widgets/messages/c_message_dialog.dart';
import 'package:ateliya/tools/widgets/messages/c_snackbar.dart';
import 'package:ateliya/views/controllers/abstract/auth_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Nombre maximal de photos supplémentaires qu'on laisse ajouter en une fois,
/// pour garder l'écran simple (le backend n'impose pas cette limite).
const _maxPhotosSupplementaires = 2;

/// Ajout d'un article en une seule page.
///
/// Côté serveur, un article de boutique est un « modèle » (nom, photo) puis un
/// « modèle boutique » (prix, quantité). Le commerçant n'a pas à connaître
/// cette distinction : on enchaîne les deux créations pour lui.
class AjoutArticleVctl extends AuthViewController {
  final formKey = GlobalKey<FormState>();
  final nomCtl = TextEditingController();
  final prixCtl = TextEditingController();
  final quantiteCtl = TextEditingController(text: '1');
  final tailleCtl = TextEditingController();
  List<TailleStandard>? tailleStandards;
  Fichier? photo;

  /// Photos supplémentaires de cet article précis (pas du modèle de base) :
  /// uploadées juste après la création, une fois l'article identifié.
  final List<File> photosSupplementaires = [];
  bool isSaving = false;
  int nbAjoutes = 0;

  final _modeleApi = ModeleApi();
  final _modeleBoutiqueApi = ModeleBoutiqueApi();

  /// Modèle déjà créé quand la seconde étape a échoué : on le réutilise au
  /// nouvel essai plutôt que d'en créer un doublon.
  Modele? _modeleCree;

  Future<void> choisirPhoto() async {
    final file = await CBottomImagePicker.show();
    if (file != null) {
      photo = FichierLocal.fromFile(file);
      update();
    }
  }

  bool get peutAjouterPhotoSupplementaire =>
      photosSupplementaires.length < _maxPhotosSupplementaires;

  Future<void> choisirPhotoSupplementaire() async {
    if (!peutAjouterPhotoSupplementaire) return;
    final file = await CBottomImagePicker.show();
    if (file != null) {
      photosSupplementaires.add(file);
      update();
    }
  }

  void retirerPhotoSupplementaire(int index) {
    photosSupplementaires.removeAt(index);
    update();
  }

  /// Champs lus tels que saisis : prix et quantité sont des nombres entiers.
  int get prix => int.tryParse(prixCtl.text.trim()) ?? 0;
  int get quantite => int.tryParse(quantiteCtl.text.trim()) ?? 0;

  String? validerNom(String? v) =>
      (v ?? '').trim().isEmpty ? "Donnez un nom à l'article" : null;

  String? validerPrix(String? v) =>
      (int.tryParse((v ?? '').trim()) ?? 0) <= 0 ? 'Indiquez le prix de vente' : null;

  String? validerQuantite(String? v) =>
      int.tryParse((v ?? '').trim()) == null ? 'Indiquez la quantité' : null;

  /// Enregistre l'article. Avec [encore], reste sur la page pour en ajouter un autre.
  Future<void> enregistrer({bool encore = false}) async {
    if (isSaving) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    final entite = getEntite().value;
    if (entite.isEmpty || entite.type != EntiteEntrepriseType.boutique) {
      CMessageDialog.show(message: 'Choisissez d\'abord une boutique.');
      return;
    }

    isSaving = true;
    update();
    try {
      var modele = _modeleCree;
      if (modele == null) {
        final res = await _modeleApi
            .create(Modele(libelle: nomCtl.text.trim(), photo: photo))
            .load();
        if (!res.status) {
          CMessageDialog.show(message: res.message);
          return;
        }
        modele = _modeleCree = res.data;
      }

      final liste = tailleStandards;
      final taille =
          liste != null ? TaillesSelection.libelles(liste) : tailleCtl.text.trim();
      final res = await _modeleBoutiqueApi
          .create(
            ModeleBoutique(
              modele: modele,
              boutique: Boutique(id: entite.id),
              quantite: quantite,
              prix: '$prix',
              taille: taille.isEmpty ? null : taille,
              tailleStandards: liste,
              haveCommission: false,
            ),
          )
          .load();
      if (!res.status) {
        CMessageDialog.show(
          message: '${res.message}\nVotre article est gardé : appuyez de nouveau sur Enregistrer.',
        );
        return;
      }

      final nouvelArticleId = res.data?.id;
      if (photosSupplementaires.isNotEmpty && nouvelArticleId != null) {
        final imagesRes = await _modeleBoutiqueApi
            .addImages(nouvelArticleId, photosSupplementaires)
            .load();
        if (!imagesRes.status) {
          // L'article est déjà créé : on ne bloque pas dessus, on prévient juste.
          CSnackbar.show(
            message: "Article ajouté, mais les photos supplémentaires n'ont pas pu être envoyées.",
            isSuccess: false,
          );
        }
      }

      nbAjoutes++;
      if (Get.isRegistered<BoutiquePageVctl>()) Get.find<BoutiquePageVctl>().invalider();
      _modeleCree = null;
      if (encore) {
        _vider();
        CSnackbar.show(message: 'Article ajouté. Vous pouvez en ajouter un autre.', isSuccess: true);
      } else {
        CSnackbar.show(message: 'Article ajouté à votre boutique', isSuccess: true);
        Get.back(result: true);
      }
    } finally {
      isSaving = false;
      update();
    }
  }

  void _vider() {
    nomCtl.clear();
    prixCtl.clear();
    quantiteCtl.text = '1';
    tailleCtl.clear();
    if (tailleStandards != null) tailleStandards = [];
    photo = null;
    photosSupplementaires.clear();
    formKey.currentState?.reset();
  }

  /// Retour : si des articles ont été ajoutés, l'écran appelant se rafraîchit.
  void fermer() => Get.back(result: nbAjoutes > 0 ? true : null);

  @override
  void onClose() {
    nomCtl.dispose();
    prixCtl.dispose();
    quantiteCtl.dispose();
    tailleCtl.dispose();
    super.onClose();
  }
}
