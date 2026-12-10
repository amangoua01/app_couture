import 'package:ateliya/api/boutique_api.dart';
import 'package:ateliya/api/client_api.dart';
import 'package:ateliya/api/modele_boutique_api.dart';
import 'package:ateliya/data/dto/paiement_boutique/ligne_paiement_boutique_dto.dart';
import 'package:ateliya/data/dto/paiement_boutique_dto.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/client.dart';
import 'package:ateliya/data/models/modele_boutique.dart';
import 'package:ateliya/tools/constants/mode_paiement_enum.dart';
import 'package:ateliya/tools/extensions/future.dart';
import 'package:ateliya/tools/models/ligne_panier.dart';
import 'package:ateliya/tools/widgets/date_time_editing_controller.dart';
import 'package:ateliya/tools/widgets/messages/c_message_dialog.dart';
import 'package:ateliya/views/controllers/abstract/auth_view_controller.dart';
import 'package:ateliya/views/controllers/abstract/printer_manager_view_mixin.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditionVenteMultiplePageVctl extends AuthViewController
    with PrinterManagerViewMixin {
  final formKeyInfo = GlobalKey<FormState>();

  final clientApi = ClientApi();
  final boutiqueApi = BoutiqueApi();
  final modeleBoutiqueApi = ModeleBoutiqueApi();

  Client? client;
  Boutique? boutique;
  final dateVenteCtl = DateTimeEditingController.dateTime(DateTime.now());
  String moyenPaiement = ModePaiementEnum.especes.label;

  final panier = <LignePanier>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (getEntite().value is Boutique) {
      boutique = getEntite().value as Boutique;
      getModeles();
    }
  }

  Future<List<Client>> getClients() async {
    return clientApi.listForSelect();
  }

  // La liste des articles est demandée dès l'ouverture de l'écran : le temps que l'utilisateur
  // choisisse le client, elle est déjà là quand il ouvre « Ajouter un article ».
  Future<List<ModeleBoutique>>? _modeles;

  Future<List<ModeleBoutique>> getModeles() {
    final futur = _modeles ??= _chargerModeles();
    return futur.then((liste) {
      // En cas d'échec (réseau), on laisse l'utilisateur réessayer à la prochaine ouverture.
      if (liste.isEmpty) _modeles = null;
      return liste;
    });
  }

  Future<List<ModeleBoutique>> _chargerModeles() async {
    if (boutique == null) return [];
    final res = await boutiqueApi.getModeleBoutiqueByBoutiqueId(boutique!.id!);
    if (!res.status) return [];
    // On aplatit toutes les variantes de chaque groupe modèle
    return res.data!.expand((item) => item.variantes).toList();
  }

  void ajouterAuPanier(
    ModeleBoutique modele,
    int qte,
    double prix, [
    double remise = 0,
  ]) {
    if (qte <= 0) return;

    final existingIndex = panier.indexWhere((p) => p.modele.id == modele.id);
    if (existingIndex != -1) {
      // On met à jour ou on additionne ?
      panier[existingIndex].quantite += qte;
      panier[existingIndex].prixUnitaire = prix;
      panier[existingIndex].remise = remise;
      panier.refresh();
    } else {
      panier.add(
        LignePanier(
          modele: modele,
          quantite: qte,
          prixUnitaire: prix,
          remise: remise,
        ),
      );
    }
    update();
  }

  void modifierLignePanier(
    LignePanier ligne,
    int qte,
    double prix,
    double remise,
  ) {
    if (qte <= 0) {
      retirerDuPanier(ligne);
      return;
    }
    ligne.quantite = qte;
    ligne.prixUnitaire = prix;
    ligne.remise = remise;
    panier.refresh();
    update();
  }

  void retirerDuPanier(LignePanier ligne) {
    panier.remove(ligne);
    update();
  }

  double get totalGeneral => panier.fold(0.0, (sum, item) => sum + item.total);

  Future<void> submit() async {
    // if (client == null) {
    //   CMessageDialog.show(message: "Veuillez sélectionner un client.");
    //   return;
    // }
    if (panier.isEmpty) {
      // On pourrait autoriser vide ? Non, pas de sens.
      CMessageDialog.show(message: "Le panier est vide.");
      return;
    }

    final dto = PaiementBoutiqueDto(
      datePaiment: dateVenteCtl.dateTime!,
      clientId: client?.id,
      boutiqueId: boutique!.id!,
      moyenPaiement: moyenPaiement,
      lignes:
          panier
              .map(
                (p) => LignePaiementBoutiqueDto(
                  boutiqueModeleId: p.modele.id!,
                  quantite: p.quantite,
                  montant: p.prixUnitaire,
                  remise: p.remise,
                ),
              )
              .toList(),
    );

    final res = await boutiqueApi.makePaiement(dto).load();
    if (res.status) {
      if (selectedPrinter.isConnected) {
        final wantPrint = await Get.defaultDialog<bool>(
          title: "Succès",
          middleText: "Vente enregistrée.\nVoulez-vous imprimer le reçu ?",
          textConfirm: "Oui",
          textCancel: "Non",
          confirmTextColor: Colors.white,
          onConfirm: () => Get.back(result: true),
          onCancel: () => Get.back(result: false),
        );
        if (wantPrint == true && res.data != null) {
          await printVenteReceipt(
            res.data!,
            user.entreprise?.libelle ?? "Boutique",
            footerMessage: user.settings?.messageFactureBoutique,
          );
        }
      }

      Get.back(result: true);
    } else {
      CMessageDialog.show(message: res.message);
    }
  }
}
