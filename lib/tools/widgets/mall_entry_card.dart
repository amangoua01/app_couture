import 'dart:async';

import 'package:ateliya/api/mall_api.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/constants/app_icons.dart';
import 'package:ateliya/tools/services/mall_service.dart';
import 'package:ateliya/views/static/mall_ya/mall_ya_home_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Point d'entrée visible vers la boutique en ligne (Mall Ya).
///
/// Dans les Options, il ouvre l'écran en grand : un aplat doré, impossible à
/// manquer. Sur l'accueil, la version [compact] tient sur une ligne sous le
/// solde. Dans les deux cas, voir ce bloc réveille le site en arrière-plan,
/// pour qu'il réponde vite quand on appuie.
class MallEntryCard extends StatefulWidget {
  final String? code;
  final bool compact;

  /// Tuile verticale, pour tenir à deux sur la même ligne.
  final bool tuile;
  const MallEntryCard({
    super.key,
    required this.code,
    this.compact = false,
    this.tuile = false,
  });

  @override
  State<MallEntryCard> createState() => _MallEntryCardState();
}

class _MallEntryCardState extends State<MallEntryCard> {
  // Partagé entre toutes les instances (accueil, Options...) : une seule
  // requête réseau derrière plusieurs affichages de la carte.
  static final ValueNotifier<int?> _pendingOrders = ValueNotifier<int?>(null);
  static DateTime? _lastFetch;

  @override
  void initState() {
    super.initState();
    MallService.warmUp(widget.code);
    _refreshPendingOrders();
  }

  void _refreshPendingOrders() {
    if (widget.code == null || widget.code!.isEmpty) return;
    final now = DateTime.now();
    if (_lastFetch != null &&
        now.difference(_lastFetch!) < const Duration(minutes: 2)) {
      return;
    }
    _lastFetch = now;
    unawaited(_fetchPendingOrders());
  }

  Future<void> _fetchPendingOrders() async {
    try {
      final res = await MallApi().getDashboardStats();
      if (res.status && res.data != null) {
        _pendingOrders.value = res.data!.pendingOrders;
      }
    } catch (_) {
      // Un badge en moins n'est pas une erreur à signaler.
    }
  }

  void _ouvrir() => Get.to(() => const MallYaHomePage());

  @override
  Widget build(BuildContext context) {
    if (widget.tuile) return _tuile();
    return widget.compact ? _compact() : _grand();
  }

  /// Pastille "N commandes à valider", posée sur l'icône de la boutique.
  Widget _badge(Widget icone) {
    return ValueListenableBuilder<int?>(
      valueListenable: _pendingOrders,
      builder: (context, count, _) {
        if (count == null || count <= 0) return icone;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            icone,
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _grand() {
    return Material(
      color: AppColors.secondary,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: _ouvrir,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
          child: Row(
            children: [
              _badge(
                const Icon(
                  AppIconsBold.storefront,
                  size: 34,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mall Ya · votre boutique en ligne',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Voir, partager et configurer votre vitrine',
                      style: TextStyle(fontSize: 12.5, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: const BoxDecoration(
                  color: AppColors.primaryDark,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  AppIconsBold.arrowRight,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tuile() {
    return InkWell(
      onTap: _ouvrir,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFDDE3DF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _badge(
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      AppIcons.storefront,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(
                  AppIcons.caretRight,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Boutique en ligne',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const Text(
              'Voir et partager',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compact() {
    return InkWell(
      onTap: _ouvrir,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFDDE3DF)),
        ),
        child: Row(
          children: [
            Container(width: 3, height: 34, color: AppColors.secondary),
            const SizedBox(width: 12),
            _badge(
              const Icon(
                AppIcons.storefront,
                size: 24,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Votre boutique en ligne',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    'Voir, partager, configurer · Mall Ya',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              AppIcons.caretRight,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
