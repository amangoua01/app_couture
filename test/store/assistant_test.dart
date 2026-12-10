import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/data/models/assistant/assistant_balance.dart';
import 'package:ateliya/data/models/assistant/assistant_message.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/type_user.dart';
import 'package:ateliya/data/models/user.dart';
import 'package:ateliya/tools/constants/cache_key.dart';
import 'package:ateliya/views/controllers/assistant/assistant_chat_page_vctl.dart';
import 'package:ateliya/views/static/assistant/assistant_chat_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'store_harness.dart';

class _Ctl extends AssistantChatPageVctl {
  @override
  void onReady() {}
  @override
  Future<void> loadBalance() async {}
}

void main() {
  testWidgets('assistant', (t) async {
    await loadStoreFonts();
    Get.put<User>(User(id: 1, nom: 'Koné', prenoms: 'Aminata', type: TypeUser(id: 1, code: 'SADM')), permanent: true);
    Get.put<Rx<EntiteEntreprise>>(Rx<EntiteEntreprise>(Boutique(id: 66, libelle: 'Boutique Cocody')), tag: CacheKey.entite.name, permanent: true);
    final ctl = _Ctl();
    ctl.balance = const AssistantBalance(soldeForfait: 1800, soldePacks: 700, soldeTotal: 2500, quotaMensuel: 3000, coutParMessage: 10);
    ctl.balanceLoaded = true;
    ctl.messages.addAll(const [
      AssistantMessage(fromUser: true, contenu: "Quel est mon chiffre d'affaires ce mois-ci ?"),
      AssistantMessage(
        fromUser: false,
        contenu:
            "Ce mois-ci, votre chiffre d'affaires est de **1 341 000 FCFA**, soit **+68 %** par rapport à la première quinzaine.\n\n"
            "- Réservations : 604 000 FCFA\n- Ventes en boutique : 470 000 FCFA\n- Factures : 267 000 FCFA\n\n"
            "Vos dépenses s'élèvent à 295 000 FCFA, ce qui laisse **1 046 000 FCFA** de recettes nettes.",
        outils: ['get_activity_summary'],
      ),
      AssistantMessage(fromUser: true, contenu: "Quels articles sont presque en rupture de stock ?"),
      AssistantMessage(
        fromUser: false,
        contenu:
            "Trois articles passent sous le seuil d'alerte :\n\n"
            "- **Boubou brodé femme** : 4 pièces\n- **Chemise bazin riche** : 6 pièces\n- **Jupe longue wax** : 5 pièces\n\n"
            "Je peux préparer un ravitaillement si vous le souhaitez.",
        outils: ['get_stock_status'],
      ),
    ]);
    Get.put<AssistantChatPageVctl>(ctl);
    await shoot(t, 'assistant', phoneApp(const AssistantChatPage(), pushed: true));
  });
}
