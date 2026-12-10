import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ateliya/data/models/stats/statistiques_boutique.dart';
import 'package:ateliya/views/controllers/home/statistique_page_vctl.dart';
import 'package:ateliya/views/static/home/sub_pages/stats/boutique/boutique_stats_sub_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Fake extends StatistiquePageVctl {
  @override
  void onReady() {}
}

Future<void> _fonts() async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(rootBundle.load(f));
    }
    await l.load();
  }
  await load('Geist', [
    'assets/fonts/geist/Geist-Regular.ttf',
    'assets/fonts/geist/Geist-Medium.ttf',
    'assets/fonts/geist/Geist-SemiBold.ttf',
    'assets/fonts/geist/Geist-Bold.ttf',
  ]);
  await load('PhosphorRegular', ['assets/fonts/phosphor/Phosphor-Regular.ttf']);
  await load('PhosphorBold', ['assets/fonts/phosphor/Phosphor-Bold.ttf']);
  await load('PhosphorFill', ['assets/fonts/phosphor/Phosphor-Fill.ttf']);
}

void main() {
  testWidgets('probe', (t) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _fonts();
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final key = GlobalKey();
    final ctl = _Fake()..seed(1, StatistiquesBoutique.fromJson(jsonDecode(File('test/fixtures/stats_boutique_mois.json').readAsStringSync())));
    await t.pumpWidget(RepaintBoundary(key: key, child: GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Geist'),
      home: Scaffold(body: SafeArea(child: BoutiqueStatsSubPage(ctl, periodIndex: 1))),
    )));
    await t.pump(const Duration(seconds: 2));
    await t.runAsync(() async {
      final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 1);
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('/private/tmp/claude-501/s/629619022980/scratchpad/probe.png').writeAsBytesSync(d!.buffer.asUint8List());
    });
  });
}
