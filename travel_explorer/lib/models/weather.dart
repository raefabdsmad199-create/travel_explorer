/// Météo actuelle renvoyée par Open-Meteo (`current_weather`).
class Weather {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final bool isDay;

  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.isDay,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num).toDouble(),
      weatherCode: (current['weathercode'] as num).toInt(),
      isDay: (current['is_day'] ?? 1) == 1,
    );
  }

  /// Description lisible du code météo WMO.
  String get description {
    final c = weatherCode;
    if (c == 0) return 'Ciel dégagé';
    if (c <= 3) return 'Partiellement nuageux';
    if (c == 45 || c == 48) return 'Brouillard';
    if (c >= 51 && c <= 57) return 'Bruine';
    if (c >= 61 && c <= 67) return 'Pluie';
    if (c >= 71 && c <= 77) return 'Neige';
    if (c >= 80 && c <= 82) return 'Averses';
    if (c >= 85 && c <= 86) return 'Averses de neige';
    if (c >= 95) return 'Orage';
    return 'Inconnu';
  }

  String get emoji {
    final c = weatherCode;
    if (c == 0) return isDay ? '☀️' : '🌙';
    if (c <= 3) return '⛅';
    if (c == 45 || c == 48) return '🌫️';
    if (c >= 51 && c <= 67) return '🌧️';
    if (c >= 71 && c <= 77) return '❄️';
    if (c >= 80 && c <= 86) return '🌦️';
    if (c >= 95) return '⛈️';
    return '🌡️';
  }
}
