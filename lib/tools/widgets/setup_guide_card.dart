import 'package:ateliya/services/parcours_demarrage.dart';
import 'package:ateliya/services/setup_guide.dart';
import 'package:ateliya/services/voix_guide.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/constants/app_icons.dart';
import 'package:ateliya/tools/constants/env.dart';
import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/tools/constants/entite_entreprise_type.dart';
import 'package:ateliya/views/controllers/home/home_page_vctl.dart';
import 'package:ateliya/views/static/ateliers/edition_atelier_page.dart';
import 'package:ateliya/views/static/boutiques/edition_boutique_page.dart';
import 'package:ateliya/views/controllers/home/setup_guide_vctl.dart';
import 'package:ateliya/views/static/modele_boutique/ajout_article_page.dart';
import 'package:ateliya/views/static/type_mesure/measure_starter_pack_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Carte « Pour bien démarrer » de l'accueil : une seule étape mise en avant à
/// la fois, la suivante apparaît dès que la précédente est faite.
class SetupGuideCard extends StatelessWidget {
  final HomePageVctl home;

  /// Pour les tests d'affichage : fournit un suivi déjà rempli.
  final SetupGuideVctl? controller;
  const SetupGuideCard({super.key, required this.home, this.controller});

  /// Ce que l'accueil sait déjà sans appel de plus.
  SetupFacts _avecAccueil(SetupFacts f) => f.copyWith(
        aUneCommande: f.aUneCommande ||
            home.data.commandes.isNotEmpty ||
            (home.travauxEnCours ?? 0) + (home.travauxTerminees ?? 0) > 0,
        aUneVente: f.aUneVente || home.data.meilleuresVentes.isNotEmpty,
      );

  Future<void> _lancer(SetupAction a, SetupGuideVctl ctl) async {
    switch (a) {
      case SetupAction.mesures:
        await Get.to(() => const MeasureStarterPackPage());
      case SetupAction.client:
        await home.goToClient();
      case SetupAction.commande:
        await home.goToMesure();
      case SetupAction.article:
        await Get.to(() => const AjoutArticlePage());
      case SetupAction.vente:
        await home.goToVente();
    }
    await ctl.charger();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SetupGuideVctl>(
      init: controller ?? SetupGuideVctl(),
      builder: (ctl) {
        WidgetsBinding.instance.addPostFrameCallback((_) => ctl.verifierEspace());
        final f = ctl.facts;
        // Guide fini ou mis de côté (« Plus tard ») : place à la proposition de l'autre espace.
        if (ctl.termine || ctl.masque) return _proposerAutreEspace(ctl);
        if (f == null) return const SizedBox.shrink();
        final steps = buildSetupSteps(_avecAccueil(f));
        if (steps.termine) {
          WidgetsBinding.instance.addPostFrameCallback((_) => ctl.terminer());
          return const SizedBox.shrink();
        }
        final prochaine = steps.prochaine!;
        // Sika annonce chaque étape une seule fois ; le haut-parleur la relit à la demande.
        WidgetsBinding.instance.addPostFrameCallback((_) =>
            VoixGuide.dire('etape_${prochaine.action.name}', Narration.etape(prochaine.action)));

        return Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.secondary.withValues(alpha: 0.55)),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pour bien démarrer',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Écouter Sika',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => VoixGuide.lire(Narration.etape(prochaine.action)),
                    icon: const Icon(Icons.volume_up_rounded, size: 22, color: AppColors.secondary),
                  ),
                  Text(
                    '${steps.nbFaits} sur ${steps.length}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: steps.nbFaits / steps.length,
                  minHeight: 6,
                  backgroundColor: AppColors.ligthGrey,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(height: 14),
              for (final s in steps) _ligne(s, s == prochaine),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _lancer(prochaine.action, ctl),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        prochaine.bouton,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: ctl.cacher,
                    child: const Text(
                      'Plus tard',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _demanderAide(prochaine.titre),
                  icon: const Icon(Icons.chat_outlined, size: 16),
                  label: const Text("Besoin d'aide ? Écrivez-nous sur WhatsApp"),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.textMuted,
                  ),
                ),
              ),
              if (_peutAjouterAutreEspace(ctl))
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _creerAutreEspace(ctl, _atelierActif),
                    icon: Icon(_atelierActif ? Icons.storefront_rounded : Icons.content_cut_rounded, size: 16),
                    label: Text(_atelierActif ? 'Ajouter aussi une boutique' : 'Ajouter aussi un atelier'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      foregroundColor: AppColors.secondary,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Configuration terminée : on propose de créer aussi l'autre type d'espace (atelier si c'est une
  /// boutique, boutique si c'est un atelier). Une fois créé, on y bascule : son propre guide démarre.
  bool get _atelierActif => home.getEntite().value.type == EntiteEntrepriseType.succursale;

  /// Administrateur qui n'a pas encore l'autre type d'espace, et n'a pas dit « Plus tard ».
  bool _peutAjouterAutreEspace(SetupGuideVctl ctl) {
    final autreExiste = _atelierActif ? home.user.hasBoutique : home.user.hasSuccursale;
    return home.user.isAdmin && !autreExiste && !ctl.propositionTraitee;
  }

  Widget _proposerAutreEspace(SetupGuideVctl ctl) {
    final atelierActif = _atelierActif;
    if (!_peutAjouterAutreEspace(ctl)) return const SizedBox.shrink();

    final texte = atelierActif ? Narration.proposerBoutique : Narration.proposerAtelier;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => VoixGuide.dire(atelierActif ? 'proposer_boutique' : 'proposer_atelier', texte),
    );
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  atelierActif ? 'Votre atelier est prêt 🎉' : 'Votre boutique est prête 🎉',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
              ),
              IconButton(
                tooltip: 'Écouter Sika',
                visualDensity: VisualDensity.compact,
                onPressed: () => VoixGuide.lire(texte),
                icon: const Icon(Icons.volume_up_rounded, size: 22, color: AppColors.secondary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            atelierActif
                ? 'Vous vendez aussi des articles ? Créez votre boutique, Sika vous guide pas à pas.'
                : 'Vous cousez aussi sur mesure ? Créez votre atelier, Sika vous guide pas à pas.',
            style: const TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _creerAutreEspace(ctl, atelierActif),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(atelierActif ? 'Créer ma boutique' : 'Créer mon atelier', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: ctl.marquerPropositionTraitee,
                child: const Text('Plus tard', style: TextStyle(color: AppColors.textMuted)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _creerAutreEspace(SetupGuideVctl ctl, bool pourBoutique) async {
    await VoixGuide.arreter();
    final res = await Get.to(
      () => pourBoutique ? const EditionBoutiquePage() : const EditionAtelierPage(),
    );
    if (res is! EntiteEntreprise) return;
    if (pourBoutique) {
      home.user.hasBoutique = true;
    } else {
      home.user.hasSuccursale = true;
    }
    await ctl.marquerPropositionTraitee();
    home.setEntite(res);
    home.update();
    home.loadData();
    final suite = pourBoutique ? SetupAction.article : SetupAction.mesures;
    await VoixGuide.dire(
      'etape_${suite.name}',
      (pourBoutique ? Narration.boutiqueCreee : Narration.atelierCree) + Narration.etape(suite),
    );
  }

  /// Ouvre WhatsApp avec l'étape en cours déjà écrite, pour que le support sache où l'on bloque.
  Future<void> _demanderAide(String etape) async {
    final numero = Env.supportWhatsApp.replaceAll(RegExp(r'\D'), '');
    final message = Uri.encodeComponent(
      "Bonjour, j'ai besoin d'aide pour configurer Ateliya (étape : $etape).",
    );
    final uri = Uri.parse('https://wa.me/$numero?text=$message');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _ligne(SetupStep s, bool active) {
    final couleur = s.fait
        ? AppColors.green
        : active
            ? AppColors.secondary
            : AppColors.fieldBorder;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: s.fait ? AppColors.green : Colors.transparent,
              border: Border.all(color: couleur, width: 2),
            ),
            child: s.fait
                ? const Icon(AppIconsBold.check, size: 13, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.titre,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: s.fait ? AppColors.textMuted : AppColors.textDark,
                    decoration: s.fait ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (active) ...[
                  const SizedBox(height: 2),
                  Text(
                    s.description,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
