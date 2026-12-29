import 'package:ateliya/data/models/fichier_server.dart';
import 'package:ateliya/tools/extensions/types/map.dart';

/// Photo supplémentaire d'un article (ModeleBoutique), en plus de la photo
/// du modèle de base. Correspond à l'entité backend ModeleBoutiqueImage.
class ModeleBoutiqueImage {
  final int? id;
  final FichierServer? fichier;

  ModeleBoutiqueImage({this.id, this.fichier});

  factory ModeleBoutiqueImage.fromJson(Json json) {
    return ModeleBoutiqueImage(
      id: json['id'],
      fichier: json['fichier'] != null
          ? FichierServer.fromJson(json['fichier'])
          : null,
    );
  }

  String? get fullUrl => fichier?.fullUrl;
}
