import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/constants/app_icons.dart';
import 'package:ateliya/tools/services/mall_service.dart';
import 'package:ateliya/views/controllers/mall_ya/mall_ya_home_vctl.dart';
import 'package:ateliya/views/static/home/home_page/enterprise_webview_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Espace Mall Ya : la vitrine en ligne de l'entreprise en tête (voir,
/// partager, copier le lien), puis tout ce qui la configure, regroupé par
/// thème. La vitrine n'est chargée que si on appuie sur « Voir ».
class MallYaHomePage extends StatelessWidget {
  const MallYaHomePage({super.key});

  // Ordre d'affichage des entrées du contrôleur, par groupe.
  static const _maBoutique = [
    'Tableau de bord',
    'Modèles boutique',
    'Couvertures',
    'Statut boutique',
    'Paramètres boutique',
  ];
  static const _commandes = [
    'Commandes reçues',
    'Mes commandes',
    'Mes favoris',
    'Mes adresses',
  ];

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: MallYaHomeVctl(),
      builder: (ctl) {
        // Le site se réveille pendant que l'utilisateur lit cet écran.
        MallService.warmUp(ctl.code);

        List<MallYaMenuItem> items(List<String> labels) => [
          for (final l in labels) ...ctl.menuItems.where((i) => i.label == l),
        ];

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          appBar: AppBar(title: const Text('Mall Ya')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            children: [
              _CarteVitrine(ctl: ctl),
              const SizedBox(height: 22),
              _Titre('Ma boutique'),
              _Grille(items: items(_maBoutique)),
              const SizedBox(height: 22),
              _Titre('Commandes et achats'),
              _Liste(items: items(_commandes)),
            ],
          ),
        );
      },
    );
  }
}

/// Bloc principal compact : adresse de la vitrine (avec copie rapide) puis
/// le geste principal « Voir » et le partage côte à côte.
class _CarteVitrine extends StatelessWidget {
  final MallYaHomeVctl ctl;
  const _CarteVitrine({required this.ctl});

  @override
  Widget build(BuildContext context) {
    final code = ctl.code;
    final configure = code != null && code.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  AppIconsBold.globe,
                  size: 18,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Votre boutique en ligne',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Visible par tous les acheteurs',
                      style: TextStyle(fontSize: 11.5, color: Colors.white60),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.link_rounded, size: 16, color: Colors.white54),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    configure
                        ? MallService.urlOf(
                          code,
                        ).toString().replaceFirst('https://', '')
                        : "Code marchand manquant : vitrine non configurée.",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: configure ? 'GeistMono' : null,
                      fontSize: 11.5,
                      color: Colors.white70,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: configure ? ctl.copierLien : null,
                  tooltip: 'Copier le lien',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    AppIcons.copy,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: FilledButton.icon(
                    onPressed: configure ? () => ouvrirVitrine(code) : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.white24,
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('Voir ma boutique'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: configure ? ctl.shareBoutique : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    textStyle: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(AppIcons.shareNetwork, size: 17),
                  label: const Text('Partager'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Titre extends StatelessWidget {
  final String titre;
  const _Titre(this.titre);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 10),
    child: Text(
      titre.toUpperCase(),
      style: const TextStyle(
        fontSize: 10.5,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
      ),
    ),
  );
}

/// Pastille d'icône teintée (vert pour l'activité, doré pour les achats).
class _Pastille extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _Pastille(this.icon, this.color);

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Icon(icon, size: 22, color: color),
  );
}

/// Grille 2 colonnes pour les outils de la boutique : plus lisible et plus
/// compact qu'une longue liste.
class _Grille extends StatelessWidget {
  final List<MallYaMenuItem> items;
  const _Grille({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (_, c) {
        const gap = 10.0;
        final w = (c.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < items.length; i++)
              SizedBox(
                // Le dernier élément d'une série impaire occupe toute la largeur.
                width:
                    (i == items.length - 1 && items.length.isOdd)
                        ? c.maxWidth
                        : w,
                child: Builder(
                  builder: (_) {
                    final it = items[i];
                    final large = i == items.length - 1 && items.length.isOdd;
                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        onTap: it.onTap,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFDDE3DF)),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child:
                              large
                                  ? Row(
                                    children: [
                                      _Pastille(it.icon, AppColors.primary),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              it.label,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textDark,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              it.subtitle,
                                              style: const TextStyle(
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
                                  )
                                  : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _Pastille(it.icon, AppColors.primary),
                                      const SizedBox(height: 12),
                                      Text(
                                        it.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        it.subtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          height: 1.25,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Liste extends StatelessWidget {
  final List<MallYaMenuItem> items;
  const _Liste({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDDE3DF)),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 72, color: Color(0xFFDDE3DF)),
            InkWell(
              onTap: items[i].onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    _Pastille(items[i].icon, AppColors.secondary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].label,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].subtitle,
                            style: const TextStyle(
                              fontSize: 12.5,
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
            ),
          ],
        ],
      ),
    );
  }
}
