import 'package:ateliya/api/assistant_api.dart';
import 'package:ateliya/data/dto/mesure/ligne_mesure_dto.dart';
import 'package:ateliya/data/dto/mesure/type_mesure_dto.dart';
import 'package:ateliya/data/dto/mesure/mensuration_dto.dart';
import 'package:ateliya/data/models/categorie_mesure.dart';

class GeminiMesureService {
  static final GeminiMesureService _instance = GeminiMesureService._internal();
  factory GeminiMesureService() => _instance;
  GeminiMesureService._internal();

  final AssistantApi _api = AssistantApi();

  /// Pourquoi la dernière extraction a échoué (clé refusée, réseau, quota…),
  /// en français et prêt à afficher. `null` si l'appel a abouti : un résultat
  /// vide veut alors dire que l'IA n'a rien compris au texte dicté.
  String? lastFailureMessage;

  /// Comprend une mesure dictée ou écrite, relayée par le backend (voir
  /// `/api/assistant/extraction/mesure`) : le mobile n'appelle plus Gemini
  /// directement, il n'embarque donc plus aucune clé d'API.
  Future<LigneMesureDto?> extractMesureFromText(
    String userQuery, {
    List<String>? expectedCategories,
  }) async {
    lastFailureMessage = null;
    if (userQuery.trim().isEmpty) return null;

    final response = await _api.extractionMesure(
      userQuery,
      categoriesAttendues: expectedCategories,
    );
    if (!response.status) {
      lastFailureMessage = response.message;
      return null;
    }

    return _toLigneMesure(response.data);
  }

  LigneMesureDto? _toLigneMesure(Map<String, dynamic>? jsonResult) {
    if (jsonResult == null) return null;

    final lm = LigneMesureDto();
    final libelle = jsonResult['libelle']?.toString() ?? 'Article';
    lm.typeMesureDto = TypeMesureDto(id: 0, libelle: libelle);

    if (jsonResult['mensurations'] != null) {
      final list = jsonResult['mensurations'] as List;
      lm.typeMesureDto!.mensurations =
          list
              .map(
                (e) => MensurationDto(
                  categorieMesure: CategorieMesure(
                    id: 0,
                    libelle: e['cle']?.toString(),
                  ),
                  valeur: e['valeur']?.toString() ?? '0',
                ),
              )
              .toList();
    }

    return lm;
  }
}
