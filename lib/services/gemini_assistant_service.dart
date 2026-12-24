import 'package:ateliya/api/assistant_api.dart';

class DepenseExtractionResult {
  final int? montant;
  final String? description;
  final String? suggestionCategorie;
  final String? caisse;

  DepenseExtractionResult({
    this.montant,
    this.description,
    this.suggestionCategorie,
    this.caisse,
  });

  factory DepenseExtractionResult.fromJson(Map<String, dynamic> json) {
    int? parsedMontant;
    final rawMontant = json['montant'];
    if (rawMontant is num) {
      parsedMontant = rawMontant.toInt();
    } else if (rawMontant is String) {
      parsedMontant = int.tryParse(
        rawMontant.replaceAll(RegExp(r'[^0-9]'), ''),
      );
    }

    return DepenseExtractionResult(
      montant: parsedMontant,
      description: json['description']?.toString(),
      suggestionCategorie: json['suggestion_categorie']?.toString(),
      caisse: json['caisse']?.toString(),
    );
  }
}

class GeminiAssistantService {
  static final GeminiAssistantService _instance =
      GeminiAssistantService._internal();
  factory GeminiAssistantService() => _instance;
  GeminiAssistantService._internal();

  final AssistantApi _api = AssistantApi();

  /// Pourquoi la dernière extraction a échoué, en français et prête à
  /// afficher. `null` si l'appel a abouti.
  String? lastFailureMessage;

  /// Analyse une phrase libre (saisie ou dictée) pour en extraire une
  /// dépense, relayée par le backend (voir `/api/assistant/extraction/depense`) :
  /// le mobile n'appelle plus Gemini directement, il n'embarque donc plus
  /// aucune clé d'API.
  Future<DepenseExtractionResult?> extractDepenseFromText(
    String userQuery,
  ) async {
    lastFailureMessage = null;
    if (userQuery.trim().isEmpty) return null;

    final response = await _api.extractionDepense(userQuery);
    if (!response.status) {
      lastFailureMessage = response.message;
      return null;
    }

    return DepenseExtractionResult.fromJson(response.data!);
  }
}
