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

/// Même limite que pour un article classique : garder l'écran simple.
const _maxImagesSupplementaires = 2;

class MallEditionModeleVctl extends AuthViewController {
  final MallModeleBoutique item;
  MallEditionModeleVctl({required this.item})
      : images = List.of(item.images),
        isVisible = item.isActive,
        isNouveaute = item.isNouveaute,
        isSurMesure = item.isSurMesure ?? false,
        isPromotion = item.isPromotion;

  final _api = MallApi();
  final _modeleBoutiqueApi = ModeleBoutiqueApi();

  /// Photos de cet article en plus de sa photo de base et de l'image de
  /// promotion/nouveauté ci-dessus : mêmes endpoints que pour un article
  /// classique (table de liaison ModeleBoutiqueImage), ajout/suppression
  /// immédiats, indépendants du bouton "Enregistrer".
  List<ModeleBoutiqueImage> images;
  bool isSavingImage = false;

  bool get peutAjouterImage => images.length < _maxImagesSupplementaires;

  Future<void> ajouterImage() async {
    if (!peutAjouterImage || isSavingImage) return;
    final file = await CBottomImagePicker.show();
    if (file == null) return;

    isSavingImage = true;
    update();
    try {
      final res = await _modeleBoutiqueApi.addImages(item.id, [file]).load();
      if (res.status && res.data != null) {
        images = res.data!.images;
      } else {
        CSnackbar.show(message: res.message, isSuccess: false);
      }
    } finally {
      isSavingImage = false;
      update();
    }
  }

  Future<void> retirerImage(int index) async {
    if (isSavingImage) return;
    final image = images[index];
    if (image.id == null) return;

    isSavingImage = true;
    update();
    try {
      final res = await _modeleBoutiqueApi.deleteImage(image.id!).load();
      if (res.status) {
        images.removeAt(index);
      } else {
        CSnackbar.show(message: res.message, isSuccess: false);
      }
    } finally {
      isSavingImage = false;
      update();
    }
  }

  late final prixCtrl = TextEditingController(text: item.prix);

  bool isVisible;
  bool isNouveaute;
  bool isSurMesure;
  bool isPromotion;

  File? imagePromo;
  File? photo;

  void toggleVisible(bool v) {
    isVisible = v;
    update();
  }

  void toggleNouveaute(bool v) {
    isNouveaute = v;
    // Un article est soit une nouveauté, soit une promotion, jamais les deux :
    // le prix barré n'a de sens que pour une promotion.
    if (v) isPromotion = false;
    update();
  }

  void toggleSurMesure(bool v) {
    isSurMesure = v;
    update();
  }

  void togglePromotion(bool v) {
    isPromotion = v;
    if (v) isNouveaute = false;
    update();
  }

  void setImagePromo(File f) {
    imagePromo = f;
    update();
  }

  void setPhoto(File f) {
    photo = f;
    update();
  }

  bool isSaving = false;

  Future<void> save() async {
    if (isSaving) return;
    isSaving = true;
    update();
    final res = await _api
        .updateModeleBoutique(
          item.id,
          prix: prixCtrl.text,
          isPromotion: isPromotion,
          isNouveau: isNouveaute,
          isSurMesure: isSurMesure,
          isActive: isVisible,
          image: imagePromo,
        )
        .load();
    isSaving = false;
    update();
    if (res.status) {
      CSnackbar.show(message: 'Modèle mis à jour avec succès', isSuccess: true);
      Get.back(result: true);
    } else {
      CSnackbar.show(message: res.message);
    }
  }

  @override
  void onClose() {
    prixCtrl.dispose();
    super.onClose();
  }
}
