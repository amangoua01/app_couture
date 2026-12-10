import 'package:ateliya/tools/widgets/emploi_entry_card.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/constants/entite_entreprise_type.dart';
import 'package:ateliya/tools/constants/type_user_enum.dart';
import 'package:ateliya/tools/extensions/ternary_fn.dart';
import 'package:ateliya/tools/widgets/main_app_bar.dart';
import 'package:ateliya/tools/widgets/placeholder_widget.dart';
import 'package:ateliya/tools/widgets/setup_guide_card.dart';
import 'package:ateliya/tools/widgets/subscription_banner.dart';
import 'package:ateliya/views/controllers/home/home_page_vctl.dart';
import 'package:ateliya/views/static/assistant/widgets/assistant_entry_card.dart';
import 'package:ateliya/views/static/home/home_page/annexe/activite_part.dart';
import 'package:ateliya/views/static/home/home_page/annexe/caisse_wallet_card_state.dart';
import 'package:ateliya/views/static/home/home_page/annexe/vente_button.dart';
import 'package:ateliya/views/static/home/home_page/widgets/travaux_stats.dart';
import 'package:ateliya/views/static/home/widgets/no_entite_selected_view.dart';
import 'package:ateliya/views/static/home/widgets/parcours_demarrage_widget.dart';
import 'package:ateliya/tools/widgets/mall_entry_card.dart';
import 'package:ateliya/tools/widgets/top_loading_bar.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: HomePageVctl(),
      builder: (ctl) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          appBar: MainAppBar(
            notifCount: ctl.nbUnreadNotifs,
            onSelectionChanged: () {
              ctl.loadData();
              ctl.update();
            },
            onNotifRefresh: () => ctl.loadUnreadCount(),
          ),
          floatingActionButton: VenteButton(ctl: ctl),
          body: PlaceholderWidget(
            condition: ctl.getEntite().value.isNotEmpty,
            placeholder: ternaryFn(
              condition: ctl.user.isAdmin,
              ifTrue: ParcoursDemarrageWidget(ctl),
              ifFalse: const NoEntiteSelectedView(),
            ),
            child: Stack(
              children: [
                RefreshIndicator(
                  onRefresh: ctl.loadData,
                  child: ListView(
                    controller: ctl.scrollCtl,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(12),
                    children: [
                      SubscriptionBanner(
                        visible: ctl.presentSubscription,
                        canManage: ctl.user.isAdmin,
                      ),
                      Visibility(
                        visible: ctl.user.type?.code != TypeUserEnum.ac.code,
                        child: CaisseWalletCard(
                          ctl: ctl,
                          obscureBalance: ctl.obscureBalance,
                          onToggleObscure: ctl.toggleObscureBalance,
                        ),
                      ),
                      if (ctl.user.isAdmin) ...[
                        const Gap(12),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Expanded(child: AssistantEntryCard(tuile: true)),
                              const Gap(12),
                              Expanded(
                                child: MallEntryCard(
                                  code: ctl.user.entreprise?.codeMarchand,
                                  tuile: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const EmploiEntryCard(),
                        SetupGuideCard(home: ctl),
                      ],
                      const Gap(24),
                      Visibility(
                        visible:
                            ctl.getEntite().value.type ==
                            EntiteEntrepriseType.succursale,
                        child: Column(
                          children: [
                            TravauxStats(
                              enCours:
                                  ctl.travauxEnCours ??
                                  ctl.data.commandes
                                      .where((e) => !e.estTerminee)
                                      .length,
                              terminees:
                                  ctl.travauxTerminees ??
                                  ctl.data.commandes
                                      .where((e) => e.estTerminee)
                                      .length,
                            ),
                            const Gap(24),
                          ],
                        ),
                      ),
                      ActivitePart(ctl: ctl),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: TopLoadingBar(visible: ctl.isRefreshing),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
