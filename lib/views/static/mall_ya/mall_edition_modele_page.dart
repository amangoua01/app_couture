import 'package:ateliya/data/models/mall_modele_boutique.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/widgets/buttons/c_button.dart';
import 'package:ateliya/tools/widgets/inputs/c_image_picker_field.dart';
import 'package:ateliya/tools/widgets/inputs/c_text_form_field.dart';
import 'package:ateliya/views/controllers/mall_ya/mall_edition_modele_vctl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class MallEditionModelePage extends StatelessWidget {
  final MallModeleBoutique item;
  const MallEditionModelePage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: MallEditionModeleVctl(item: item),
      builder: (ctl) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: const Text(
              'Modifier le modèle',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              // Prix
              CTextFormField(
                externalLabel: 'Prix (FCFA)',
                controller: ctl.prixCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                hintText: 'Ex: 15000',
              ),
              const Gap(4),

              // Visibilité Mall
              _SectionCard(
                title: 'Visibilité Mall',
                subtitle: 'Gérer la visibilité',
                child: _ToggleRow(
                  icon: Icons.visibility_rounded,
                  iconColor: AppColors.primary,
                  title: 'Visible sur le mall',
                  subtitle: 'Afficher ce modèle aux clients',
                  value: ctl.isVisible,
                  onChanged: ctl.toggleVisible,
                ),
              ),
              const Gap(12),

              // Options
              _SectionCard(
                title: 'Options',
                child: Column(
                  children: [
                    _ToggleRow(
                      icon: Icons.fiber_new_rounded,
                      iconColor: AppColors.primary,
                      title: 'Nouveauté',
                      subtitle: ctl.isPromotion
                          ? 'Désactivez "Promotion" pour activer ceci'
                          : 'Mettre en avant ce modèle dans la section Nouveautés',
                      value: ctl.isNouveaute,
                      enabled: !ctl.isPromotion,
                      onChanged: ctl.toggleNouveaute,
                    ),
                    const Divider(height: 20),
                    _ToggleRow(
                      icon: Icons.straighten_rounded,
                      iconColor: AppColors.green,
                      title: 'Sur Mesure',
                      subtitle:
                          'Indique que ce modèle peut être fait sur mesure',
                      value: ctl.isSurMesure,
                      onChanged: ctl.toggleSurMesure,
                    ),
                    const Divider(height: 20),
                    _ToggleRow(
                      icon: Icons.local_offer_rounded,
                      iconColor: AppColors.secondary,
                      title: 'Promotion',
                      subtitle: ctl.isNouveaute
                          ? 'Désactivez "Nouveauté" pour activer ceci'
                          : 'Activer une réduction pour ce modèle',
                      value: ctl.isPromotion,
                      enabled: !ctl.isNouveaute,
                      onChanged: ctl.togglePromotion,
                    ),
                  ],
                ),
              ),
              const Gap(12),

              // Images
              _SectionCard(
                title: 'Images',
                child: Column(
                  children: [
                    SizedBox(
                      height: 160,
                      child: CImagePickerField(
                        label: 'Image de promotion / nouveauté',
                        path: ctl.imagePromo?.path,
                        onChanged: ctl.setImagePromo,
                        onDelete: () {
                          ctl.imagePromo = null;
                          ctl.update();
                        },
                      ),
                    ),
                    const Gap(16),
                    SizedBox(
                      height: 160,
                      child: CImagePickerField(
                        label: 'Photo',
                        path: ctl.photo?.path ?? item.modele?.photo?.fullUrl,
                        onChanged: ctl.setPhoto,
                        onDelete: () {
                          ctl.photo = null;
                          ctl.update();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(12),

              // Photos supplémentaires : pour que le client voie l'article
              // sous 2-3 angles sur sa fiche Mall, pas qu'une seule photo.
              // Modifiables seulement pour une Nouveauté : pour une simple
              // Promotion, on affiche juste celles déjà ajoutées depuis la
              // fiche article (pas de gestion en double).
              _SectionCard(
                title: 'Photos supplémentaires',
                subtitle: ctl.isNouveaute
                    ? "D'autres angles ou couleurs, en plus de la photo ci-dessus"
                    : "Déjà ajoutées depuis la fiche article. Activez \"Nouveauté\" pour les modifier ici.",
                child: _PhotosSupplementaires(ctl),
              ),
              const Gap(24),

              CButton(
                title: 'Enregistrer',
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                isLoading: ctl.isSaving,
                onPressed: ctl.isSaving ? null : ctl.save,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PhotosSupplementaires extends StatelessWidget {
  final MallEditionModeleVctl ctl;
  const _PhotosSupplementaires(this.ctl);

  @override
  Widget build(BuildContext context) {
    if (ctl.images.isEmpty && !ctl.isNouveaute) {
      return const Text(
        "Aucune photo supplémentaire pour cet article.",
        style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
      );
    }
    final itemCount = ctl.images.length + (ctl.isNouveaute ? 1 : 0);
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: itemCount,
        separatorBuilder: (_, __) => const Gap(10),
        itemBuilder: (context, index) {
          if (index == ctl.images.length) return _ajouterTile();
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
        if (ctl.isNouveaute)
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
    final actif = ctl.peutAjouterImage && !ctl.isSavingImage;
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

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _SectionCard({required this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          if (subtitle != null) ...[
            const Gap(2),
            Text(
              subtitle!,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
          const Gap(14),
          child,
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final void Function(bool) onChanged;
  final bool enabled;

  const _ToggleRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.primaryDark,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
