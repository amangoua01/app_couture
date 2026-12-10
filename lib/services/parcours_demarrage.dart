import 'package:ateliya/services/setup_guide.dart';

/// Ce que Sika dit à voix haute pendant la mise en route. Phrases courtes, sans jargon :
/// beaucoup d'utilisateurs ne lisent pas l'écran, ils écoutent ce qu'on leur dit.
abstract class Narration {
  static const accueil =
      "Bienvenue sur Ateliya ! Je suis Sika, je vais vous guider pas à pas. "
      "D'abord, dites-moi ce que vous voulez gérer : une boutique, ou un atelier de couture. "
      "Touchez le choix qui vous correspond.";

  // --- Connexion, inscription, mot de passe oublié : on parle avant que l'utilisateur ne se perde.
  static const connexion =
      "Bonjour, je suis Sika. Pour vous connecter, écrivez l'adresse e-mail de votre compte, "
      "puis votre mot de passe, et touchez Se connecter. "
      "Mot de passe oublié ? Touchez Mot de passe oublié. "
      "Pas encore de compte ? Touchez S'inscrire, tout en bas.";

  static const inscriptionEtape1 =
      "Bienvenue sur Ateliya ! Créer votre compte prend deux minutes, en deux étapes. "
      "Étape un : choisissez votre pays, écrivez votre adresse e-mail, puis choisissez un mot de passe "
      "et écrivez-le une seconde fois. Le code parrain est facultatif. Touchez Suivant quand c'est fait.";

  static const inscriptionEtape2 =
      "Étape deux, la dernière ! Écrivez le nom de votre atelier ou de votre boutique, puis votre numéro de téléphone. "
      "L'e-mail de l'entreprise est facultatif. Touchez S'inscrire, et je vous guiderai ensuite pour préparer votre espace.";

  static const motDePasseOublie =
      "Pas de souci, cela arrive. Écrivez l'adresse e-mail de votre compte, puis touchez Envoyer le code. "
      "Vous recevrez un code par e-mail.";

  static const codeRecu =
      "Regardez votre boîte e-mail : nous vous avons envoyé un code. Écrivez-le ici, puis touchez Valider. "
      "Pas reçu ? Regardez dans les courriers indésirables, ou touchez Renvoyer.";

  static const nouveauMotDePasse =
      "Dernière étape. Choisissez un nouveau mot de passe d'au moins six caractères, "
      "puis écrivez-le une seconde fois pour confirmer.";

  static const choixBoutique =
      "Parfait, une boutique. Il y a trois étapes : créer votre boutique, ajouter votre premier article, "
      "puis enregistrer une vente. Touchez le gros bouton pour créer votre boutique.";

  static const choixAtelier =
      "Parfait, un atelier. Il y a trois étapes : créer votre atelier, préparer vos mesures, "
      "puis ajouter un client et une première commande. Touchez le gros bouton pour créer votre atelier.";

  /// Une fois la configuration terminée, Sika propose l'autre type d'espace.
  static const proposerAtelier =
      "Bravo, votre boutique est prête ! Vous cousez aussi sur mesure ? "
      "Vous pouvez créer votre atelier : je vous guiderai de la même façon. Touchez le bouton pour commencer.";
  static const proposerBoutique =
      "Bravo, votre atelier est prêt ! Vous vendez aussi des articles ? "
      "Vous pouvez créer votre boutique : je vous guiderai de la même façon. Touchez le bouton pour commencer.";

  static const boutiqueCreee = "Bravo, votre boutique est créée ! ";
  static const atelierCree = "Bravo, votre atelier est créé ! ";

  // --- Écrans de travail : vente en boutique, prise de mesure en atelier.
  static const nouvelleVente =
      "Voici l'écran de vente. Choisissez le client, ou laissez client de passage. "
      "Vérifiez la quantité et le prix, puis choisissez le moyen de paiement. "
      "Touchez le bouton Valider la vente tout en bas, et c'est enregistré.";

  static const nouvelleVenteMultiple =
      "Ici, vous vendez plusieurs articles à la fois. Dans Informations, choisissez le client. "
      "Puis ouvrez Panier pour ajouter les articles, et validez la vente en bas.";

  /// Une consigne par étape de la prise de mesure (0 = mesures, 1 = client, 2 = paiement, 3 = récapitulatif).
  static const etapesMesure = [
    "Voici la prise de mesure. Choisissez le vêtement, puis écrivez les mesures du client, une par une. "
    "Quand c'est fait, touchez Suivant.",
    "Maintenant, le client. Choisissez-le dans la liste, ou créez-le avec Nouveau client. "
    "Puis indiquez la date de livraison.",
    "Ici, le paiement. Écrivez le montant total, et l'avance que le client vous donne maintenant, s'il y en a une.",
    "Dernière étape. Vérifiez que tout est juste, puis touchez Terminer pour enregistrer la commande.",
  ];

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
