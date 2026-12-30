import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ateliya/data/models/notification.dart';
import 'package:ateliya/firebase_options.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/models/data_response.dart';
import 'package:ateliya/views/static/mall_ya/alerte_commande_mall_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

/// Type de données (champ `data.type` du message FCM) qui déclenche l'alerte
/// sonore "commande Mall" : les commandes Mall passent trop souvent
/// inaperçues dans une notification classique.
const _typeCommandeMallUrgente = 'nouvelle_commande_mall';

abstract class NotificationService {
  static final _messaging = FirebaseMessaging.instance;
  static final _localNotifPlugin = FlutterLocalNotificationsPlugin();

  // v2 : un canal Android déjà créé garde pour toujours son réglage de son
  // d'origine, même si le code change ensuite. Les premières versions de ce
  // canal (pendant les tests) n'avaient pas de son explicite ; on change
  // d'identifiant pour forcer Android à recréer le canal avec les bons
  // réglages sur les téléphones qui avaient déjà l'ancienne version installée.
  static const _urgentChannelId = 'commande_mall_urgent_v2';
  static const _urgentChannelName = 'Commandes Mall urgentes';
  static const _urgentChannelDescription =
      'Alerte sonore pour chaque nouvelle commande du Mall, même écran verrouillé ou app fermée.';
  static final _urgentVibrationPattern = Int64List.fromList([
    0,
    800,
    400,
    800,
    400,
    800,
  ]);

  /// Empêche d'empiler plusieurs écrans d'alerte si plusieurs commandes
  /// arrivent coup sur coup.
  static bool _alerteOuverte = false;

  static Future<void> setup() async {
    await _initializeFirebaseNotification();
    await _initializeLocalNotif();
  }

  static Future<void> _initializeFirebaseNotification() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    var settings = await _messaging.requestPermission();

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (Platform.isIOS) {
        await _messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);
    }
    // Refus : ce n'est pas une erreur, l'app démarre normalement sans push.
  }

  static Future<void> showNotif(Notification notif, {String? type}) async {
    final urgent = type == _typeCommandeMallUrgente;

    var androidPlatformChannelSpecifics = urgent
        ? AndroidNotificationDetails(
            _urgentChannelId,
            _urgentChannelName,
            channelDescription: _urgentChannelDescription,
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.call,
            // Pas de `fullScreenIntent` : Google Play réserve cette permission
            // aux alarmes et aux appels. L'écran d'alerte s'ouvre à l'appui sur
            // la notification, ou directement si l'app est déjà ouverte.
            playSound: true,
            // Flux "sonnerie d'appel" : plus fiable que le flux "alarme"
            // (curseur de volume séparé, souvent ignoré par l'utilisateur).
            audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
            enableVibration: true,
            vibrationPattern: _urgentVibrationPattern,
            enableLights: true,
            ledColor: AppColors.secondary,
            color: AppColors.secondary,
          )
        : const AndroidNotificationDetails(
            'ateliya_channel',
            'Ateliya channel',
            importance: Importance.max,
            priority: Priority.high,
            color: AppColors.primary,
          );

    var iOSPlatformChannelSpecifics = const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      presentBanner: true,
    );

    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotifPlugin.show(
      notif.idOrRandom,
      notif.titre,
      notif.libelle,
      platformChannelSpecifics,
      payload: type == null
          ? null
          : jsonEncode({'type': type, 'titre': notif.titre, 'libelle': notif.libelle}),
    );
  }

  static Future<void> _initializeLocalNotif() async {
    var initializationSettingsAndroid =
        const AndroidInitializationSettings('@mipmap/ic_launcher_monochrome');

    var initializationSettingsIOS = const DarwinInitializationSettings();

    var initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    await _localNotifPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        _ouvrirAlerteSiPertinent(response.payload);
      },
    );

    if (Platform.isAndroid) {
      // Déclaré explicitement pour que le canal (et donc le choix de sonnerie
      // personnalisée par le marchand dans les réglages Android) existe dès
      // l'installation, sans attendre la première commande.
      await _localNotifPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            AndroidNotificationChannel(
              _urgentChannelId,
              _urgentChannelName,
              description: _urgentChannelDescription,
              importance: Importance.max,
              playSound: true,
              audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
              enableVibration: true,
              vibrationPattern: _urgentVibrationPattern,
              enableLights: true,
              ledColor: AppColors.secondary,
            ),
          );
    }
  }

  /// Si l'app a été lancée (démarrage à froid par appui sur la
  /// notification) à cause d'une commande Mall urgente, rouvre directement
  /// l'écran d'alerte. À appeler une fois l'accueil prêt (pas avant
  /// [setup], le `GetMaterialApp` n'existe pas encore à ce moment-là).
  static Future<void> checkAlerteAuLancement() async {
    final details = await _localNotifPlugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return;
    _ouvrirAlerteSiPertinent(details!.notificationResponse?.payload);
  }

  static void _ouvrirAlerteSiPertinent(String? payload) {
    if (payload == null || _alerteOuverte) return;
    Map<String, dynamic> data;
    try {
      data = jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (data['type'] != _typeCommandeMallUrgente) return;
    _alerteOuverte = true;
    Get.to(
      () => AlerteCommandeMallPage(
        titre: data['titre'] as String?,
        libelle: data['libelle'] as String?,
      ),
    )?.then((_) => _alerteOuverte = false);
  }

  static Future<void> onListen({
    void Function(
      RemoteMessage? message,
      Notification notif,
    )? handler,
  }) async {
    FirebaseMessaging.onMessage.listen(
      (message) {
        final notif = Notification.fromRemonteMessage(message);
        final type = message.data['type'] as String?;
        if (Platform.isAndroid) showNotif(notif, type: type);
        if (type == _typeCommandeMallUrgente) {
          _ouvrirAlerteSiPertinent(
            jsonEncode({'type': type, 'titre': notif.titre, 'libelle': notif.libelle}),
          );
        }
        if (handler != null) handler(message, notif);
      },
    );
  }

  /// Émet le nouveau token quand Firebase le renouvelle en cours d'utilisation.
  static Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  static Future<String?> getFcmToken() async {
    try {
      if (Platform.isIOS) {
        // Apple peut livrer le token quelques secondes après l'ouverture.
        var apnsToken = await _messaging.getAPNSToken();
        for (var i = 0; apnsToken == null && i < 5; i++) {
          await Future.delayed(const Duration(seconds: 1));
          apnsToken = await _messaging.getAPNSToken();
        }
        if (apnsToken == null) return null;
      }
      return await _messaging.getToken();
    } catch (e, st) {
      DataResponse.error(systemError: e, stackTrace: st);
      return null;
    }
  }
}

@pragma('vm:entry-point')
Future<void> onBackgroundMessage(RemoteMessage message) async {
  if (message.data.isNotEmpty) {
    var notif = Notification.fromRemonteMessage(message);
    NotificationService.showNotif(notif, type: message.data['type'] as String?);
  }
}
