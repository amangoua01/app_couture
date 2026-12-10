import 'dart:io';
import 'dart:ui' as ui;

import 'package:ateliya/tools/constants/app_icons.dart';
import 'package:ateliya/views/static/home/widgets/floating_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Dossier de sortie des captures brutes (variable STORE_OUT, sinon test/store/out).
String get storeOut =>
    Platform.environment['STORE_OUT'] ?? 'test/store/out';

Future<void> loadStoreFonts() async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(rootBundle.load(f));
    }
    await l.load();
  }

  await load('Geist', [
    'assets/fonts/geist/Geist-Light.ttf',
    'assets/fonts/geist/Geist-Regular.ttf',
    'assets/fonts/geist/Geist-Medium.ttf',
    'assets/fonts/geist/Geist-SemiBold.ttf',
    'assets/fonts/geist/Geist-Bold.ttf',
    'assets/fonts/geist/Geist-ExtraBold.ttf',
  ]);
  // Dans les tests, le texte sans famille explicite tombe sur 'Ahem' (des carrés) : on lui donne Geist.
  await load('Ahem', [
    'assets/fonts/geist/Geist-Regular.ttf',
    'assets/fonts/geist/Geist-Medium.ttf',
    'assets/fonts/geist/Geist-SemiBold.ttf',
    'assets/fonts/geist/Geist-Bold.ttf',
    'assets/fonts/geist/Geist-ExtraBold.ttf',
  ]);
  await load('GeistMono', ['assets/fonts/geist/GeistMono-Regular.ttf', 'assets/fonts/geist/GeistMono-Medium.ttf', 'assets/fonts/geist/GeistMono-Bold.ttf']);
  await load('PhosphorRegular', ['assets/fonts/phosphor/Phosphor-Regular.ttf']);
  await load('PhosphorBold', ['assets/fonts/phosphor/Phosphor-Bold.ttf']);
  await load('PhosphorFill', ['assets/fonts/phosphor/Phosphor-Fill.ttf']);
  // Icônes Material (Icons.xxx)
  final m = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  try {
    await m.load();
  } catch (_) {}
}

/// Rend [app] dans un écran de téléphone 430x932 points (x3 = 1290x2796)
/// et écrit le PNG dans [storeOut]/[name].png.
Future<void> shoot(WidgetTester t, String name, Widget app,
    {Duration settle = const Duration(seconds: 2), Future<void> Function()? afterSettle}) async {
  t.view.physicalSize = const Size(1290, 2796);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final key = GlobalKey();
  await t.pumpWidget(RepaintBoundary(key: key, child: app));
  await t.pump(settle);
  if (afterSettle != null) {
    await afterSettle();
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.pump(const Duration(seconds: 4));
  await t.pump(const Duration(milliseconds: 600));
  await t.runAsync(() async {
    final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 3);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory(storeOut).createSync(recursive: true);
    File('$storeOut/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
  });
}

// ---------------------------------------------------------------------------
// Habillage téléphone : barre d'état, barre d'onglets, thème.
// ---------------------------------------------------------------------------

const _navElements = [
  ElementNavigation(icone: AppIcons.house, iconeActive: AppIconsFill.house, libelle: 'Accueil'),
  ElementNavigation(icone: AppIcons.chartLineUp, iconeActive: AppIconsBold.chartLineUp, libelle: 'Stats'),
  ElementNavigation(icone: AppIcons.storefront, iconeActive: AppIconsFill.storefront, libelle: 'Boutique'),
  ElementNavigation(icone: AppIcons.listChecks, iconeActive: AppIconsBold.listChecks, libelle: 'Activités'),
  ElementNavigation(icone: AppIcons.gearSix, iconeActive: AppIconsFill.gearSix, libelle: 'Options'),
];

class _StatusBar extends StatelessWidget {
  final Color color;
  const _StatusBar(this.color);
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0, left: 0, right: 0, height: 54,
      child: Padding(
        padding: const EdgeInsets.only(left: 38, right: 30, top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('9:41', style: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w600, fontFamily: 'Geist', decoration: TextDecoration.none)),
            const Spacer(),
            Icon(Icons.signal_cellular_alt_rounded, color: color, size: 18),
            const SizedBox(width: 6),
            Icon(Icons.wifi_rounded, color: color, size: 18),
            const SizedBox(width: 6),
            Icon(Icons.battery_full_rounded, color: color, size: 24),
          ],
        ),
      ),
    );
  }
}

/// Enveloppe [page] dans une app GetX avec barre d'état et, si [navIndex] est
/// donné, la barre d'onglets flottante de l'app.
Widget phoneApp(Widget page, {int? navIndex, Color statusColor = Colors.white, bool nav = true, bool pushed = false}) {
  return GetMaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: 'Geist'),
    builder: (context, child) {
      final mq = MediaQuery.of(context);
      return MediaQuery(
        data: mq.copyWith(padding: const EdgeInsets.only(top: 54, bottom: 34), viewPadding: const EdgeInsets.only(top: 54, bottom: 34)),
        child: Stack(children: [child!, _StatusBar(statusColor)]),
      );
    },
    home: pushed ? _Pusher(page) : Scaffold(
      backgroundColor: const Color(0xFFEEF2F0),
      body: page,
      bottomNavigationBar: nav && navIndex != null
          ? FloatingNavBar(indexActif: navIndex, onChange: (_) {}, elements: _navElements)
          : null,
    ),
  );
}

/// Ouvre [page] par-dessus un écran vide, sans animation : la flèche de retour apparaît.
class _Pusher extends StatefulWidget {
  final Widget page;
  const _Pusher(this.page);
  @override
  State<_Pusher> createState() => _PusherState();
}

class _PusherState extends State<_Pusher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).push(PageRouteBuilder(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, __, ___) => widget.page,
      ));
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
