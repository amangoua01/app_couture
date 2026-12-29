import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/api/mall_api.dart';
import 'package:ateliya/data/models/mall_modele_boutique.dart';
import 'package:ateliya/tools/extensions/future.dart';
import 'package:ateliya/tools/widgets/messages/c_choice_message_dialog.dart';
import 'package:ateliya/tools/widgets/messages/c_snackbar.dart';
import 'package:ateliya/views/static/mall_ya/mall_edition_modele_page.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MallDetailModelePage extends StatefulWidget {
  final MallModeleBoutique item;

  const MallDetailModelePage({super.key, required this.item});

  @override
  State<MallDetailModelePage> createState() => _MallDetailModelePageState();
}

class _MallDetailModelePageState extends State<MallDetailModelePage> {
  late MallModeleBoutique item = widget.item;
  bool isRefreshing = false;
  final _pageController = PageController();
  int _photoIndex = 0;

  /// Photo principale du modèle + photos supplémentaires ajoutées en
  /// édition : toutes doivent pouvoir être parcourues ici, pas seulement
  /// en édition.
  List<String> get _photos => [
        if (item.modele?.photo?.fullUrl != null) item.modele!.photo!.fullUrl!,
        ...item.images.map((i) => i.fullUrl).whereType<String>(),
      ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final confirm = await CChoiceMessageDialog.show(
      message: 'Voulez-vous vraiment supprimer ce modèle du mall ?',
      validText: 'Supprimer',
      cancelText: 'Annuler',
      secondaryColor: AppColors.danger,
    );
    if (confirm != true) return;
    final res = await MallApi().deleteModele(item.id).load();
    if (res.status) {
      CSnackbar.show(message: 'Modèle supprimé avec succès', isSuccess: true);
      Get.back(result: 'deleted');
    } else {
      CSnackbar.show(message: res.message);
    }
  }

  /// Après modification : recharge cet élément (prix, statut, badges...),
  /// sinon la page détail reste figée sur les anciennes valeurs tant qu'on
  /// ne quitte pas l'écran pour y revenir.
  Future<void> _modifier() async {
    final res = await Get.to(() => MallEditionModelePage(item: item));
    if (res != true || !mounted) return;
    setState(() => isRefreshing = true);
    final updated = await MallApi().getMyModeles().load();
    if (updated.status) {
      final match =
          updated.data!.where((m) => m.id == item.id).firstOrNull;
      if (match != null && mounted) {
        setState(() {
          item = match;
          _photoIndex = 0;
        });
        if (_pageController.hasClients) _pageController.jumpToPage(0);
      }
    }
    if (mounted) setState(() => isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final photos = _photos;
    final prix = double.tryParse(item.prix) ?? 0;
    final fmt = NumberFormat('#,###', 'fr_FR');
    final promo = item.activePromo;
    final nouveau = item.activeNouveau;
    final prixPromo =
        promo?.prixPromotion != null
            ? double.tryParse(promo!.prixPromotion!)
            : null;
    final prixNouv =
        nouveau?.prixNouveau != null
            ? double.tryParse(nouveau!.prixNouveau!)
            : null;
    final prixUnite =
        promo?.prixUnite != null ? double.tryParse(promo!.prixUnite!) : null;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            collapsedHeight: 80,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.primaryDark,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  photos.isEmpty
                      ? _photoPlaceholder()
                      : PageView.builder(
                          controller: _pageController,
                          itemCount: photos.length,
                          onPageChanged:
                              (i) => setState(() => _photoIndex = i),
                          itemBuilder:
                              (_, i) => Image.network(
                                photos[i],
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, __, ___) => _photoPlaceholder(),
                              ),
                        ),
                  // Voile haut : garde le bouton retour lisible sur toute photo.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                        colors: [Color(0x66000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                  if (photos.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          photos.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _photoIndex ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(
                                alpha: i == _photoIndex ? 1 : 0.5,
                              ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.modele?.libelle ?? '—',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const Gap(8),
                        // Badges
                        if (item.isNouveaute ||
                            item.isPromotion ||
                            item.isSurMesure == true)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Wrap(
                              spacing: 6,
                              children: [
                                if (item.isNouveaute)
                                  const _Badge(
                                    label: 'Nouveau',
                                    color: AppColors.primary,
                                  ),
                                if (item.isPromotion)
                                  const _Badge(
                                    label: 'Promo',
                                    color: AppColors.secondary,
                                  ),
                                if (item.isSurMesure == true)
                                  const _Badge(
                                    label: 'Sur mesure',
                                    color: AppColors.green,
                                  ),
                              ],
                            ),
                          ),
                        // Prix original barré seulement pour une promotion :
                        // pour une nouveauté, il n'y a pas de réduction à
                        // signaler, le barré n'aurait pas de sens.
                        if (prixPromo != null)
                          Text(
                            '${fmt.format(prix)} FCFA',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        // Prix promo
                        if (prixPromo != null) ...[
                          const Gap(2),
                          Text(
                            '${fmt.format(prixPromo)} FCFA',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.secondary,
                            ),
                          ),
                          if (prixUnite != null)
                            Text(
                              '${fmt.format(prixUnite)} FCFA / unité',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          if (promo?.dateFinPromotion != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.timer_outlined,
                                    size: 13,
                                    color: AppColors.secondary,
                                  ),
                                  const Gap(4),
                                  Text(
                                    'Fin : ${_formatDate(promo!.dateFinPromotion!)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ] else if (prixNouv != null) ...[
                          const Gap(2),
                          Text(
                            '${fmt.format(prixNouv)} FCFA',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ] else
                          Text(
                            '${fmt.format(prix)} FCFA',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.secondary,
                            ),
                          ),
                        if (item.boutique != null) ...[
                          const Gap(12),
                          const Divider(height: 1),
                          const Gap(12),
                          _InfoRow(
                            icon: Icons.storefront_rounded,
                            label: 'Boutique',
                            value: item.boutique!.libelle,
                          ),
                          if (item.boutique!.situation.isNotEmpty) ...[
                            const Gap(10),
                            _InfoRow(
                              icon: Icons.location_on_rounded,
                              label: 'Situation',
                              value: item.boutique!.situation,
                            ),
                          ],
                        ],
                        if (item.taille != null) ...[
                          const Gap(10),
                          _InfoRow(
                            icon: Icons.straighten_rounded,
                            label: 'Taille',
                            value: item.taille!,
                          ),
                        ],
                        if (item.quantite != null) ...[
                          const Gap(10),
                          _InfoRow(
                            icon: Icons.inventory_2_outlined,
                            label: 'Stock',
                            value:
                                item.quantite! > 0
                                    ? '${item.quantite} disponible${item.quantite! > 1 ? 's' : ''}'
                                    : 'Rupture de stock',
                            valueColor:
                                item.quantite! > 0 ? null : AppColors.danger,
                          ),
                        ],
                        const Gap(12),
                        const Divider(height: 1),
                        const Gap(12),
                        _InfoRow(
                          icon:
                              item.isActive
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                          label: 'Statut',
                          value: item.isActive ? 'Actif' : 'Inactif',
                          valueColor:
                              item.isActive
                                  ? const Color(0xFF0A7A5A)
                                  : AppColors.danger,
                        ),
                      ],
                    ),
                  ),
                  const Gap(24),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.edit_rounded,
                          label: 'Modifier',
                          color: AppColors.primary,
                          loading: isRefreshing,
                          onTap: isRefreshing ? null : _modifier,
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.delete_rounded,
                          label: 'Supprimer',
                          color: AppColors.danger,
                          onTap: isRefreshing ? null : _delete,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoPlaceholder() => Container(
    color: AppColors.scaffoldBg,
    child: const Center(
      child: Icon(
        Icons.checkroom_rounded,
        color: AppColors.primaryDark,
        size: 80,
      ),
    ),
  );
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

String _formatDate(String raw) {
  try {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(DateTime.parse(raw));
  } catch (_) {
    return raw;
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.primaryDark.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: AppColors.primaryDark),
        ),
        const Gap(10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.primaryDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool loading;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: onTap == null ? color.withValues(alpha: 0.5) : color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Icon(icon, color: Colors.white, size: 18),
            const Gap(8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
