import 'package:ateliya/tools/widgets/empty_page.dart';
import 'package:ateliya/tools/widgets/mall_header.dart';
import 'package:ateliya/tools/widgets/pill_tabs.dart';
import 'package:ateliya/tools/widgets/swipe_tabs.dart';
import 'package:ateliya/data/models/mall_dashboard_stats.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/constants/env.dart';
import 'package:ateliya/views/controllers/mall_ya/mall_commandes_recues_vctl.dart';
import 'package:ateliya/views/static/mall_ya/mall_detail_commande_page.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MallCommandesRecuesPage extends StatelessWidget {
  const MallCommandesRecuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: MallCommandesRecuesVctl(),
      builder: (ctl) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          body: SwipeTabs<String?>(
            soft: true,
            values: [for (final e in MallCommandesRecuesVctl.statuts) e.$1],
            selection: ctl.selectedStatut,
            onChanged: ctl.setFiltre,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                MallHeader(
                  title: 'Commandes reçues',
                  subtitle: 'Toutes les commandes de votre boutique',
                  pillIcon: Icons.move_to_inbox_rounded,
                  pillText: '${ctl.commandes.length}',
                ),
                SliverToBoxAdapter(
                  child: PillTabs(
                    margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    index: MallCommandesRecuesVctl.statuts.indexWhere(
                      (e) => e.$1 == ctl.selectedStatut,
                    ),
                    onChanged:
                        (i) => ctl.setFiltre(
                          MallCommandesRecuesVctl.statuts[i].$1,
                        ),
                    tabs: [
                      for (final e in MallCommandesRecuesVctl.statuts)
                        PillTab(e.$2),
                    ],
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
    final lignes = order.lignes;
    final visibles = lignes.take(3).toList();
    final reste = lignes.length - visibles.length;
    final nbArticles = lignes.fold<int>(0, (t, l) => t + l.quantite);
    final boutiques =
        lignes
            .map((l) => l.boutiqueLibelle)
            .where((b) => b.isNotEmpty)
            .toSet()
            .toList();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête : acheteur, date, numéro + statut
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.entrepriseLibelle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            color: AppColors.textDark,
                          ),
                        ),
                        const Gap(3),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const Gap(3),
                            Text(
                              _formattedDate,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statusLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: _statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              if (visibles.isNotEmpty) ...[
                const Gap(12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < visibles.length; i++) ...[
                        if (i > 0) const Gap(8),
                        _LignePreview(ligne: visibles[i], fmt: fmt),
                      ],
                      if (reste > 0) ...[
                        const Gap(8),
                        Text(
                          '+ $reste autre${reste > 1 ? 's' : ''} article${reste > 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const Gap(12),
              // Pied : résumé + total
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        if (nbArticles > 0)
                          _Meta(
                            Icons.checkroom_rounded,
                            '$nbArticles article${nbArticles > 1 ? 's' : ''}',
                          ),
                        if (boutiques.isNotEmpty)
                          _Meta(Icons.storefront_rounded, boutiques.first),
                        if (order.entrepriseNumero.isNotEmpty)
                          _Meta(Icons.phone_outlined, order.entrepriseNumero),
                      ],
                    ),
                  ),
                  const Gap(8),
                  Text(
                    '${fmt.format(amount)} F',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Meta(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: AppColors.secondary),
      const Gap(4),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
        ),
      ),
    ],
  );
}

class _LignePreview extends StatelessWidget {
  final MallLigneCommande ligne;
  final NumberFormat fmt;
  const _LignePreview({required this.ligne, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final url =
        ligne.photoUrl != null ? Env.fullImageUrl(ligne.photoUrl!) : null;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 38,
            height: 38,
            child:
                url != null
                    ? Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _MiniThumb(),
                    )
                    : const _MiniThumb(),
          ),
        ),
        const Gap(10),
        Expanded(
          child: Text(
            ligne.modeleLibelle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ),
        const Gap(8),
        Text(
          '×${ligne.quantite}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const Gap(10),
        Text(
          '${fmt.format(ligne.total)} F',
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _MiniThumb extends StatelessWidget {
  const _MiniThumb();
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    child: const Icon(
      Icons.checkroom_rounded,
      size: 18,
      color: AppColors.primary,
    ),
  );
}
