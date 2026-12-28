import 'package:ateliya/services/sync_service.dart';
import 'package:ateliya/tools/constants/env.dart';
import 'package:ateliya/tools/services/deep_link_service.dart';
import 'package:ateliya/tools/services/notification_service.dart';
import 'package:ateliya/tools/services/printer_connection_service.dart';
import 'package:ateliya/tools/widgets/keyboard_dismisser.dart';
import 'package:ateliya/tools/widgets/themes/app_theme.dart';
import 'package:ateliya/views/static/starting/splash_screen_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() async {
  try {
    SentryWidgetsFlutterBinding.ensureInitialized();
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Or adjust based on theme
      systemNavigationBarIconBrightness: Brightness.dark,
    ));

    await NotificationService.setup().timeout(
      const Duration(seconds: 6),
      onTimeout: () {
        if (kDebugMode) print("NotificationService.setup timed out");
      },
    );
  } catch (e) {
    if (kDebugMode) print("Error initializing notifications: $e");
  }

  // Séparé des notifications : leur échec ne doit pas empêcher ces services.
  try {
    DeepLinkService.init();
    SyncService().initNetworkListener();

    // Service de surveillance de connexion imprimante (vit pendant toute l'app)
    Get.put(PrinterConnectionService());
  } catch (e) {
    if (kDebugMode) print("Error initializing services: $e");
  }

  void startApp() {
    runApp(
      GetMaterialApp(
        defaultTransition: Transition.cupertino,
        title: Env.appName,
        theme: AppTheme.light,
        locale: const Locale("fr", "FR"),
        fallbackLocale: const Locale('en', 'US'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('fr', 'FR'),
          Locale('en', 'US'),
        ],
        builder: (context, child) {
          final easyLoading = EasyLoading.init();
          return KeyboardDismisser(child: easyLoading(context, child));
        },
        debugShowCheckedModeBanner: false,
        home: const SplashScreenPage(),
      ),
    );
  }

  try {
    await SentryFlutter.init(
      (options) {
        options.dsn = Env.sentryDNS;
        options.sendDefaultPii = true;
        // Set tracesSampleRate to 1.0 to capture 100% of transactions for tracing.
        // We recommend adjusting this value in production.
        options.tracesSampleRate = 1.0;
        // The sampling rate for profiling is relative to tracesSampleRate
        // Setting to 1.0 will profile 100% of sampled transactions:
        options.profilesSampleRate = 1.0;
        options.replay.sessionSampleRate = 0.5;
        options.replay.onErrorSampleRate = 1.0;
      },
      appRunner: startApp,
    ).timeout(const Duration(seconds: 5));
  } catch (e) {
    if (kDebugMode) print("Sentry init error or timeout, starting app directly: $e");
    startApp();
  }
}
