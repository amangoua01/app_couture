import 'package:ateliya/data/models/abstract/entite_entreprise.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/transaction_response.dart';
import 'package:ateliya/data/models/type_user.dart';
import 'package:ateliya/data/models/user.dart';
import 'package:ateliya/tools/constants/cache_key.dart';
import 'package:ateliya/views/controllers/home/transaction_page_vctl.dart';
import 'package:ateliya/views/static/home/sub_pages/transaction_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'store_harness.dart';

class _Ctl extends TransactionPageVctl {
  @override
  void onReady() {}
  @override
  Future<void> loadUnreadCount() async {}
}

TransactionItem _t(int id, String type, String desc, double m, bool rev, String h, String ref, String? pay) => TransactionItem(
      id: id, type: type, description: desc, montant: m,
      montantFormate: '${rev ? '+' : '-'} ${m.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ')} F',
      isRevenu: rev, heure: h, date: '2026-12-08', reference: ref, moyenPaiement: pay,
    );

void main() {
  testWidgets('activites', (t) async {
    await loadStoreFonts();
    await initializeDateFormatting('fr');
    Get.put<User>(User(id: 1, nom: 'Koné', prenoms: 'Aminata', type: TypeUser(id: 1, code: 'SADM')), permanent: true);
    Get.put<Rx<EntiteEntreprise>>(Rx<EntiteEntreprise>(Boutique(id: 66, libelle: 'Boutique Cocody')), tag: CacheKey.entite.name, permanent: true);
    final ctl = _Ctl()
      ..data = TransactionResponse(
        summary: TransactionSummary(revenus: 312000, depenses: 48000, total: 264000, currency: 'F'),
        transactions: [
          _t(1, 'Vente', 'Vente VNT-2026-0142 · Traoré Awa', 45000, true, '16:42', 'VNT-0142', 'Wave'),
          _t(2, 'Réservation', 'Acompte robe wax · Diallo Mariam', 28000, true, '15:10', 'RES-0048', 'Orange Money'),
          _t(3, 'Dépense', 'Achat de tissu wax', 36000, false, '13:25', 'DEP-0311', null),
          _t(4, 'Vente', 'Vente VNT-2026-0141 · Coulibaly Fatou', 72000, true, '11:58', 'VNT-0141', 'Espèces'),
          _t(5, 'Facture', 'Solde ensemble pagne · Bamba Salimata', 85000, true, '10:30', 'FAC-0207', 'MTN MoMo'),
          _t(6, 'Dépense', 'Transport livraison', 12000, false, '09:45', 'DEP-0310', null),
          _t(7, 'Vente', 'Vente VNT-2026-0140 · Ouattara Kadi', 82000, true, '09:12', 'VNT-0140', 'Wave'),
        ],
      );
    ctl.isLoading = false;
    Get.put<TransactionPageVctl>(ctl);
    await shoot(t, 'activites', phoneApp(const TransactionPage(), navIndex: 3));
  });
}
