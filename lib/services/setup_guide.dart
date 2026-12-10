/// Ce qu'on sait de l'espace de l'utilisateur, pour dire où il en est.
class SetupFacts {
  final bool isAtelier;

  // Atelier
  final bool mesuresPretes;
  final bool aDesClients;
  final bool aUneCommande;

  // Boutique
  final bool aDesModeles;
  final bool aDuStock;
  final bool aUneVente;

  const SetupFacts({
    required this.isAtelier,
    this.mesuresPretes = false,
    this.aDesClients = false,
    this.aUneCommande = false,
    this.aDesModeles = false,
    this.aDuStock = false,
    this.aUneVente = false,
  });

  SetupFacts copyWith({bool? aUneCommande, bool? aUneVente}) => SetupFacts(
        isAtelier: isAtelier,
        mesuresPretes: mesuresPretes,
        aDesClients: aDesClients,
        aUneCommande: aUneCommande ?? this.aUneCommande,
        aDesModeles: aDesModeles,
        aDuStock: aDuStock,
        aUneVente: aUneVente ?? this.aUneVente,
      );

  Map<String, dynamic> toJson() => {
        'isAtelier': isAtelier,
        'mesuresPretes': mesuresPretes,
        'aDesClients': aDesClients,
        'aUneCommande': aUneCommande,
        'aDesModeles': aDesModeles,
        'aDuStock': aDuStock,
        'aUneVente': aUneVente,
      };

  factory SetupFacts.fromJson(Map<String, dynamic> j) => SetupFacts(
        isAtelier: j['isAtelier'] == true,
        mesuresPretes: j['mesuresPretes'] == true,
        aDesClients: j['aDesClients'] == true,
        aUneCommande: j['aUneCommande'] == true,
        aDesModeles: j['aDesModeles'] == true,
        aDuStock: j['aDuStock'] == true,
        aUneVente: j['aUneVente'] == true,
      );
}

enum SetupAction {
  mesures,
  client,
  commande,
  modeles,
  stock,
  vente,
}

class SetupStep {
  final SetupAction action;
  final String titre;
  final String description;
  final String bouton;
  final bool fait;

  const SetupStep({
    required this.action,
    required this.titre,
    required this.description,
    required this.bouton,
    required this.fait,
  });
}

/// Les étapes pour bien démarrer, dans l'ordre où elles se font.
List<SetupStep> buildSetupSteps(SetupFacts f) {
  if (f.isAtelier) {
    return [
      SetupStep(
        action: SetupAction.mesures,
        titre: 'Préparer vos mesures',
        description:
            'Épaule, poitrine, taille… ajoutées d\'un coup pour chaque vêtement.',
        bouton: 'Installer les mesures',
        fait: f.mesuresPretes,
      ),
      SetupStep(
        action: SetupAction.client,
        titre: 'Ajouter un premier client',
        description: 'Son nom et son numéro suffisent.',
        bouton: 'Ajouter un client',
        fait: f.aDesClients,
      ),
      SetupStep(
        action: SetupAction.commande,
        titre: 'Enregistrer une première commande',
        description: 'Prenez ses mesures et fixez la date de retrait.',
        bouton: 'Créer une mesure',
        fait: f.aUneCommande,
      ),
    ];
  }
  return [
    SetupStep(
      action: SetupAction.modeles,
      titre: 'Ajouter vos articles',
      description: 'Robe, tunique, chemise… avec leur photo.',
      bouton: 'Ajouter des articles',
      fait: f.aDesModeles,
    ),
    SetupStep(
      action: SetupAction.stock,
      titre: 'Mettre vos articles en vente',
      description: 'Fixez le prix et la quantité de chaque article.',
      bouton: 'Fixer prix et stock',
      fait: f.aDuStock,
    ),
    SetupStep(
      action: SetupAction.vente,
      titre: 'Faire une première vente',
      description: 'Choisissez l\'article, encaissez, c\'est noté.',
      bouton: 'Faire une vente',
      fait: f.aUneVente,
    ),
  ];
}

extension SetupSteps on List<SetupStep> {
  int get nbFaits => where((e) => e.fait).length;
  bool get termine => isNotEmpty && every((e) => e.fait);

  /// L'étape à mettre en avant : la première qui reste à faire.
  SetupStep? get prochaine {
    for (final s in this) {
      if (!s.fait) return s;
    }
    return null;
  }
}
