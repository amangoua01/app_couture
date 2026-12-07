import 'package:ateliya/data/models/mall_modele_boutique.dart';
import 'package:ateliya/views/controllers/mall_ya/mall_lot_vctl.dart';
import 'package:ateliya/views/static/mall_ya/mall_lot_page.dart';
import 'package:flutter/material.dart';

/// Déclarer des nouveautés (même écran que la version web).
class MallLotNouveautesPage extends StatelessWidget {
  final List<MallModeleBoutique> modeles;
  const MallLotNouveautesPage({super.key, required this.modeles});

  @override
  Widget build(BuildContext context) =>
      MallLotPage(mode: LotMode.nouveaute, modeles: modeles);
}
