import 'package:ateliya/api/entreprise_api.dart';
import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/tools/constants/entite_entreprise_type.dart';
import 'package:ateliya/services/parcours_demarrage.dart';
import 'package:ateliya/services/setup_guide.dart';
import 'package:ateliya/services/voix_guide.dart';
import 'package:ateliya/tools/components/card_style.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/widgets/messages/c_bottom_sheet.dart';
import 'package:ateliya/views/controllers/home/home_page_vctl.dart';
import 'package:ateliya/views/static/ateliers/edition_atelier_page.dart';
import 'package:ateliya/views/static/boutiques/edition_boutique_page.dart';
import 'package:ateliya/views/static/home/sub_pages/select_entreprise_bottom_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Premier écran d'un nouveau compte : Sika accueille à voix haute, on choisit boutique ou
/// atelier, on crée l'espace, puis le guide « Pour bien démarrer » de l'accueil prend le relais
/// (et Sika annonce l'étape suivante).
class ParcoursDemarrageWidget extends StatefulWidget {
  final HomePageVctl ctl;
  const ParcoursDemarrageWidget(this.ctl, {super.key});

  @override
  State<ParcoursDemarrageWidget> createState() => _ParcoursDemarrageWidgetState();
}

class _ParcoursDemarrageWidgetState extends State<ParcoursDemarrageWidget> {
  /// `true` = boutique, `false` = atelier, `null` = pas encore choisi.
  bool? _boutique;
  bool _voix = true;

  /// Compte qui a déjà un espace : on ne refait pas l'accueil, on le fait simplement choisir.
  bool get _retour => widget.ctl.user.hasBoutique || widget.ctl.user.hasSuccursale;

  /// Espaces du compte ; `null` = en cours de lecture, vide = lecture impossible.
  List<EntiteEntreprise>? _espaces;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    if (_retour) {
      await _chargerEspaces();
      return;
    }
    final active = await VoixGuide.active();
    if (mounted) setState(() => _voix = active);
    await VoixGuide.dire('accueil', Narration.accueil);
  }

  Future<void> _chargerEspaces() async {
    final res = await EntrepriseApi().getEntrepriseEntities();
    if (!mounted) return;
    final liste = res.status
        ? <EntiteEntreprise>[...res.data!.boutiques, ...res.data!.ateliers]
        : <EntiteEntreprise>[];
    setState(() => _espaces = liste);
    // Un seul espace : inutile de demander, on l'ouvre.
    if (liste.length == 1) _ouvrirEspace(liste.first);
  }

  void _ouvrirEspace(EntiteEntreprise e) {
    widget.ctl.setEntite(e);
    widget.ctl.update();
    widget.ctl.loadData();
  }

  @override
  void dispose() {
    VoixGuide.arreter();
    super.dispose();
  }

  Future<void> _basculerVoix() async {
    await VoixGuide.activer(!_voix);
    if (mounted) setState(() => _voix = !_voix);
  }

  Future<void> _choisir(bool boutique) async {
    setState(() => _boutique = boutique);
    await VoixGuide.lireSiActive(boutique ? Narration.choixBoutique : Narration.choixAtelier);
  }

  bool get _existe =>
      _boutique == true ? widget.ctl.user.hasBoutique : widget.ctl.user.hasSuccursale;

  Future<void> _creer() async {
    final boutique = _boutique!;
    await VoixGuide.arreter();
    if (_existe) {
      // L'espace existe déjà mais n'est pas sélectionné : on le fait choisir.
      final e = await CBottomSheet.show(
        isDismissible: true,
        child: const SelectEntrepriseBottomPage(),
        height: 600,
        isScrollControlled: true,
      );
      if (e != null) {
        widget.ctl.update();
        widget.ctl.loadData();
      }
      return;
    }
    final res = await Get.to(
      () => boutique ? const EditionBoutiquePage() : const EditionAtelierPage(),
    );
    if (res is! EntiteEntreprise) return;
    if (boutique) {
      widget.ctl.user.hasBoutique = true;
    } else {
      widget.ctl.user.hasSuccursale = true;
    }
    widget.ctl.setEntite(res);
    widget.ctl.update();
    widget.ctl.loadData();
    final suite = boutique ? SetupAction.article : SetupAction.mesures;
    // La suite est dite ici ; le guide de l'accueil ne la répétera pas.
    await VoixGuide.dire(
      'etape_${suite.name}',
      (boutique ? Narration.boutiqueCreee : Narration.atelierCree) + Narration.etape(suite),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_retour) return _choixEspace();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        _bandeau(),
        const SizedBox(height: 22),
        const Text(
          'Que voulez-vous gérer ?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        const Text(
          'Vous pourrez ajouter l\'autre plus tard.',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _choix(true, Icons.storefront_rounded, 'Une boutique', 'Vendre des articles')),
            const SizedBox(width: 12),
            Expanded(child: _choix(false, Icons.content_cut_rounded, 'Un atelier', 'Coudre sur mesure')),
          ],
        ),
        if (_boutique != null) ...[const SizedBox(height: 18), _parcours()],
      ],
    );
  }

  /// Compte déjà configuré : « Content de vous revoir », puis un espace à toucher.
  Widget _choixEspace() {
    final espaces = _espaces;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.waving_hand_rounded, color: AppColors.secondary, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Content de vous revoir !',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Touchez l\'espace que vous voulez ouvrir.',
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (espaces == null)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator(color: AppColors.secondary)),
          )
        else if (espaces.isEmpty)
          FilledButton(
            onPressed: _creer0,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.secondary,
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text('Choisir mon espace'),
          )
        else ...[
          for (final e in espaces) _carteEspace(e),
          if (widget.ctl.user.isAdmin) _carteAjouter(),
        ],
      ],
    );
  }

  /// Compte qui n'a qu'un type d'espace : on propose l'autre, avec son parcours guidé.
  Widget _carteAjouter() {
    final boutique = !widget.ctl.user.hasBoutique;
    if (widget.ctl.user.hasBoutique && widget.ctl.user.hasSuccursale) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: OutlinedButton.icon(
        onPressed: () => _ajouterEspace(boutique),
        icon: Icon(boutique ? Icons.storefront_rounded : Icons.content_cut_rounded),
        label: Text(boutique ? 'Ajouter aussi une boutique' : 'Ajouter aussi un atelier'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.secondary,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: AppColors.secondary, width: 1.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Future<void> _ajouterEspace(bool boutique) async {
    final res = await Get.to(
      () => boutique ? const EditionBoutiquePage() : const EditionAtelierPage(),
    );
    if (res is! EntiteEntreprise) return;
    if (boutique) {
      widget.ctl.user.hasBoutique = true;
    } else {
      widget.ctl.user.hasSuccursale = true;
    }
    _ouvrirEspace(res);
    final suite = boutique ? SetupAction.article : SetupAction.mesures;
    await VoixGuide.dire(
      'etape_${suite.name}',
      (boutique ? Narration.boutiqueCreee : Narration.atelierCree) + Narration.etape(suite),
    );
  }

  Future<void> _creer0() async {
    final e = await CBottomSheet.show(
      isDismissible: true,
      child: const SelectEntrepriseBottomPage(),
      height: 600,
      isScrollControlled: true,
    );
    if (e != null) {
      widget.ctl.update();
      widget.ctl.loadData();
    }
  }

  Widget _carteEspace(EntiteEntreprise e) {
    final atelier = e.type == EntiteEntrepriseType.succursale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _ouvrirEspace(e),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: CardStyle.bordered(radius: 18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: CardStyle.iconBadge(AppColors.primary),
                child: Icon(
                  atelier ? Icons.content_cut_rounded : Icons.storefront_rounded,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.libelle ?? '',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary),
                    ),
                    Text(
                      atelier ? 'Atelier' : 'Boutique',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bandeau() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bienvenue sur Ateliya !',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sika vous guide, étape par étape.',
                  style: TextStyle(fontSize: 13.5, color: Colors.white.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => VoixGuide.lire(Narration.accueil),
                  icon: const Icon(Icons.volume_up_rounded, size: 20),
                  label: const Text('Écouter Sika'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: _voix ? 'Couper la voix' : 'Activer la voix',
            onPressed: _basculerVoix,
            icon: Icon(
              _voix ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _choix(bool boutique, IconData icone, String titre, String sous) {
    final choisi = _boutique == boutique;
    return InkWell(
      onTap: () => _choisir(boutique),
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration:
            choisi
                ? BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.secondary, width: 2),
                )
                : CardStyle.bordered(radius: 18),
        child: Column(
          children: [
            Icon(icone, size: 34, color: choisi ? AppColors.secondary : AppColors.primary),
            const SizedBox(height: 10),
            Text(
              titre,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primary),
            ),
            const SizedBox(height: 2),
            Text(
              sous,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _parcours() {
    final boutique = _boutique!;
    final etapes = boutique ? Narration.etapesBoutique : Narration.etapesAtelier;
    final existe = _existe;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: CardStyle.bordered(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Votre parcours',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < etapes.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: i == 0 ? AppColors.secondary : AppColors.ligthGrey,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: i == 0 ? Colors.white : AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      etapes[i],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w500,
                        color: i == 0 ? AppColors.primary : AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _creer,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                existe
                    ? (boutique ? 'Ouvrir ma boutique' : 'Ouvrir mon atelier')
                    : (boutique ? 'Créer ma boutique' : 'Créer mon atelier'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
