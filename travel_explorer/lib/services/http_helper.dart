import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Effectue un GET et renvoie le JSON décodé, ou lève une [ApiException].
Future<dynamic> getJson(
  http.Client client,
  Uri uri, {
  Map<String, String>? headers,
  Duration timeout = const Duration(seconds: 15),
}) async {
  final http.Response response;
  try {
    response = await client.get(uri, headers: headers).timeout(timeout);
  } on TimeoutException {
    throw const ApiException(ApiErrorType.noInternet, 'timeout');
  } on http.ClientException catch (e) {
    // SocketException (mobile) et erreurs XHR (web) arrivent ici.
    throw ApiException(ApiErrorType.noInternet, e.message);
  }

  if (response.statusCode != 200) {
    throw ApiException.fromStatus(response.statusCode, response.body);
  }

  try {
    return jsonDecode(utf8.decode(response.bodyBytes));
  } on FormatException {
    throw const ApiException(ApiErrorType.apiDown, 'Réponse non JSON');
  }
}
