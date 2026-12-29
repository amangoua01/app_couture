import 'package:ateliya/tools/widgets/selecteur_tailles.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/fichier_server.dart';
import 'package:ateliya/data/models/modele_boutique.dart';
import 'package:ateliya/tools/components/card_style.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/extensions/types/double.dart';
import 'package:ateliya/tools/extensions/types/string.dart';
import 'package:ateliya/tools/extensions/types/text_editing_controller.dart';
import 'package:ateliya/tools/services/sound_service.dart';
import 'package:ateliya/tools/widgets/body_edition_page.dart';
import 'package:ateliya/tools/widgets/inputs/c_drop_down_form_field.dart';
import 'package:ateliya/tools/widgets/inputs/c_text_form_field.dart';
import 'package:ateliya/tools/widgets/messages/c_alert_dialog.dart';
import 'package:ateliya/tools/widgets/placeholder_builder.dart';
import 'package:ateliya/tools/widgets/placeholder_widget.dart';
import 'package:ateliya/views/controllers/modele_boutique/edition_modele_boutique_page_vctl.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';

class EditionModeleBoutiquePage extends StatelessWidget {
  final ModeleBoutique? item;
  const EditionModeleBoutiquePage({super.key, this.item});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: EditionModeleBoutiquePageVctl(item),
      builder:
          (ctl) => BodyEditionPage(
            ctl,
            module: "modèle boutique",
            readOnly: !ctl.user.isAdmin,
            item: item,
            children: [
              Center(child: _photoPrincipale(ctl)),
              const Gap(20),
              if (ctl.item != null) ...[
                _CardSection(
                  icon: Icons.photo_library_rounded,
                  title: "Photos supplémentaires",
                  trailing: Text(
                    "${ctl.images.length}/2",
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                  subtitle:
                      "D'autres angles ou couleurs de cet article, en plus de la photo ci-dessus.",
                  child: _PhotosSupplementaires(ctl),
                ),
                const Gap(14),
              ],
              _CardSection(
                icon: Icons.inventory_2_rounded,
                title: "Article",
                child: Column(
                  children: [
                    CDropDownFormField(
                      externalLabel: "Modèle",
                      selectedItem: ctl.modele,
                      enabled: ctl.user.isAdmin,
                      itemAsString: (p0) => p0.libelle.value,
                      require: true,
                      items: (p0, p1) => ctl.getModeles(),
                      onChanged: (p0) {
                        ctl.modele = p0;
                        ctl.update();
                      },
                    ),
                    CDropDownFormField<Boutique>(
                      externalLabel: "Boutique",
                      selectedItem: ctl.boutique,
                      require: true,
                      enabled: ctl.user.isAdmin,
                      items: (p0, p1) => ctl.getBoutiques(),
                      onChanged: (p0) {
                        ctl.boutique = p0;
                        ctl.update();
                      },
                      itemAsString: (p0) => p0.libelle.value,
                    ),
                  ],
                ),
              ),
              const Gap(14),
              _CardSection(
                icon: Icons.straighten_rounded,
                title: "Taille, couleur et code-barres",
                child: Column(
                  children: [
                    SelecteurTailles(
                      label: "Tailles (facultatif)",
                      selection: ctl.tailleStandards,
                      texteCtl: ctl.tailleCtl,
                      enabled: ctl.user.isAdmin,
                      onChanged: (v) {
                        ctl.tailleStandards = v;
                        ctl.update();
                      },
                    ),
                    CTextFormField(
                      externalLabel: "Code barre",
                      controller: ctl.codeBarreCtl,
                      enabled: ctl.user.isAdmin,
                      keyboardType: TextInputType.number,
                      hintText: "Saisir ou générer un code barre",
                      onChanged: (_) => ctl.update(),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: "Scanner",
                            icon: const Icon(
                              Icons.qr_code_scanner,
                              color: AppColors.primary,
                            ),
                            onPressed: () async {
                              final res = await SimpleBarcodeScanner.scanBarcode(
                                context,
                                barcodeAppBar: const BarcodeAppBar(
                                  appBarTitle: 'Scanner le code barre',
                                  centerTitle: true,
                                ),
                                isShowFlashIcon: true,
                              );
                              if (res != null && res != '-1') {
                                SoundService.playBeep();
                                ctl.codeBarreCtl.text = res;
                                ctl.update();
                              }
                            },
                          ),
                          IconButton(
                            tooltip: "Générer",
                            icon: SvgPicture.asset(
                              'assets/images/svg/generate_bar_code.svg',
                            ),
                            onPressed: ctl.generateRandomBarcode,
                          ),
                        ],
                      ),
                    ),
                    if (ctl.codeBarreCtl.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 16),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.scaffoldBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.1),
                              ),
                            ),
                            child: BarcodeWidget(
                              barcode: Barcode.code128(),
                              data: ctl.codeBarreCtl.text,
                              width: 250,
                              height: 70,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(child: Icon(Icons.color_lens)),
                      title: const Text("Couleur"),
                      trailing: const Icon(Icons.arrow_drop_down),
                      subtitle: PlaceholderWidget(
                        condition: ctl.pickerColor != null,
                        placeholder: const Text("Aucune couleur sélectionnée"),
                        child: Container(
                          height: 20,
                          margin: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            color:
                                ctl.pickerColor != null
                                    ? Color(ctl.pickerColor!)
                                    : Colors.white,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                      onTap: () async {
                        int? colorCode = ctl.pickerColor;
                        await CAlertDialog.show(
                          title: "Couleur",
                          content: SingleChildScrollView(
                            child: ColorPicker(
                              pickerColor:
                                  colorCode != null ? Color(colorCode) : Colors.white,
                              onColorChanged: (color) {
                                colorCode = color.toARGB32();
                                ctl.update();
                              },
                              enableAlpha: false,
                              displayThumbColor: true,
                              paletteType: PaletteType.hsvWithHue,
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Get.back(),
                              child: const Text("Annuler"),
                            ),
                            TextButton(
                              onPressed: () {
                                ctl.pickerColor = colorCode;
                                ctl.update();
                                Get.back();
                              },
                              child: const Text("OK"),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const Gap(14),
              _CardSection(
                icon: Icons.sell_rounded,
                title: "Prix de vente",
                child: Column(
                  children: [
                    CTextFormField(
                      externalLabel: "Prix",
                      controller: ctl.prixCtl,
                      require: true,
                      enabled: ctl.user.isAdmin,
                      keyboardType: TextInputType.number,
                    ),
                    CTextFormField(
                      externalLabel: "Prix minimal",
                      controller: ctl.prixMinimalCtl,
                      require: true,
                      enabled: ctl.user.isAdmin,
                      keyboardType: TextInputType.number,
                      validator: (e) {
                        if (e.toDouble().value > ctl.prixCtl.toDouble()) {
                          return "Le prix minimal doit être inférieur au prix";
                        }
                        return null;
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text("Commission"),
                      subtitle: const Text(
                        "Si activé, l'article pourra être vendu au dessus du prix minimal",
                      ),
                      value: ctl.haveCommission,
                      onChanged: (value) {
                        ctl.haveCommission = value;
                        if (value != true) {
                          if (ctl.item == null) {
                            ctl.prixMaxCtl.text = "0";
                          } else {
                            if (ctl.prixMaxCtl.text.isEmpty) {
                              ctl.prixMaxCtl.text =
                                  (ctl.item!.prixMinimal ?? 0).toString();
                            }
                          }
                        }
                        ctl.update();
                      },
                    ),
                    CTextFormField(
                      externalLabel: "Prix maximal",
                      controller: ctl.prixMaxCtl,
                      require: ctl.haveCommission,
                      enabled: ctl.user.isAdmin && ctl.haveCommission,
                      keyboardType: TextInputType.number,
                      validator: (e) {
                        if (ctl.haveCommission) {
                          if (e.toDouble().value <= ctl.prixCtl.toDouble()) {
                            return "Le prix maximal doit être supérieur au prix.";
                          }
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              if (ctl.item == null) ...[
                const Gap(14),
                _CardSection(
                  icon: Icons.inventory_rounded,
                  title: "Stock de départ",
                  child: CTextFormField(
                    externalLabel: "Quantité",
                    controller: ctl.quantiteCtl,
                    enabled: ctl.user.isAdmin,
                    require: true,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ],
          ),
    );
  }

  Widget _photoPrincipale(EditionModeleBoutiquePageVctl ctl) {
    return Column(
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey.shade200,
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipOval(
            child: PlaceholderBuilder(
              placeholder: const Icon(Icons.image, color: Colors.grey, size: 30),
              condition: ctl.modele?.photo != null,
              builder: () {
                return Image.network(
                  (ctl.modele!.photo as FichierServer).fullUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.grey,
                        size: 60,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        const Gap(8),
        const Text(
          "Photo du modèle",
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// Carte groupant les champs d'une section (même habillage que la création
/// d'article), pour que l'écran se lise par blocs au lieu d'une longue liste
/// de champs sans hiérarchie visuelle.
class _CardSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  const _CardSection({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      decoration: CardStyle.bordered(radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const Gap(8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (subtitle != null) ...[
            const Gap(2),
            Padding(
              padding: const EdgeInsets.only(left: 26),
              child: Text(
                subtitle!,
                style: const TextStyle(fontSize: 12, height: 1.35, color: AppColors.textMuted),
              ),
            ),
          ],
          const Gap(10),
          child,
        ],
      ),
    );
  }
}

/// Photos propres à cet article (en plus de la photo du modèle de base,
/// affichée au-dessus, inchangée). Ajout/suppression immédiats : l'article
/// existe déjà (identifiant requis), pas besoin d'un bouton "Enregistrer".
class _PhotosSupplementaires extends StatelessWidget {
  final EditionModeleBoutiquePageVctl ctl;
  const _PhotosSupplementaires(this.ctl);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ctl.images.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          if (index == ctl.images.length) {
            return _ajouterTile();
          }
          return _miniPhoto(index);
        },
      ),
    );
  }

  Widget _miniPhoto(int index) {
    final url = ctl.images[index].fullUrl;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
            image: url == null
                ? null
                : DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
          ),
        ),
        if (ctl.user.isAdmin)
          Positioned(
            top: -6,
            right: -6,
            child: GestureDetector(
              onTap: ctl.isSavingImage ? null : () => ctl.retirerImage(index),
              child: Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  Widget _ajouterTile() {
    final actif = ctl.user.isAdmin && ctl.peutAjouterImage && !ctl.isSavingImage;
    return GestureDetector(
      onTap: actif ? ctl.ajouterImage : null,
      child: Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: actif ? 0.1 : 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: actif ? 0.5 : 0.2),
            width: 1.4,
          ),
        ),
        child: ctl.isSavingImage
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.secondary),
              )
            : Icon(Icons.add_rounded, color: actif ? AppColors.secondary : AppColors.textMuted),
      ),
    );
  }
}
