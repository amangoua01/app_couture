import 'package:ateliya/data/models/mall_modele_boutique.dart';
import 'package:ateliya/views/controllers/mall_ya/mall_lot_vctl.dart';
import 'package:ateliya/views/static/mall_ya/mall_lot_page.dart';
import 'package:flutter/material.dart';

/// Créer des offres promotionnelles (même écran que la version web).
class MallLotPromotionsPage extends StatelessWidget {
  final List<MallModeleBoutique> modeles;
  const MallLotPromotionsPage({super.key, required this.modeles});

  @override
  Widget build(BuildContext context) =>
      MallLotPage(mode: LotMode.promotion, modeles: modeles);
}
