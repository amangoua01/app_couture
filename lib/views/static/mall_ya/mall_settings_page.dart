import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/widgets/buttons/c_button.dart';
import 'package:ateliya/tools/widgets/app_tab_bar.dart';
import 'package:ateliya/tools/widgets/inputs/c_text_form_field.dart';
import 'package:ateliya/views/controllers/mall_ya/mall_settings_vctl.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class MallSettingsPage extends StatelessWidget {
  const MallSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: MallSettingsVctl(),
      builder: (ctl) {
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBg,
            appBar: AppBar(
              title: const Text(
                'Paramètres boutique',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            body:
                ctl.loading
                    ? const _LoadingSkeleton()
                    : Column(
                      children: [
                        const AppTabBar(
                          isScrollable: true,
                          margin: EdgeInsets.fromLTRB(16, 8, 16, 4),
                          tabs: [
                            AppTabItem(
                              'Général',
                              icon: Icons.storefront_rounded,
                            ),
                            AppTabItem('Nouveautés', icon: Icons.auto_awesome),
                            AppTabItem(
                              'Promos',
                              icon: Icons.local_offer_rounded,
                            ),
                            AppTabItem('Réseaux', icon: Icons.share_rounded),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _GeneralTab(ctl: ctl),
                              _HeaderTab(
                                badgeCtl: ctl.nouveauHeaderBadgeCtl,
                                titleCtl: ctl.nouveauHeaderTitleCtl,
                                subtitleCtl: ctl.nouveauHeaderSubtitleCtl,
                                descriptionCtl: ctl.nouveauHeaderDescriptionCtl,
                                icon: Icons.auto_awesome,
                                color: AppColors.primary,
                                label: 'Nouveautés',
                                hint:
                                    'Bandeau affiché au-dessus de vos modèles marqués "Nouveau".',
                                onSave: ctl.saveNouveau,
                                saving: ctl.saving,
                              ),
                              _HeaderTab(
                                badgeCtl: ctl.promoHeaderBadgeCtl,
                                titleCtl: ctl.promoHeaderTitleCtl,
                                subtitleCtl: ctl.promoHeaderSubtitleCtl,
                                descriptionCtl: ctl.promoHeaderDescriptionCtl,
                                icon: Icons.local_offer_rounded,
                                color: AppColors.secondary,
                                label: 'Promotions',
                                hint:
                                    'Bandeau affiché au-dessus de vos modèles en promotion.',
                                onSave: ctl.savePromo,
                                saving: ctl.saving,
                              ),
                              _ReseauxTab(ctl: ctl),
                            ],
                          ),
                        ),
                      ],
                    ),
          ),
        );
      },
    );
  }
}

// ── Général ──────────────────────────────────────────────────────────────────

class _GeneralTab extends StatelessWidget {
  final MallSettingsVctl ctl;
  const _GeneralTab({required this.ctl});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        const _SectionHeader(
          icon: Icons.storefront_rounded,
          color: AppColors.primary,
          title: 'Informations générales',
          subtitle: 'Visibles par vos clients sur le Mall.',
        ),
        const Gap(16),
        _Card(
          children: [
            CTextFormField(
              externalLabel: 'Nom de la boutique',
              prefixIcon: const _FieldIcon(Icons.storefront_rounded),
              require: true,
              controller: ctl.libelleCtl,
              textCapitalization: TextCapitalization.words,
            ),
            CTextFormField(
              externalLabel: 'Email de contact',
              prefixIcon: const _FieldIcon(Icons.mail_outline_rounded),
              controller: ctl.emailCtl,
              keyboardType: TextInputType.emailAddress,
            ),
            CTextFormField(
              externalLabel: 'Téléphone',
              prefixIcon: const _FieldIcon(Icons.phone_outlined),
              controller: ctl.numeroCtl,
              keyboardType: TextInputType.phone,
            ),
            CTextFormField(
              externalLabel: 'Description / À propos',
              controller: ctl.descriptionCtl,
              maxLines: 4,
              margin: EdgeInsets.zero,
              textCapitalization: TextCapitalization.sentences,
            ),
          ],
        ),
        const Gap(24),
        CButton(
          title: 'Enregistrer',
          color: AppColors.primary,
          enabled: !ctl.saving,
          icon:
              ctl.saving
                  ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : null,
          onPressed: ctl.saveGeneral,
        ),
      ],
    );
  }
}

// ── Nouveautés / Promotions ───────────────────────────────────────────────────

class _HeaderTab extends StatelessWidget {
  final TextEditingController badgeCtl;
  final TextEditingController titleCtl;
  final TextEditingController subtitleCtl;
  final TextEditingController descriptionCtl;
  final IconData icon;
  final Color color;
  final String label;
  final String hint;
  final Future<void> Function() onSave;
  final bool saving;

  const _HeaderTab({
    required this.badgeCtl,
    required this.titleCtl,
    required this.subtitleCtl,
    required this.descriptionCtl,
    required this.icon,
    required this.color,
    required this.label,
    required this.hint,
    required this.onSave,
    this.saving = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        _SectionHeader(
          icon: icon,
          color: color,
          title: 'Entête $label',
          subtitle: hint,
        ),
        const Gap(16),
        _BandeauPreview(
          badgeCtl: badgeCtl,
          titleCtl: titleCtl,
          subtitleCtl: subtitleCtl,
          color: color,
          icon: icon,
          label: label,
        ),
        const Gap(16),
        _Card(
          children: [
            CTextFormField(
              externalLabel: 'Badge (ex : Collections Récentes)',
              prefixIcon: const _FieldIcon(Icons.sell_outlined),
              controller: badgeCtl,
              textCapitalization: TextCapitalization.sentences,
            ),
            CTextFormField(
              externalLabel: 'Titre principal',
              prefixIcon: const _FieldIcon(Icons.title_rounded),
              controller: titleCtl,
              textCapitalization: TextCapitalization.sentences,
            ),
            CTextFormField(
              externalLabel: 'Sous-titre',
              prefixIcon: const _FieldIcon(Icons.short_text_rounded),
              controller: subtitleCtl,
              textCapitalization: TextCapitalization.sentences,
            ),
            CTextFormField(
              externalLabel: 'Description longue',
              controller: descriptionCtl,
              maxLines: 4,
              margin: EdgeInsets.zero,
              textCapitalization: TextCapitalization.sentences,
            ),
          ],
        ),
        const Gap(24),
        CButton(
          title: 'Enregistrer',
          color: color,
          enabled: !saving,
          icon:
              saving
                  ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : null,
          onPressed: onSave,
        ),
      ],
    );
  }
}

// ── Réseaux sociaux ───────────────────────────────────────────────────────────

class _ReseauxTab extends StatelessWidget {
  final MallSettingsVctl ctl;
  const _ReseauxTab({required this.ctl});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        const _SectionHeader(
          icon: Icons.share_rounded,
          color: AppColors.primary,
          title: 'Réseaux sociaux',
          subtitle:
              'Ajoutez vos liens pour que vos clients puissent vous suivre.',
        ),
        const Gap(16),
        _Card(
          children: [
            _SocialField(
              icon: Icons.chat_rounded,
              color: const Color(0xFF25D366),
              label: 'WhatsApp',
              controller: ctl.whatsappCtl,
              keyboardType: TextInputType.phone,
            ),
            _SocialField(
              icon: Icons.facebook_rounded,
              color: const Color(0xFF1877F2),
              label: 'Facebook',
              controller: ctl.facebookCtl,
            ),
            _SocialField(
              icon: Icons.camera_alt_rounded,
              color: const Color(0xFFE1306C),
              label: 'Instagram',
              controller: ctl.instagramCtl,
            ),
            _SocialField(
              icon: Icons.music_note_rounded,
              color: AppColors.textDark,
              label: 'TikTok',
              controller: ctl.tiktokCtl,
            ),
            _SocialField(
              icon: Icons.alternate_email_rounded,
              color: const Color(0xFF1DA1F2),
              label: 'Twitter / X',
              controller: ctl.twitterCtl,
            ),
            _SocialField(
              icon: Icons.play_circle_rounded,
              color: const Color(0xFFFF0000),
              label: 'YouTube',
              controller: ctl.youtubeCtl,
              isLast: true,
            ),
          ],
        ),
        const Gap(24),
        CButton(
          title: 'Enregistrer',
          color: AppColors.primary,
          enabled: !ctl.saving,
          icon:
              ctl.saving
                  ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : null,
          onPressed: ctl.saveReseaux,
        ),
        const Gap(32),
        const _SectionHeader(
          icon: Icons.ads_click_rounded,
          color: AppColors.secondary,
          title: 'Pixels publicitaires',
          subtitle:
              'Suivez vos campagnes Facebook/Instagram et TikTok sur votre boutique.',
        ),
        const Gap(16),
        _Card(
          children: [
            _SocialField(
              icon: Icons.facebook_rounded,
              color: const Color(0xFF1877F2),
              label: 'Pixel Meta (Facebook/Instagram)',
              controller: ctl.metaPixelIdCtl,
              keyboardType: TextInputType.text,
            ),
            _SocialField(
              icon: Icons.music_note_rounded,
              color: AppColors.textDark,
              label: 'Pixel TikTok',
              controller: ctl.tiktokPixelIdCtl,
              keyboardType: TextInputType.text,
              isLast: true,
            ),
          ],
        ),
        const Gap(24),
        CButton(
          title: 'Enregistrer',
          color: AppColors.secondary,
          enabled: !ctl.saving,
          icon:
              ctl.saving
                  ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : null,
          onPressed: ctl.savePixels,
        ),
      ],
    );
  }
}

class _SocialField extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool isLast;

  const _SocialField({
    required this.icon,
    required this.color,
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.url,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return CTextFormField(
      externalLabel: label,
      controller: controller,
      keyboardType: keyboardType,
      margin: isLast ? EdgeInsets.zero : const EdgeInsets.only(bottom: 20),
      prefixIcon: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}

// ── Widgets communs ───────────────────────────────────────────────────────────

class _FieldIcon extends StatelessWidget {
  final IconData icon;
  const _FieldIcon(this.icon);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Icon(icon, color: AppColors.primary, size: 20),
  );
}

/// Aperçu en direct du bandeau tel que le verront les clients sur le Mall.
class _BandeauPreview extends StatelessWidget {
  final TextEditingController badgeCtl;
  final TextEditingController titleCtl;
  final TextEditingController subtitleCtl;
  final Color color;
  final IconData icon;
  final String label;
  const _BandeauPreview({
    required this.badgeCtl,
    required this.titleCtl,
    required this.subtitleCtl,
    required this.color,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([badgeCtl, titleCtl, subtitleCtl]),
      builder: (_, __) {
        final badge = badgeCtl.text.trim();
        final titre = titleCtl.text.trim();
        final sous = subtitleCtl.text.trim();
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.visibility_outlined,
                    color: Colors.white54,
                    size: 13,
                  ),
                  const Gap(5),
                  const Text(
                    'APERÇU DU BANDEAU',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
              const Gap(12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: AppColors.secondary, size: 12),
                    const Gap(5),
                    Text(
                      badge.isEmpty ? label : badge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(10),
              Text(
                titre.isEmpty ? 'Votre titre principal' : titre,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                  color: titre.isEmpty ? Colors.white38 : Colors.white,
                ),
              ),
              const Gap(4),
              Text(
                sous.isEmpty ? 'Votre sous-titre' : sous,
                style: TextStyle(
                  fontSize: 12,
                  color: sous.isEmpty ? Colors.white30 : Colors.white70,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  const _SectionHeader({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const Gap(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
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
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

// ── Loading skeleton ──────────────────────────────────────────────────────────

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: const [
          _SkeletonBox(height: 56, radius: 12),
          Gap(16),
          _SkeletonBox(height: 200, radius: 20),
          Gap(24),
          _SkeletonBox(height: 45, radius: 10),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double height;
  final double radius;
  const _SkeletonBox({required this.height, required this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
