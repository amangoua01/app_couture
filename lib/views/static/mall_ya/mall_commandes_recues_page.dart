import 'package:ateliya/tools/widgets/empty_page.dart';
import 'package:ateliya/tools/widgets/mall_header.dart';
import 'package:ateliya/data/models/mall_dashboard_stats.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/views/controllers/mall_ya/mall_commandes_recues_vctl.dart';
import 'package:ateliya/views/static/mall_ya/mall_detail_commande_page.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MallCommandesRecuesPage extends StatelessWidget {
  const MallCommandesRecuesPage({super.key});

  Color _statutColor(String? statut) {
    switch (statut) {
      case 'EN_ATTENTE':
        return const Color(0xFFB8860B);
      case 'VALIDEE':
        return const Color(0xFF0A7A5A);
      case 'LIVREE':
        return AppColors.primary;
      case 'ANNULEE':
        return AppColors.danger;
      default:
        return AppColors.primaryDark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: MallCommandesRecuesVctl(),
      builder: (ctl) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              MallHeader(
                title: 'Commandes reçues',
                subtitle: 'Toutes les commandes de votre boutique',
                pillIcon: Icons.move_to_inbox_rounded,
                pillText:
                    '${ctl.commandes.length} commande${ctl.commandes.length > 1 ? 's' : ''}',
              ),
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children:
                        MallCommandesRecuesVctl.statuts.map((s) {
                          final (value, label) = s;
                          final isSelected = ctl.selectedStatut == value;
                          final color = _statutColor(value);
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => ctl.setFiltre(value),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeInOut,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      isSelected ? color : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedDefaultTextStyle(
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            isSelected
                                                ? Colors.white
                                                : Colors.grey.shade500,
                                      ),
                                      child: Text(
                                        label,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ),
              ),
              ctl.commandes.isEmpty
                  ? const SliverFillRemaining(
                    child: EmptyPage(
                      icon: Icons.move_to_inbox_rounded,
                      title: 'Aucune commande reçue',
                      subtitle:
                          'Les commandes passées sur votre boutique arriveront ici.',
                    ),
                  )
                  : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _CommandeTile(
                          order: ctl.commandes[index],
                          onTap: () {
                            final order = ctl.commandes[index];
                            Get.to(
                              () => MallDetailCommandePage(
                                order: order,
                                onValider: () {
                                  Get.back();
                                  ctl.validerCommande(order.id);
                                },
                                onInvalider: () {
                                  Get.back();
                                  ctl.invaliderCommande(order.id);
                                },
                              ),
                            );
                          },
                        ),
                        childCount: ctl.commandes.length,
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _CommandeTile extends StatelessWidget {
  final MallRecentOrder order;
  final VoidCallback? onTap;
  const _CommandeTile({required this.order, this.onTap});

  Color get _statusColor {
    switch (order.statut) {
      case 'EN_ATTENTE':
        return const Color(0xFFB8860B);
      case 'VALIDEE':
        return const Color(0xFF0A7A5A);
      case 'LIVREE':
        return AppColors.primary;
      case 'ANNULEE':
        return AppColors.danger;
      default:
        return AppColors.textMuted;
    }
  }

  String get _statusLabel {
    switch (order.statut) {
      case 'EN_ATTENTE':
        return 'En attente';
      case 'VALIDEE':
        return 'Validée';
      case 'LIVREE':
        return 'Livrée';
      case 'ANNULEE':
        return 'Annulée';
      default:
        return order.statut;
    }
  }

  String get _formattedDate {
    try {
      final dt = DateTime.parse(order.dateCommande);
      return DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(dt);
    } catch (_) {
      return order.dateCommande;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'fr_FR');
    final amount = int.tryParse(order.montantTotal) ?? 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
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
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.shopping_bag_rounded,
                color: _statusColor,
                size: 22,
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.entrepriseLibelle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const Gap(3),
                  Text(
                    _formattedDate,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const Gap(3),
                  Text(
                    'Commande #${order.id}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${fmt.format(amount)} F',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.primaryDark,
                  ),
                ),
                const Gap(6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
