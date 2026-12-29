import 'dart:async';

import 'package:ateliya/api/emploi_api.dart';
import 'package:ateliya/data/models/annonce_emploi.dart';
import 'package:ateliya/services/voix_guide.dart';
import 'package:ateliya/tools/components/card_style.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/views/static/emploi/emploi_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// L'entrée vers les annonces d'emploi, sur l'accueil du responsable. Quand une annonce qu'il n'a pas
/// encore vue est arrivée, la carte se met en avant : un bip, une vibration et la voix de Sika
/// l'annoncent une seule fois. Sinon, c'est une simple ligne discrète.
class EmploiEntryCard extends StatefulWidget {
  const EmploiEntryCard({super.key});

  @override
  State<EmploiEntryCard> createState() => _EmploiEntryCardState();
}

class _EmploiEntryCardState extends State<EmploiEntryCard> with WidgetsBindingObserver {
  static const _kVue = 'emploi.derniere_annonce_vue';
  // Annonce déjà annoncée (bip + voix) pendant cette ouverture de l'app : évite de répéter à chaque retour à l'accueil.
  static int? _annonceeCetteSession;
  AnnonceEmploi? _nouvelle;
  Timer? _minuteur;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _verifier();
    // Tant que l'accueil est ouvert, on revérifie régulièrement : une annonce publiée depuis l'admin est
    // annoncée (bip + voix) en moins d'une minute, même sans notification push.
    _minuteur = Timer.periodic(const Duration(seconds: 30), (_) => _verifier());
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Revenir dans l'app (ex. en touchant la notification push) revérifie : une annonce publiée entre-temps
  /// est annoncée tout de suite, sans attendre le prochain démarrage.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _verifier();
  }

  Future<void> _verifier() async {
    final derniere = await EmploiApi().derniere();
    if (derniere == null || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    if (derniere.id == prefs.getInt(_kVue)) return;
    setState(() => _nouvelle = derniere);
    // Attire l'attention sans bloquer : bip + vibration, puis la voix. Tant que le responsable n'a pas ouvert
    // ou fermé l'annonce, l'alerte est redite à chaque ouverture de l'app (une fois par ouverture).
    if (_annonceeCetteSession == derniere.id) return;
    _annonceeCetteSession = derniere.id;
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.mediumImpact();
    VoixGuide.lireSiActive(derniere.annonceVocale);
  }

  Future<void> _marquerVue() async {
    final n = _nouvelle;
    if (n == null) return;
    await (await SharedPreferences.getInstance()).setInt(_kVue, n.id);
    if (mounted) setState(() => _nouvelle = null);
  }

  Future<void> _ouvrir() async {
    await VoixGuide.arreter();
    await _marquerVue();
    await Get.to(() => const EmploiPage());
  }

  @override
  Widget build(BuildContext context) {
    final n = _nouvelle;
    final alerte = n != null;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration:
          alerte
              ? BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.secondary, width: 1.5),
              )
              : CardStyle.bordered(radius: 18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _ouvrir,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.work_rounded, color: AppColors.secondary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alerte ? "Nouvelle annonce emploi" : "Emploi couture & mode",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      alerte ? "${n.titre} — ${n.metier}" : "Qui cherche du travail, qui recrute",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (alerte)
                IconButton(
                  tooltip: 'Écouter',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => VoixGuide.lire(n.annonceVocale),
                  icon: const Icon(Icons.volume_up_rounded, color: AppColors.secondary),
                ),
              if (alerte)
                IconButton(
                  tooltip: 'Plus tard',
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    await VoixGuide.arreter();
                    await _marquerVue();
                  },
                  icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
