import 'package:ateliya/data/models/fichier_server.dart';
import 'package:ateliya/data/models/paiement_boutique_lignes.dart';
import 'package:ateliya/data/models/vente.dart';
import 'package:ateliya/tools/components/card_style.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/extensions/ternary_fn.dart';
import 'package:ateliya/tools/extensions/types/double.dart';
import 'package:ateliya/tools/extensions/types/string.dart';
import 'package:ateliya/tools/widgets/buttons/c_button.dart';
import 'package:ateliya/tools/widgets/photo_produit.dart';
import 'package:ateliya/views/controllers/ventes/detail_vente_page_vctl.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailVentePage extends StatelessWidget {
  final Vente vente;

  const DetailVentePage({super.key, required this.vente});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailVentePageVctl>(
      init: DetailVentePageVctl(),
      builder: (ctl) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Détail de la vente"),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Le ticket : une seule carte cohérente, du haut vers le total,
                // plutôt qu'un empilement de cartes séparées sans lien visuel.
                Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: CardStyle.bordered(),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.receipt_long_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const Gap(12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Référence",
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                  const Gap(3),
                                  Text(
                                    vente.reference ?? "N/A",
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (vente.createdAt != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                                  const Gap(4),
                                  Text(
                                    vente.createdAt.toFrenchDateTime,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),

                      if (vente.client != null) ...[
                        _perforation(),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.person, color: AppColors.primary, size: 22),
                              ),
                              const Gap(12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vente.client!.fullName,
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                    ),
                                    if (vente.client!.tel != null) ...[
                                      const Gap(3),
                                      Text(
                                        vente.client!.tel!,
                                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (vente.client!.tel != null)
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => _appeler(context, vente.client!.tel!),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary.withValues(alpha: 0.16),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.call_rounded, color: AppColors.secondary, size: 19),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],

                      _perforation(),

                      const Padding(
                        padding: EdgeInsets.fromLTRB(18, 14, 18, 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Articles vendus",
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                        child: Column(
                          children: [
                            for (final ligne in vente.paiementBoutiqueLignes) _buildArticleRow(ligne),
                          ],
                        ),
                      ),

                      _perforation(),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        child: Column(
                          children: [
                            _buildSummaryRow("Nombre d'articles", "${vente.paiementBoutiqueLignes.length}"),
                            const Gap(8),
                            _buildSummaryRow("Quantité totale", "${vente.quantite}"),
                            const Gap(8),
                            _buildSummaryRow(
                              "Montant Total",
                              (vente.montant.value + vente.remiseTotale).toAmount(unit: "F"),
                            ),
                            if (vente.remiseTotale > 0) ...[
                              const Gap(8),
                              _buildSummaryRow(
                                "Remise",
                                "- ${vente.remiseTotale.toAmount(unit: "F")}",
                                valueColor: Colors.red,
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Le total, mis en avant comme le prix d'un article : la seule
                      // chose que l'œil doit retenir en quittant cet écran.
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                        color: AppColors.primary.withValues(alpha: 0.07),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Net à payer",
                              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Colors.black87),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  vente.montant.toAmount(),
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const Gap(4),
                                const Text(
                                  "F",
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Gap(24),

                CButton(
                  title: 'Imprimer (BT)',
                  color: Colors.black87,
                  icon: const Icon(Icons.print, color: Colors.white, size: 18),
                  onPressed: () => ctl.printReceipt(
                    vente,
                    ctl.user.entreprise?.libelle ?? "Boutique",
                  ),
                ),
                const Gap(20),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _appeler(BuildContext context, String tel) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse('tel:$tel'), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible de lancer l'appel.")),
      );
    }
  }

  /// Ligne perforée façon ticket de caisse, pour séparer les sections sans
  /// retomber dans l'empilement de cartes blanches disjointes.
  Widget _perforation() {
    return Row(
      children: List.generate(28, (i) {
        return Expanded(
          child: Container(
            height: 1.4,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            color: i.isEven ? AppColors.primary.withValues(alpha: 0.14) : Colors.transparent,
          ),
        );
      }),
    );
  }

  Widget _buildArticleRow(PaiementBoutiqueLignes ligne) {
    final photo = ligne.modeleBoutique?.modele?.photo;
    final photoUrl = photo is FichierServer ? photo.fullUrl : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 48,
              height: 48,
              child: PhotoProduit(url: photoUrl, largeurAffichee: 48),
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ligne.modeleBoutique?.modele?.libelle ?? "Article",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                ),
                const Gap(6),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Qté: ${ligne.quantite ?? 1}",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ),
                    Text(
                      ternaryBuilder(
                        condition: ligne.modeleBoutique == null,
                        ifTrue: "0.0",
                        ifFalse: () => ligne.modeleBoutique!.prix,
                      ).toAmount(unit: "F"),
                      style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                    ),
                    if (ligne.remise.value > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "Remise: ${ligne.remise.toAmount(unit: "F")}",
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Gap(8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                "Total",
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const Gap(4),
              Text(
                ligne.montant.toAmount(unit: "F"),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13.5, color: Colors.grey[700]),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: valueColor ?? Colors.black87),
        ),
      ],
    );
  }
}
