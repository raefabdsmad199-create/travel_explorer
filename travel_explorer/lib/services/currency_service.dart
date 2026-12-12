import 'package:http/http.dart' as http;

import '../config.dart';
import 'api_exception.dart';
import 'http_helper.dart';

/// API chaînée n°2 : taux de change Frankfurter à partir de la monnaie du pays.
class CurrencyService {
  final http.Client _client;
  Map<String, String>? _supported; // code -> nom, mis en cache

  CurrencyService({http.Client? client}) : _client = client ?? http.Client();

  /// Liste des ~30 monnaies prises en charge par Frankfurter.
  Future<Map<String, String>> supportedCurrencies() async {
    if (_supported != null) return _supported!;
    final json = await getJson(
      _client,
      Uri.parse('${AppConfig.frankfurterBaseUrl}/currencies'),
    ) as Map<String, dynamic>;
    _supported = json.map((k, v) => MapEntry(k, v.toString()));
    return _supported!;
  }

  Future<bool> isSupported(String code) async =>
      (await supportedCurrencies()).containsKey(code);

  /// Taux : 1 [from] = X [to].
  /// On vérifie d'abord que les deux monnaies existent, pour ne jamais
  /// envoyer une requête qui finirait en 404 (ex : TND).
  Future<double> getRate(String from, String to) async {
    if (from == to) return 1.0;
    final supported = await supportedCurrencies();
    if (!supported.containsKey(from) || !supported.containsKey(to)) {
      throw ApiException(ApiErrorType.unsupportedCurrency, '$from/$to');
    }
    final uri = Uri.parse('${AppConfig.frankfurterBaseUrl}/latest').replace(
      queryParameters: {'from': from, 'to': to},
    );
    final json = await getJson(_client, uri) as Map<String, dynamic>;
    final rates = json['rates'];
    if (rates is! Map || rates[to] == null) {
      throw const ApiException(ApiErrorType.emptyResult);
    }
    return (rates[to] as num).toDouble();
  }
}
