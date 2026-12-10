import 'package:ateliya/services/measure_starter_pack.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/views/controllers/type_mesure/measure_starter_pack_vctl.dart';
import 'package:ateliya/views/static/type_mesure/type_mesure_list_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Propose d'un coup les mensurations usuelles de chaque vêtement, pour que le
/// couturier n'ait pas à les relier une par une.
class MeasureStarterPackPage extends StatelessWidget {
  const MeasureStarterPackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MeasureStarterPackVctl>(
      init: MeasureStarterPackVctl(),
      builder: (ctl) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: const Text('Mesures de départ'),
          ),
          body: _corps(ctl),
          bottomNavigationBar: ctl.items.isEmpty || ctl.isLoading
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: FilledButton(
                      onPressed: ctl.isApplying ? null : ctl.installer,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: ctl.isApplying
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              ctl.items.length > 1
                                  ? 'Installer pour ${ctl.items.length} vêtements'
                                  : 'Installer pour ce vêtement',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _corps(MeasureStarterPackVctl ctl) {
    if (ctl.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (ctl.erreur != null) {
      return _message(
        icone: Icons.wifi_off_rounded,
        titre: 'Connexion impossible',
        texte: ctl.erreur!,
        bouton: 'Réessayer',
        onTap: ctl.charger,
      );
    }
    if (ctl.items.isEmpty) {
      return _message(
        icone: Icons.check_circle_outline_rounded,
        titre: 'Vos mesures sont déjà prêtes',
        texte:
            "Chaque vêtement a déjà ses mensurations. Vous pouvez les ajuster à tout moment dans « Types de mesure ».",
        bouton: 'Voir mes types de mesure',
        onTap: () => Get.off(() => const TypeMesureListPage()),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const Text(
          'On prépare vos mesures',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          "Pour chaque vêtement, voici les mesures qu'on prend d'habitude. Vous pourrez en ajouter ou en retirer ensuite.",
          style: TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        for (final it in ctl.items) _carte(it),
      ],
    );
  }

  Widget _carte(StarterPackItem it) {
    final nom = (it.type.libelle ?? '').trim();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nom.isEmpty ? nom : nom[0].toUpperCase() + nom.substring(1),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in it.categories)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    c.libelle ?? '',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _message({
    required IconData icone,
    required String titre,
    required String texte,
    required String bouton,
    required VoidCallback onTap,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 52, color: AppColors.primary),
            const SizedBox(height: 14),
            Text(
              titre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              texte,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(bouton),
            ),
          ],
        ),
      ),
    );
  }
}
