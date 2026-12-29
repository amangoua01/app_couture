import 'package:ateliya/data/models/taille_standard.dart';
import 'package:ateliya/data/models/abstract/model_json.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/client.dart';
import 'package:ateliya/data/models/ligne_entres.dart';
import 'package:ateliya/data/models/ligne_reservations.dart';
import 'package:ateliya/data/models/modele.dart';
import 'package:ateliya/data/models/modele_boutique_image.dart';
import 'package:ateliya/data/models/paiement_boutique_lignes.dart';
import 'package:ateliya/data/models/user.dart';
import 'package:ateliya/tools/extensions/types/map.dart';
import 'package:ateliya/tools/extensions/types/string.dart';
import 'package:ateliya/tools/models/detail_model_filter_vente.dart';
import 'package:ateliya/tools/models/detail_modele_entre_stock.dart';

class ModeleBoutique extends ModelJson<ModeleBoutique> {
  int? quantite;
  String? prix;
  double? prixMinimal;
  double? prixMax;
  Modele? modele;
  List<LigneEntres> _ligneEntres = [];
  List<LigneReservations> _ligneReservations = [];
  List<PaiementBoutiqueLignes> _paiementBoutiqueLignes = [];
  String? taille;

  /// Tailles choisies dans la liste standard. `null` = non géré (liste indisponible : seul
  /// le texte `taille` est envoyé) ; `[]` = aucune taille.
  List<TailleStandard>? tailleStandards;
  String? createdAt;
  bool? isActive;
  Boutique? boutique;
  User? creator;
  int? color;
  bool? haveCommission;
  String? codeBarre;

  /// Photos supplémentaires (en plus de celle du modèle de base).
  List<ModeleBoutiqueImage> images = [];

  ModeleBoutique({
    this.quantite,
    this.prix,
    this.prixMinimal,
    this.prixMax,
    this.modele,
    List<LigneEntres> ligneEntres = const [],
    List<LigneReservations> ligneReservations = const [],
    List<PaiementBoutiqueLignes> paiementBoutiqueLignes = const [],
    this.taille,
    this.tailleStandards,
    this.createdAt,
    this.isActive,
    this.boutique,
    this.color,
    this.haveCommission,
    this.codeBarre,
  })  : _ligneEntres = ligneEntres,
        _ligneReservations = ligneReservations,
        _paiementBoutiqueLignes = paiementBoutiqueLignes;

  @override
  ModeleBoutique fromJson(Json json) {
    return ModeleBoutique.fromJson(json);
  }

  ModeleBoutique.fromJson(Json json) {
    id = json['id'];
    quantite = json['quantite'];
    prix = json['prix'];
    prixMinimal = json['prixMinimal'].toString().toDouble();
    haveCommission = json['haveCommission'];
    prixMax = json['prixMax'].toString().toDouble();
    modele = json['modele'] != null ? Modele.fromJson(json['modele']) : null;
    if (json['ligneEntres'] != null) {
      _ligneEntres = <LigneEntres>[];
      json['ligneEntres'].forEach((v) {
        _ligneEntres.add(LigneEntres.fromJson(v));
      });
    }
    if (json['ligneReservations'] != null) {
      _ligneReservations = <LigneReservations>[];
      json['ligneReservations'].forEach((v) {
        _ligneReservations.add(LigneReservations.fromJson(v));
      });
    }
    if (json['paiementBoutiqueLignes'] != null) {
      _paiementBoutiqueLignes = <PaiementBoutiqueLignes>[];
      // Même précaution que côté PaiementBoutiqueLignes : un élément
      // collapsé en id (référence circulaire) n'est pas une Map, on le
      // saute plutôt que de planter.
      json['paiementBoutiqueLignes'].forEach((v) {
        if (v is Map<String, dynamic>) {
          _paiementBoutiqueLignes.add(PaiementBoutiqueLignes.fromJson(v));
        }
      });
    }
    taille = json['taille'];
    tailleStandards = (json['tailleStandards'] is List)
        ? (json['tailleStandards'] as List)
            .whereType<Map<String, dynamic>>()
            .map(TailleStandard.fromJson)
            .toList()
        : [];
    createdAt = json['createdAt'];
    isActive = json['isActive'];
    boutique =
        json['boutique'] != null ? Boutique.fromJson(json['boutique']) : null;
    creator =
        json['createdBy'] != null ? User.fromJson(json['createdBy']) : null;
    color = json['couleur'].toString().toInt();
    codeBarre = json['codeBar'];
    images = (json['images'] is List)
        ? (json['images'] as List)
            .whereType<Map<String, dynamic>>()
            .map(ModeleBoutiqueImage.fromJson)
            .toList()
        : [];
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['quantite'] = quantite;
    data['modele'] = modele?.id;
    data['boutique'] = boutique?.id;
    data['prix'] = prix;
    data['haveCommission'] = haveCommission;
    data['prixMax'] = prixMax;
    data['prixMinimal'] = prixMinimal;
    data['taille'] = taille;
    if (tailleStandards != null) {
      data['tailleStandards'] = tailleStandards!.map((e) => e.id).toList();
    }
    data['color'] = color;
    data['codeBar'] = codeBarre;
    return data;
  }

  /// Ce qu'on affiche : les tailles choisies dans la liste, sinon l'ancien texte.
  String get tailleLabel {
    final liste = tailleStandards;
    if (liste != null && liste.isNotEmpty) {
      return liste.map((e) => e.libelle ?? '').where((e) => e.isNotEmpty).join(', ');
    }
    return (taille ?? '').trim();
  }

  List<Client> get clients {
    final clientsSet = <Client>{};
    for (var paiementLigne in _paiementBoutiqueLignes) {
      final client = paiementLigne.paiementBoutique?.client;
      if (client != null) {
        if (!clientsSet.any((e) => e.id == client.id)) {
          clientsSet.add(client);
        }
      }
    }
    return clientsSet.toList();
  }

  List<User> get operateurs {
    final vendeursSet = <User>{};
    for (var entree in _ligneEntres) {
      final vendeur = entree.entreStock?.creator;
      if (vendeur != null) {
        if (!vendeursSet.any((e) => e.id == vendeur.id)) {
          vendeursSet.add(vendeur);
        }
      }
    }
    return vendeursSet.toList();
  }

  List<LigneEntres> ligneEntres(DetailModeleEntreStock? filter) {
    if (filter != null && !filter.isEmpty()) {
      if (filter.dateDebut.dateTime != null) {
        _ligneEntres = _ligneEntres
            .where(
              (e) =>
                  e.entreStock != null &&
                  e.entreStock!.date != null &&
                  e.entreStock!.date!
                          .toDateTime()
                          ?.isAfter(filter.dateDebut.dateTime!) ==
                      true,
            )
            .toList();
      }
      if (filter.dateFin.dateTime != null) {}
      _ligneEntres = _ligneEntres
          .where(
            (e) =>
                e.entreStock != null &&
                e.entreStock!.date != null &&
                e.entreStock!.date!
                        .toDateTime()
                        ?.isBefore(filter.dateFin.dateTime!) ==
                    true,
          )
          .toList();
      if (filter.operateur != null) {
        _ligneEntres = _ligneEntres
            .where((e) =>
                e.entreStock != null &&
                e.entreStock!.creator != null &&
                e.entreStock!.creator!.id == filter.operateur!.id)
            .toList();
      }
    }
    return _ligneEntres;
  }

  List<LigneReservations> ligneReservations(DetailModelFilterVente? filter) {
    if (filter != null && !filter.isEmpty()) {
      if (filter.dateDebut.dateTime != null) {
        _ligneReservations = _ligneReservations
            .where(
              (e) =>
                  e.reservation != null &&
                  e.reservation!.createdAt != null &&
                  e.reservation!.createdAt!
                          .toDateTime()
                          ?.isAfter(filter.dateDebut.dateTime!) ==
                      true,
            )
            .toList();
      }
      if (filter.dateFin.dateTime != null) {
        _ligneReservations = _ligneReservations
            .where(
              (e) =>
                  e.reservation != null &&
                  e.reservation!.createdAt != null &&
                  e.reservation!.createdAt!
                          .toDateTime()
                          ?.isBefore(filter.dateFin.dateTime!) ==
                      true,
            )
            .toList();
      }
      if (filter.client != null) {
        _ligneReservations = _ligneReservations
            .where((e) =>
                e.reservation != null &&
                e.reservation!.client != null &&
                e.reservation!.client!.id == filter.client!.id)
            .toList();
      }
    }
    return _ligneReservations;
  }

  List<PaiementBoutiqueLignes> paiementBoutiqueLignes(
      DetailModelFilterVente? filter) {
    if (filter != null && !filter.isEmpty()) {
      if (filter.dateDebut.dateTime != null) {
        _paiementBoutiqueLignes = _paiementBoutiqueLignes
            .where(
              (e) =>
                  e.paiementBoutique != null &&
                  e.paiementBoutique!.createdAt != null &&
                  e.paiementBoutique!.createdAt!
                          .toDateTime()
                          ?.isAfter(filter.dateDebut.dateTime!) ==
                      true,
            )
            .toList();
      }
      if (filter.dateFin.dateTime != null) {
        _paiementBoutiqueLignes = _paiementBoutiqueLignes
            .where(
              (e) =>
                  e.paiementBoutique != null &&
                  e.paiementBoutique!.createdAt != null &&
                  e.paiementBoutique!.createdAt!
                          .toDateTime()
                          ?.isBefore(filter.dateFin.dateTime!) ==
                      true,
            )
            .toList();
      }
      if (filter.client != null) {
        _paiementBoutiqueLignes = _paiementBoutiqueLignes
            .where((e) =>
                e.paiementBoutique != null &&
                e.paiementBoutique!.client != null &&
                e.paiementBoutique!.client!.id == filter.client!.id)
            .toList();
      }
    }
    return _paiementBoutiqueLignes;
  }
}
