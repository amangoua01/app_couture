import 'dart:convert';

import 'package:ateliya/api/abstract/web_controller.dart';
import 'package:ateliya/data/models/annonce_emploi.dart';
import 'package:ateliya/tools/models/data_response.dart';

/// Annonces d'emploi de la couture et de la mode.
class EmploiApi extends WebController {
  @override
  String get module => "emploi";

  Future<DataResponse<List<AnnonceEmploi>>> annonces({String? type}) async {
    try {
      final res = await client.get(
        urlBuilder(api: "annonces", params: type == null ? null : {"type": type}),
        headers: authHeaders,
      );
      final body = jsonDecode(res.body);
      if (res.statusCode == 200) {
        return DataResponse.success(
          data: ((body["data"] as List?) ?? const [])
              .map((e) => AnnonceEmploi.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }
      return DataResponse.error(message: body["message"]?.toString() ?? "Chargement impossible");
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }

  /// La plus récente annonce visible, ou null s'il n'y en a pas (ou si le serveur n'a pas encore la fonction).
  Future<AnnonceEmploi?> derniere() async {
    try {
      final res = await client.get(urlBuilder(api: "alerte"), headers: authHeaders);
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body)["data"];
      return data is Map<String, dynamic> ? AnnonceEmploi.fromJson(data) : null;
    } catch (_) {
      return null;
    }
  }
}
