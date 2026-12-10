import 'package:ateliya/services/setup_guide.dart';

/// Ce que Sika dit à voix haute pendant la mise en route. Phrases courtes, sans jargon :
/// beaucoup d'utilisateurs ne lisent pas l'écran, ils écoutent ce qu'on leur dit.
abstract class Narration {
  static const accueil =
      "Bienvenue sur Ateliya ! Je suis Sika, je vais vous guider pas à pas. "
      "D'abord, dites-moi ce que vous voulez gérer : une boutique, ou un atelier de couture. "
      "Touchez le choix qui vous correspond.";

  static const choixBoutique =
      "Parfait, une boutique. Il y a trois étapes : créer votre boutique, ajouter votre premier article, "
      "puis enregistrer une vente. Touchez le gros bouton pour créer votre boutique.";

  static const choixAtelier =
      "Parfait, un atelier. Il y a trois étapes : créer votre atelier, préparer vos mesures, "
      "puis ajouter un client et une première commande. Touchez le gros bouton pour créer votre atelier.";

  static const boutiqueCreee = "Bravo, votre boutique est créée ! ";
  static const atelierCree = "Bravo, votre atelier est créé ! ";

  /// Ce que dit Sika pour chaque étape du guide « Pour bien démarrer ».
  static String etape(SetupAction a) => switch (a) {
        SetupAction.mesures =>
          "Préparons vos mesures. Touchez le bouton : je prépare pour vous les mesures des vêtements les plus courants.",
        SetupAction.client =>
          "Ajoutez votre premier client. Il suffit d'un nom et d'un numéro de téléphone.",
        SetupAction.commande =>
          "Enregistrez votre première commande. Choisissez le client, le vêtement et la date de livraison.",
        SetupAction.article =>
          "Ajoutez votre premier article : une photo, un nom et un prix. Touchez le bouton.",
        SetupAction.vente =>
          "Dernière étape : enregistrez votre première vente, et vos statistiques apparaîtront.",
      };

  /// Les étapes montrées à celui qui hésite encore entre boutique et atelier.
  static const etapesBoutique = [
    'Créer ma boutique',
    'Ajouter mon premier article',
    'Enregistrer ma première vente',
  ];
  static const etapesAtelier = [
    'Créer mon atelier',
    'Préparer mes mesures',
    'Ajouter un client et une commande',
  ];
}
