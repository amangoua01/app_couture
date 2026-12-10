import 'package:ateliya/tools/widgets/selecteur_tailles.dart';
import 'package:ateliya/data/models/fichier_local.dart';
import 'package:ateliya/data/models/fichier_server.dart';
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
                    const Text(
                      "Vous pourrez ajouter d'autres tailles, couleurs et un code-barres plus tard.",
                      style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textMuted),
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
                      FilledButton(
                        onPressed: ctl.isSaving ? null : () => ctl.enregistrer(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Enregistrer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      ),
                      TextButton(
                        onPressed: ctl.isSaving ? null : () => ctl.enregistrer(encore: true),
                        child: const Text(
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
            ? null
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 34, color: AppColors.secondary),
                  SizedBox(height: 8),
                  Text('Ajouter une photo', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                  SizedBox(height: 2),
                  Text('Les clients achètent\nce qu\'ils voient', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                ],
              ),
      ),
    );
  }
}
