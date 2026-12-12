import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/weather.dart';
import 'http_helper.dart';

/// API chaînée n°1 : météo Open-Meteo à partir des coordonnées du pays.
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<Weather> fetchCurrentWeather(double lat, double lng) async {
    final uri = Uri.parse('${AppConfig.openMeteoBaseUrl}/forecast').replace(
      queryParameters: {
        'latitude': lat.toStringAsFixed(2),
        'longitude': lng.toStringAsFixed(2),
        'current_weather': 'true',
      },
    );
    final json = await getJson(_client, uri) as Map<String, dynamic>;
    return Weather.fromJson(json);
  }
}
