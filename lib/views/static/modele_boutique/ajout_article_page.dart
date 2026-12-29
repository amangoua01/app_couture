import 'package:ateliya/tools/widgets/selecteur_tailles.dart';
import 'package:ateliya/data/models/fichier_local.dart';
import 'package:ateliya/data/models/fichier_server.dart';
import 'package:ateliya/tools/components/card_style.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/widgets/inputs/c_text_form_field.dart';
import 'package:ateliya/views/controllers/modele_boutique/ajout_article_vctl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Ajouter un article à la boutique : photo, nom, prix, quantité.
class AjoutArticlePage extends StatelessWidget {
  /// Pour les tests d'affichage.
  final AjoutArticleVctl? controller;
  const AjoutArticlePage({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AjoutArticleVctl>(
      init: controller ?? AjoutArticleVctl(),
      builder: (ctl) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) ctl.fermer();
          },
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Scaffold(
              backgroundColor: AppColors.scaffoldBg,
              appBar: AppBar(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                title: const Text('Nouvel article'),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: ctl.fermer,
                ),
              ),
              body: Form(
                key: ctl.formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  children: [
                    Center(child: _photo(ctl)),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
                      decoration: CardStyle.bordered(radius: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CTextFormField(
                            externalLabel: "Nom de l'article",
                            hintText: 'Ex : Robe wax, Chemise bazin',
                            controller: ctl.nomCtl,
                            validator: ctl.validerNom,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                          ),
                          CTextFormField(
                            externalLabel: 'Prix de vente',
                            hintText: 'Ex : 15000',
                            controller: ctl.prixCtl,
                            validator: ctl.validerPrix,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            suffix: const Padding(
                              padding: EdgeInsets.only(right: 4),
                              child: Text('FCFA', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textMuted)),
                            ),
                            textInputAction: TextInputAction.next,
                          ),
                          CTextFormField(
                            externalLabel: 'Quantité en stock',
                            controller: ctl.quantiteCtl,
                            validator: ctl.validerQuantite,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            textInputAction: TextInputAction.next,
                          ),
                          SelecteurTailles(
                            selection: ctl.tailleStandards,
                            texteCtl: ctl.tailleCtl,
                            onChanged: (v) {
                              ctl.tailleStandards = v;
                              ctl.update();
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _photosSupplementaires(ctl),
                    const SizedBox(height: 14),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        "Vous pourrez ajouter d'autres tailles, couleurs et un code-barres plus tard.",
                        style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilledButton.icon(
                        onPressed: ctl.isSaving ? null : () => ctl.enregistrer(),
                        icon: const Icon(Icons.check_circle_rounded, size: 20),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        label: const Text('Enregistrer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      ),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: ctl.isSaving ? null : () => ctl.enregistrer(encore: true),
                        icon: const Icon(Icons.add_rounded, size: 18, color: AppColors.primary),
                        label: const Text(
                          'Enregistrer et en ajouter un autre',
                          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _photosSupplementaires(AjoutArticleVctl ctl) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: CardStyle.bordered(radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Photos supplémentaires (facultatif)',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AppColors.primary),
          ),
          const SizedBox(height: 2),
          const Text(
            "D'autres angles ou couleurs de cet article, en plus de la photo principale.",
            style: TextStyle(fontSize: 12, height: 1.35, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ctl.photosSupplementaires.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                if (index == ctl.photosSupplementaires.length) {
                  return _ajouterPhotoTile(ctl);
                }
                return _miniPhoto(ctl, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniPhoto(AjoutArticleVctl ctl, int index) {
    final file = ctl.photosSupplementaires[index];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            image: DecorationImage(image: FileImage(file), fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () => ctl.retirerPhotoSupplementaire(index),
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

  Widget _ajouterPhotoTile(AjoutArticleVctl ctl) {
    final actif = ctl.peutAjouterPhotoSupplementaire;
    return GestureDetector(
      onTap: actif ? ctl.choisirPhotoSupplementaire : null,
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
        child: Icon(
          Icons.add_rounded,
          color: actif ? AppColors.secondary : AppColors.textMuted,
        ),
      ),
    );
  }

  Widget _photo(AjoutArticleVctl ctl) {
    final p = ctl.photo;
    return GestureDetector(
      onTap: ctl.choisirPhoto,
      child: Container(
        width: 168,
        height: 168,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
          image: p == null
              ? null
              : DecorationImage(
                  fit: BoxFit.cover,
                  image: p is FichierServer
                      ? NetworkImage(p.fullUrl!) as ImageProvider
                      : FileImage((p as FichierLocal).file),
                ),
        ),
        child: p != null
            ? Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                  ),
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add_a_photo_rounded, size: 26, color: AppColors.secondary),
                  ),
                  const SizedBox(height: 10),
                  const Text('Ajouter une photo', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                  const SizedBox(height: 2),
                  const Text('Les clients achètent\nce qu\'ils voient', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                ],
              ),
      ),
    );
  }
}
