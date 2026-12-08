import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/views/static/abonnements/forfait_list_page.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Bandeau d'alerte bien visible signalant que l'abonnement est expiré.
///
/// L'utilisateur garde l'accès à ses données en lecture (le serveur refuse
/// les actions d'écriture), mais doit comprendre clairement ce qui se passe et
/// comment y remédier : message explicite et bouton de renouvellement.
class SubscriptionBanner extends StatelessWidget {
  /// N'affiche rien tant que l'abonnement est valide.
  final bool visible;

  /// Seuls les administrateurs peuvent renouveler, les autres voient le motif.
  final bool canManage;

  final EdgeInsetsGeometry margin;

  const SubscriptionBanner({
    required this.visible,
    this.canManage = false,
    this.margin = const EdgeInsets.only(bottom: 16),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();

    return Container(
      margin: margin,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.danger, Color(0xFF991B1B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.danger.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const Gap(12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Votre abonnement a expiré",
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    Gap(4),
                    Text(
                      "Vous pouvez consulter vos données, mais vous ne pouvez plus "
                      "enregistrer de ventes, de commandes ni d'autres opérations "
                      "tant que l'abonnement n'est pas renouvelé.",
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(14),
          if (canManage)
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton.icon(
                onPressed: () => Get.to(() => const ForfaitListPage()),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.danger,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                icon: const Icon(Icons.autorenew_rounded, size: 20),
                label: const Text("Renouveler mon abonnement"),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.support_agent_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  Gap(8),
                  Expanded(
                    child: Text(
                      "Contactez l'administrateur de votre entreprise pour le renouveler.",
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
