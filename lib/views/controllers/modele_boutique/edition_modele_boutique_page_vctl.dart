import 'package:ateliya/data/models/taille_standard.dart';
import 'package:ateliya/services/tailles_selection.dart';
import 'dart:math';

import 'package:ateliya/api/boutique_api.dart';
import 'package:ateliya/api/modele_api.dart';
import 'package:ateliya/api/modele_boutique_api.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/modele.dart';
import 'package:ateliya/data/models/modele_boutique.dart';
import 'package:ateliya/data/models/modele_boutique_image.dart';
import 'package:ateliya/tools/extensions/future.dart';
import 'package:ateliya/tools/extensions/types/double.dart';
import 'package:ateliya/tools/extensions/types/int.dart';
import 'package:ateliya/tools/extensions/types/string.dart';
import 'package:ateliya/tools/extensions/types/text_editing_controller.dart';
import 'package:ateliya/tools/widgets/inputs/c_bottom_image_picker.dart';
import 'package:ateliya/tools/widgets/messages/c_snackbar.dart';
import 'package:ateliya/views/controllers/abstract/edition_view_controller.dart';
import 'package:flutter/material.dart';

/// Même limite que la création d'article, pour garder l'écran simple.
const _maxImagesSupplementaires = 2;

class EditionModeleBoutiquePageVctl
    extends EditionViewController<ModeleBoutique, ModeleBoutiqueApi> {
  final quantiteCtl = TextEditingController(text: "0");
  final tailleCtl = TextEditingController();

  /// Tailles choisies dans la liste standard ; `null` = liste indisponible (texte libre).
  List<TailleStandard>? tailleStandards;
  final prixCtl = TextEditingController(text: "0");
  final prixMinimalCtl = TextEditingController(text: "0");
  final codeBarreCtl = TextEditingController();
  final modeleApi = ModeleApi();
  final boutiqueApi = BoutiqueApi();
  Boutique? boutique;
  Modele? modele;
  int? pickerColor;
  bool haveCommission = false;
  final prixMaxCtl = TextEditingController(text: "0");

  /// Photos supplémentaires déjà envoyées pour cet article (vide en création :
  /// il faut d'abord un identifiant, obtenu après le premier enregistrement).
  List<ModeleBoutiqueImage> images = [];
  bool isSavingImage = false;

  EditionModeleBoutiquePageVctl(super.item) : super(api: ModeleBoutiqueApi());

  bool get peutAjouterImage => images.length < _maxImagesSupplementaires;

  Future<void> ajouterImage() async {
    final existant = item;
    if (existant?.id == null || !peutAjouterImage || isSavingImage) return;
    final file = await CBottomImagePicker.show();
    if (file == null) return;

    isSavingImage = true;
    update();
    try {
      final res = await api.addImages(existant!.id!, [file]).load();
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
      final res = await api.deleteImage(image.id!).load();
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

  void generateRandomBarcode() {
    final random = Random();
    String code = "200";
    for (int i = 0; i < 9; i++) {
      code += random.nextInt(10).toString();
    }
    int sum = 0;
    for (int i = 0; i < 12; i++) {
      int digit = int.parse(code[i]);
      sum += (i % 2 == 0) ? digit : digit * 3;
    }
    int checksum = (10 - (sum % 10)) % 10;
    codeBarreCtl.text = "$code$checksum";
    update();
  }

  /// Texte de taille envoyé (les anciennes versions du serveur ne lisent que lui).
  String? get _tailleTexte {
    final liste = tailleStandards;
    final texte = liste != null ? TaillesSelection.libelles(liste) : tailleCtl.text.trim();
    return texte.isEmpty ? null : texte;
  }

  @override
  Future<ModeleBoutique?> onCreate() async {
    final data = ModeleBoutique(
      modele: modele,
      boutique: boutique,
      quantite: quantiteCtl.text.toInt().value,
      taille: _tailleTexte,
      tailleStandards: tailleStandards,
      prix: prixCtl.text,
      prixMinimal: prixMinimalCtl.toDouble(),
      color: pickerColor,
      haveCommission: haveCommission,
      prixMax: (haveCommission ? prixMaxCtl : prixMinimalCtl).toDouble(),
      codeBarre:
          codeBarreCtl.text.trim().isEmpty ? null : codeBarreCtl.text.trim(),
    );
    final res = await api.create(data).load();
    if (res.status) {
      CSnackbar.show(
        message: "Enregistré avec succès",
        isSuccess: true,
      );
      return res.data;
    } else {
      CSnackbar.show(message: "Une erreur est survenue", isSuccess: false);
    }
    return null;
  }

  @override
  void onInitForm(ModeleBoutique item) {
    modele = item.modele;
    boutique = item.boutique;
    tailleCtl.text = item.taille.value;
    // Pas encore relié à la liste : le sélecteur proposera ce que l'ancien texte désigne.
    tailleStandards =
        (item.tailleStandards?.isNotEmpty ?? false) ? item.tailleStandards : null;
    prixCtl.text = item.prix.toDouble().value.toString();
    prixMinimalCtl.text = item.prixMinimal?.toDouble().value.toString() ?? "0";
    pickerColor = item.color;
    haveCommission = item.haveCommission ?? false;
    prixMaxCtl.text = item.prixMax.value.toString();
    codeBarreCtl.text = item.codeBarre ?? "";
    images = item.images;
  }

  @override
  Future<ModeleBoutique?> onUpdate(ModeleBoutique item) async {
    item.modele = modele;
    item.boutique = boutique;
    item.prix = prixCtl.text;
    item.prixMinimal = prixMinimalCtl.toDouble();
    item.taille = _tailleTexte;
    item.tailleStandards = tailleStandards;
    item.color = pickerColor;
    item.haveCommission = haveCommission;
    item.prixMax = prixMaxCtl.toDouble();
    item.codeBarre =
        codeBarreCtl.text.trim().isEmpty ? null : codeBarreCtl.text.trim();
    final res = await api.update(item).load();
    if (res.status) {
      CSnackbar.show(
        message: "Enregistré avec succès",
        isSuccess: true,
      );
      return res.data;
    } else {
      CSnackbar.show(
        message: "Une erreur est survenue",
        isSuccess: false,
      );
    }
    return null;
  }

  Future<List<Modele>> getModeles() async {
    return modeleApi.listForSelect();
  }

  Future<List<Boutique>> getBoutiques() async {
    return boutiqueApi.listForSelect();
  }
}
