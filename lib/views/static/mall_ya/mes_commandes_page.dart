import 'package:ateliya/tools/widgets/mall_header.dart';
import 'package:ateliya/data/models/mall_dashboard_stats.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/constants/env.dart';
import 'package:ateliya/tools/widgets/empty_page.dart';
import 'package:ateliya/views/controllers/mall_ya/mes_commandes_vctl.dart';
import 'package:ateliya/views/static/mall_ya/mall_detail_commande_page.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class MesCommandesPage extends StatelessWidget {
  const MesCommandesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: MesCommandesVctl(),
      builder: (ctl) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              MallHeader(
                title: 'Mes commandes',
                subtitle: 'Historique de vos achats sur le Mall.',
                pillIcon: Icons.shopping_bag_rounded,
                pillText:
                    '${ctl.commandes.length} commande${ctl.commandes.length > 1 ? 's' : ''}',
              ),
              if (ctl.loading)
                const SliverFillRemaining(child: _CommandesSkeleton())
              else if (ctl.commandes.isEmpty)
                const SliverFillRemaining(
                  child: EmptyPage(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Aucune commande',
                    subtitle: 'Vous n\'avez pas encore passé de commande.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap:
                              () => Get.to(
                                () => MallDetailCommandePage(
                                  order: ctl.commandes[i],
                                  showActions: false,
                                ),
                              ),
                          child: _CommandeTile(order: ctl.commandes[i]),
                        ),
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
  const _CommandeTile({required this.order});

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

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'fr_FR');
    final amount = int.tryParse(order.montantTotal) ?? 0;
    final logoUrl =
        order.entrepriseLogo != null
            ? Env.fullImageUrl(order.entrepriseLogo!)
            : null;

    return Container(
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
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child:
                logoUrl != null
                    ? Image.network(
                      logoUrl,
                      width: 46,
                      height: 46,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _logoPlaceholder(),
                    )
                    : _logoPlaceholder(),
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
                  _formatDate(order.dateCommande),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
                const Gap(3),
                Text(
                  '${order.lignes.length} article${order.lignes.length > 1 ? 's' : ''}',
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
    );
  }

  Widget _logoPlaceholder() => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: const Color(0xFFB8860B).withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Icon(
      Icons.storefront_rounded,
      color: Color(0xFFB8860B),
      size: 22,
    ),
  );

  String _formatDate(String raw) {
    try {
      return DateFormat(
        'dd/MM/yyyy HH:mm',
        'fr_FR',
      ).format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }
}

class _CommandesSkeleton extends StatelessWidget {
  const _CommandesSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: 6,
        itemBuilder:
            (_, __) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
      ),
    );
  }
}
