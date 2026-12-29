import 'dart:async';

import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/services/ringtone_service.dart';
import 'package:ateliya/views/static/mall_ya/mall_commandes_recues_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Alerte plein écran pour une nouvelle commande Mall : beaucoup de
/// marchands ne remarquent pas une simple notification classique, donc ce
/// bipeur sonne et vibre en boucle (comme un appel entrant) jusqu'à ce que
/// l'un des deux boutons soit touché.
class AlerteCommandeMallPage extends StatefulWidget {
  final String? titre;
  final String? libelle;

  const AlerteCommandeMallPage({super.key, this.titre, this.libelle});

  @override
  State<AlerteCommandeMallPage> createState() => _AlerteCommandeMallPageState();
}

class _AlerteCommandeMallPageState extends State<AlerteCommandeMallPage> {
  Timer? _sonnerie;

  @override
  void initState() {
    super.initState();
    // La vraie sonnerie d'appel du téléphone tourne en boucle côté natif
    // (voir RingtoneService) ; on rythme juste la vibration par-dessus,
    // jusqu'à ce que le marchand réagisse.
    RingtoneService.start();
    _sonnerie = Timer.periodic(const Duration(milliseconds: 1100), (_) {
      HapticFeedback.heavyImpact();
    });
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _sonnerie?.cancel();
    RingtoneService.stop();
    super.dispose();
  }

  void _voir() {
    _sonnerie?.cancel();
    RingtoneService.stop();
    Get.off(() => const MallCommandesRecuesPage());
  }

  void _ignorer() {
    _sonnerie?.cancel();
    RingtoneService.stop();
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _ignorer();
      },
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              children: [
                const Spacer(),
                Container(
                      width: 120,
                      height: 120,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        width: 84,
                        height: 84,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          size: 42,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      duration: 700.ms,
                      begin: const Offset(1, 1),
                      end: const Offset(1.12, 1.12),
                      curve: Curves.easeInOut,
                    ),
                const Gap(32),
                const Text(
                  'Nouvelle commande Mall !',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Gap(10),
                Text(
                  widget.libelle?.isNotEmpty == true
                      ? widget.libelle!
                      : (widget.titre ?? 'Un client vient de passer commande.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14.5, color: Colors.white.withValues(alpha: 0.85), height: 1.4),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _voir,
                    icon: const Icon(Icons.visibility_rounded),
                    label: const Text('Voir la commande', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const Gap(12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _ignorer,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white.withValues(alpha: 0.75),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Ignorer', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
