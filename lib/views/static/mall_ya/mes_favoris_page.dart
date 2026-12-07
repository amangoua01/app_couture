import 'package:ateliya/tools/widgets/empty_page.dart';
import 'package:ateliya/tools/widgets/mall_header.dart';
import 'package:ateliya/data/models/mall_favori.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/views/controllers/mall_ya/mes_favoris_vctl.dart';
import 'package:ateliya/views/static/mall_ya/favori_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MesFavorisPage extends StatelessWidget {
  const MesFavorisPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: MesFavorisVctl(),
      builder: (ctl) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          body: CustomScrollView(
            slivers: [
              MallHeader(
                title: 'Mes favoris',
                subtitle: 'Vos modèles préférés en un coup d\'œil',
                pillIcon: Icons.favorite_rounded,
                pillText:
                    '${ctl.favoris.length} favori${ctl.favoris.length > 1 ? 's' : ''}',
              ),
              ctl.favoris.isEmpty
                  ? const SliverFillRemaining(
                    child: EmptyPage(
                      icon: Icons.favorite_border_rounded,
                      title: 'Aucun favori',
                      subtitle:
                          'Les modèles que vous aimez sur le Mall apparaîtront ici.',
                    ),
                  )
                  : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _FavoriTile(
                            item: ctl.favoris[i],
                            onTap:
                                () => Get.to(
                                  () =>
                                      FavoriDetailPage(favori: ctl.favoris[i]),
                                ),
                          ),
                        ),
                        childCount: ctl.favoris.length,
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

class _FavoriTile extends StatelessWidget {
  final MallFavori item;
  final VoidCallback onTap;
  const _FavoriTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final mb = item.modeleBoutique;
    final photoUrl = mb?.modele?.photo?.fullUrl;
    final prix = double.tryParse(mb?.prix ?? '0') ?? 0;
    final fmt = NumberFormat('#,###', 'fr_FR');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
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
                  photoUrl != null
                      ? Image.network(
                        photoUrl,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      )
                      : Container(
                        width: 64,
                        height: 64,
                        color: AppColors.scaffoldBg,
                        child: const Icon(
                          Icons.checkroom_rounded,
                          color: AppColors.primaryDark,
                          size: 28,
                        ),
                      ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mb?.modele?.libelle ?? '—',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  if (mb?.boutique != null) ...[
                    const Gap(2),
                    Text(
                      mb!.boutique!.libelle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    if (mb.boutique!.situation.isNotEmpty)
                      Text(
                        mb.boutique!.situation,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                  const Gap(4),
                  Text(
                    '${fmt.format(prix)} FCFA',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
