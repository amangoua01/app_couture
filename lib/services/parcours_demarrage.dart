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
      "Voici l'écran de vente. D'abord, le client : choisissez-le dans la liste, ou laissez client de passage. "
      "Ensuite, vérifiez la quantité et le prix, et choisissez le moyen de paiement. "
      "Enfin, touchez Valider la vente, tout en bas.";

  static const venteMultipleInformations =
      "Étape un : les informations de la vente. Choisissez le client, ou laissez client de passage, "
      "puis le moyen de paiement. Quand c'est fait, touchez Suivant pour remplir le panier.";

  static const venteMultiplePanier =
      "Étape deux : le panier. Touchez Ajouter article, choisissez-le, puis indiquez la quantité. "
      "Répétez pour chaque article vendu. Le total s'affiche en bas : touchez Valider pour enregistrer la vente.";

  /// Une consigne par étape de la prise de mesure (0 = pièces, 1 = client, 2 = paiement, 3 = récapitulatif).
  static const etapesMesure = [
    "Étape un sur quatre : les vêtements à confectionner. Touchez Ajouter pour choisir un vêtement et écrire ses mesures, "
    "ou touchez Vocal pour les dicter. Quand toutes les pièces sont ajoutées, touchez Suivant.",
    "Étape deux : le client et la date de retrait. Choisissez la date, puis cherchez le client par son nom ou son téléphone. "
    "S'il n'existe pas encore, touchez Ajouter un client. Puis touchez Suivant.",
    "Étape trois : le paiement. Écrivez l'avance que le client vous donne maintenant, s'il y en a une, "
    "et la remise si vous en faites une. Faites ensuite signer le client avec le doigt dans le cadre. Puis touchez Suivant.",
    "Dernière étape : le récapitulatif. Vérifiez que tout est juste, puis touchez Valider pour enregistrer la commande.",
  ];

  static const pieceSurMesure =
      "Choisissez le type de vêtement. Puis écrivez chaque mesure en centimètres. "
      "Pour aller plus vite, touchez Dicter en bas et dites les valeurs dans l'ordre, par exemple soixante-dix, soixante-quinze. "
      "Quand c'est fini, touchez le bouton en bas pour valider la pièce.";

  static const pieceTailleStandard =
      "Choisissez le type de vêtement, puis la taille standard. Pas besoin d'écrire de mesures. "
      "Touchez le bouton en bas pour valider la pièce.";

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
