import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/country.dart';
import 'api_exception.dart';
import 'http_helper.dart';

/// Accès à l'API REST Countries v5.
class CountriesService {
  final http.Client _client;
  final String _apiKey;

  CountriesService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey ?? AppConfig.restCountriesApiKey;

  /// Charge tous les pays (≈250) en 3 pages de 100 : offset 0, 100, 200.
  /// S'arrête dès que `data.meta.more` vaut false.
  Future<List<Country>> fetchAllCountries() async {
    if (_apiKey.isEmpty) {
      // Inutile d'envoyer une requête vouée à un 401.
      throw const ApiException(ApiErrorType.missingKey);
    }

    final countries = <Country>[];
    for (var page = 0; page < AppConfig.maxPages; page++) {
      final uri = Uri.parse(AppConfig.restCountriesBaseUrl).replace(
        queryParameters: {
          'limit': '${AppConfig.pageSize}',
          'offset': '${page * AppConfig.pageSize}',
          'response_fields': AppConfig.countryFields.join(','),
        },
      );

      final json = await getJson(
        _client,
        uri,
        headers: {'Authorization': 'Bearer $_apiKey'},
      );

      final data = json is Map<String, dynamic> ? json['data'] : null;
      if (data is! Map<String, dynamic> || data['objects'] is! List) {
        // L'API a changé de format ou renvoie un message d'erreur.
        throw ApiException(
          ApiErrorType.apiDown,
          'Format inattendu : ${json.toString()}',
        );
      }

      final objects = data['objects'] as List;
      countries.addAll(
        objects.whereType<Map<String, dynamic>>().map(Country.fromJson),
      );

      final meta = data['meta'];
      final more = meta is Map && meta['more'] == true;
      if (!more) break;
    }

    if (countries.isEmpty) {
      throw const ApiException(ApiErrorType.emptyResult);
    }
    return countries;
  }
}
