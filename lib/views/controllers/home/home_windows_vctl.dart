import 'dart:async';

import 'package:ateliya/api/auth_api.dart';
import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/tools/extensions/types/string.dart';
import 'package:ateliya/tools/services/app_review_service.dart';
import 'package:ateliya/tools/services/notification_service.dart';
import 'package:ateliya/views/controllers/abstract/auth_view_controller.dart';
import 'package:ateliya/views/controllers/home/boutique_page_vctl.dart';
import 'package:ateliya/views/static/home/home_page/home_page.dart';
import 'package:ateliya/views/controllers/home/setup_guide_vctl.dart';
import 'package:get/get.dart';
import 'package:ateliya/views/static/home/sub_pages/setting_page.dart';
import 'package:ateliya/views/static/home/sub_pages/statistique_page.dart';
import 'package:ateliya/views/static/home/sub_pages/stats/page_boutique/boutique_page.dart';
import 'package:ateliya/views/static/home/sub_pages/transaction_page.dart';

class HomeWindowsVctl extends AuthViewController {
  int page = 0;
  final authApi = AuthApi();
  Timer? _notifTimer;
  EntiteEntreprise? _lastEntite;

  StreamSubscription? _entiteSubscription;
  StreamSubscription<String>? _tokenSubscription;

  final pages = const [
    HomePage(),
    StatistiquePage(),
    TransactionPage(),
    SettingPage(),
    BoutiquePage(),
  ];

  static const _pageBoutique = 4;

  /// Change d'onglet. L'onglet Boutique reste en mémoire : sans ce rafraîchissement il gardait l'état
  /// lu à son premier affichage (« Votre boutique est vide ») même après un article ajouté depuis l'accueil.
  void ouvrirPage(int index) {
    page = index;
    update();
    if (index == _pageBoutique && Get.isRegistered<BoutiquePageVctl>()) {
      Get.find<BoutiquePageVctl>().rafraichirSiPerime();
    }
    // De retour à l'accueil, le guide « Pour bien démarrer » relit son avancement (article ajouté ailleurs…).
    if (index == 0 && Get.isRegistered<SetupGuideVctl>()) {
      Get.find<SetupGuideVctl>().charger();
    }
  }

  void onEntiteChanged() {
    final current = getEntite().value;
    final last = _lastEntite;
    // Si le type change (boutique <-> succursale), reset à la page 0
    if (last != null && last.runtimeType != current.runtimeType) {
      page = 0;
      update();
    }
    _lastEntite = current;
  }

  void updateFcmToken() async {
    final fcmToken = await NotificationService.getFcmToken();
    if (fcmToken != null) {
      NotificationService.onListen();
      if (user.fcmToken != fcmToken) await _envoyerFcmToken(fcmToken);
    }
  }

  Future<void> _envoyerFcmToken(String fcmToken) async {
    await authApi.updateFcmToken(fcmToken: fcmToken, login: user.login.value);
  }

  @override
  void onReady() {
    _lastEntite = getEntite().value;
    // Écouter les changements d'entité
    _entiteSubscription = getEntite().listen((_) => onEntiteChanged());
    _tokenSubscription = NotificationService.onTokenRefresh.listen(
      _envoyerFcmToken,
      onError: (_) {},
    );
    updateFcmToken();
    // Rafraîchir le compteur de notifications toutes les 2 minutes
    _notifTimer = Timer.periodic(const Duration(minutes: 2), (timer) {
      loadUnreadCount();
    });
    AppReviewService.checkForUpdate();
    // L'accueil est prêt (navigateur GetX disponible) : si on a été ouvert à
    // froid pour une commande Mall urgente, l'alerte peut s'afficher.
    NotificationService.checkAlerteAuLancement();
    super.onReady();
  }

  @override
  void onClose() {
    _entiteSubscription?.cancel();
    _tokenSubscription?.cancel();
    _notifTimer?.cancel();
    super.onClose();
  }
}
