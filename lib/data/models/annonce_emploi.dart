/// Une annonce d'emploi de la couture et de la mode : un couturier qui cherche du travail (demande)
/// ou un atelier qui recrute (offre).
class AnnonceEmploi {
  final int id;
  final String type; // demande | offre
  final String titre;
  final String metier;
  final String? description;
  final String? ville;
  final String? pays;
  final String? experience;
  final String? contact;
  final String? auteurNom;
  final bool epingle;
  final DateTime? expireAt;
  final DateTime? createdAt;

  const AnnonceEmploi({
    required this.id,
    required this.type,
    required this.titre,
    required this.metier,
    this.description,
    this.ville,
    this.pays,
    this.experience,
    this.contact,
    this.auteurNom,
    this.epingle = false,
    this.expireAt,
    this.createdAt,
  });

  bool get estOffre => type == 'offre';

  /// « Abidjan, Côte d'Ivoire », ou ce qui est renseigné.
  String get lieu => [ville, pays].where((e) => e != null && e.trim().isNotEmpty).join(', ');

  /// Le contact réduit aux chiffres, utilisable dans un lien WhatsApp.
  String get contactChiffres => (contact ?? '').replaceAll(RegExp(r'\D'), '');

  factory AnnonceEmploi.fromJson(Map<String, dynamic> json) => AnnonceEmploi(
        id: json['id'] as int,
        type: (json['type'] ?? 'demande').toString(),
        titre: (json['titre'] ?? '').toString(),
        metier: (json['metier'] ?? '').toString(),
        description: json['description']?.toString(),
        ville: json['ville']?.toString(),
        pays: json['pays']?.toString(),
        experience: json['experience']?.toString(),
        contact: json['contact']?.toString(),
        auteurNom: json['auteurNom']?.toString(),
        epingle: json['epingle'] == true,
        expireAt: DateTime.tryParse((json['expireAt'] ?? '').toString()),
        createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      );

  /// Ce que dit Sika quand l'annonce arrive.
  String get annonceVocale {
    final qui = estOffre ? "Un atelier recrute" : "Un couturier cherche du travail";
    final ou = (ville ?? '').trim().isEmpty ? '' : ", à $ville";
    return "Nouvelle annonce emploi. $qui : $metier$ou. Touchez Voir pour lire l'annonce.";
  }
}
