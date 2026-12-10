import 'dart:convert' show jsonDecode, jsonEncode;

import 'package:ateliya/api/abstract/crud_web_controller.dart';
import 'package:ateliya/data/dto/paiement_boutique_dto.dart';
import 'package:ateliya/data/models/boutique.dart';
import 'package:ateliya/data/models/fichier_local.dart';
import 'package:ateliya/data/models/stock_modele_item.dart';
import 'package:ateliya/data/models/vente.dart';
import 'package:ateliya/tools/components/data_cache.dart';
import 'package:ateliya/tools/extensions/types/int.dart';
import 'package:ateliya/tools/extensions/types/map.dart';
import 'package:ateliya/tools/extensions/types/string.dart';
import 'package:ateliya/tools/models/data_response.dart';
import 'package:http/http.dart' as http;

class BoutiqueApi extends CrudWebController<Boutique> {
  BoutiqueApi() : super(listApi: "entreprise");
  @override
  Boutique get item => Boutique();

  @override
  String get module => "boutique";

  @override
  Future<DataResponse<Boutique>> create(Boutique item) async {
    try {
      final http.Response res;
      if (item.logo is FichierLocal) {
        // Upload avec fichier
        final files = <http.MultipartFile>[];
        files.add(
          await http.MultipartFile.fromPath(
            'logo',
            (item.logo as FichierLocal).path,
          ),
        );
        res = await client.multiPart(
          urlBuilder(api: createApi),
          body: {
            'libelle': item.libelle.value,
            'contact': item.contact.value,
            'situation': item.situation.value,
          },
          files: files,
          headers: authHeaders,
        );
      } else {
        // Upload sans fichier (JSON)
        res = await client.post(
          urlBuilder(api: createApi),
          body: jsonEncode(item.toJson()),
          headers: authHeaders,
        );
      }
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        return DataResponse.success(data: item.fromJson(data["data"]));
      } else {
        return DataResponse.error(
          message: data["message"] ?? res.reasonPhrase.value,
        );
      }
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }

  @override
  Future<DataResponse<Boutique>> update(Boutique item) async {
    try {
      final http.Response res;
      if (item.logo is FichierLocal) {
        // Upload avec fichier
        final files = <http.MultipartFile>[];
        files.add(
          await http.MultipartFile.fromPath(
            'logo',
            (item.logo as FichierLocal).path,
          ),
        );
        res = await client.multiPart(
          urlBuilder(api: "$updateApi/${item.id.value}"),
          body: {
            'libelle': item.libelle.value,
            'contact': item.contact.value,
            'situation': item.situation.value,
          },
          files: files,
          headers: authHeaders,
        );
      } else {
        // Upload sans fichier (JSON)
        res = await client.put(
          urlBuilder(api: "$updateApi/${item.id.value}"),
          body: jsonEncode(item.toJson()),
          headers: authHeaders,
        );
      }
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        return DataResponse.success(data: item.fromJson(data["data"]));
      } else {
        return DataResponse.error(
          message: data["message"] ?? res.reasonPhrase.value,
        );
      }
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }

  // https://backend.ateliya.com/api/modeleBoutique/modele/by/boutique/1

  String _stockBoutiqueCacheKey(int boutiqueId) => "stockBoutique:$boutiqueId";

  /// Dernier stock connu de la boutique, pour un affichage immédiat.
  ///
  /// La liste complète d'une boutique fournie est longue à parvenir : sans
  /// cela, chaque passage sur l'écran imposait d'attendre le réseau avant de
  /// voir quoi que ce soit, y compris quand rien n'avait changé.
  Future<List<StockModeleItem>?> readCachedModeleBoutique(
    int boutiqueId,
  ) async {
    final raw = await DataCache.readList(_stockBoutiqueCacheKey(boutiqueId));
    if (raw == null) return null;
    try {
      return raw.map((e) => StockModeleItem.fromJson(e)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<DataResponse<List<StockModeleItem>>> getModeleBoutiqueByBoutiqueId(
    int id,
  ) async {
    try {
      final res = await client.get(
        urlBuilder(
          api: "/modele/by/boutique/$id",
          module: "modeleBoutique",
          // Version allégée : sans l'historique de chaque variante, dont l'app n'a pas besoin.
          params: {"light": "true"},
        ),
        headers: authHeaders,
      );
      var data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        final rawList = data["data"] as List? ?? [];
        await DataCache.write(_stockBoutiqueCacheKey(id), rawList);
        return DataResponse.success(
          data: rawList.map((e) => StockModeleItem.fromJson(e)).toList(),
        );
      } else {
        return DataResponse.error(
          message: data["message"] ?? res.reasonPhrase.value,
        );
      }
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }

  Future<DataResponse<Vente>> makePaiement(PaiementBoutiqueDto data) async {
    try {
      final res = await client.post(
        urlBuilder(
          module: "paiement",
          api: "boutique/multiple/${data.boutiqueId}",
        ),
        headers: authHeaders,
        body: data.toJson().parseToJson(),
      );
      var resData = jsonDecode(res.body);
      if (res.statusCode == 200) {
        return DataResponse.success(data: Vente.fromJson(resData["data"]));
      } else {
        return DataResponse.error(message: resData["message"]);
      }
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }

  Future<DataResponse<List<Vente>>> getVentes(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await client.post(
        urlBuilder(api: "boutique/$id", module: "vente"),
        headers: authHeaders,
        body: data.parseToJson(),
      );
      final json = jsonDecode(res.body);
      if (res.statusCode == 200) {
        final list =
            (json['data']['data'] as List)
                .map((e) => Vente.fromJson(e))
                .toList();
        return DataResponse.success(data: list);
      } else {
        return DataResponse.error(message: json['message'] ?? "Erreur");
      }
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }

  Future<DataResponse<bool>> deletePaiement(int id) async {
    try {
      final res = await client.delete(
        urlBuilder(api: "delete-boutique/$id", module: "paiement"),
        headers: authHeaders,
      );
      final json = jsonDecode(res.body);
      if (res.statusCode == 200) {
        return DataResponse.success(data: true);
      } else {
        return DataResponse.error(message: json['message'] ?? "Erreur");
      }
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }

  Future<DataResponse<Vente>> getVenteByRef(String reference) async {
    try {
      final res = await client.get(
        urlBuilder(api: "byRef/$reference", module: "vente"),
        headers: authHeaders,
      );
      final json = jsonDecode(res.body);
      if (res.statusCode == 200) {
        return DataResponse.success(data: Vente.fromJson(json['data']));
      } else {
        return DataResponse.error(message: json['message'] ?? "Erreur");
      }
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }

  /// Utilisé par le scan QR des reçus boutique : le QR imprimé encode
  /// désormais l'id (court) plutôt que la référence (longue), pour un scan
  /// aussi rapide que celui des commandes atelier.
  Future<DataResponse<Vente>> getVenteById(int id) async {
    try {
      final res = await client.get(
        urlBuilder(api: "paiement/$id", module: "vente"),
        headers: authHeaders,
      );
      final json = jsonDecode(res.body);
      if (res.statusCode == 200) {
        // Cette route renvoie l'entité directement à la racine du JSON
        // (pas d'enveloppe `{"data": ...}` comme le reste de l'API).
        return DataResponse.success(data: Vente.fromJson(json));
      } else {
        return DataResponse.error(message: json['message'] ?? "Erreur");
      }
    } catch (e, st) {
      return DataResponse.error(systemError: e, stackTrace: st);
    }
  }
}
