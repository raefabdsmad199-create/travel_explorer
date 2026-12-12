/// Configuration de l'application.
///
/// La clé REST Countries n'est JAMAIS écrite dans le code : on la passe au
/// lancement avec
///   flutter run --dart-define=RC_API_KEY=ma_cle
class AppConfig {
  static const String restCountriesApiKey =
      String.fromEnvironment('RC_API_KEY');

  static const String restCountriesBaseUrl =
      'https://api.restcountries.com/countries/v5';
  static const String openMeteoBaseUrl = 'https://api.open-meteo.com/v1';
  static const String frankfurterBaseUrl = 'https://api.frankfurter.dev/v1';

  /// Champs demandés à REST Countries (response_fields).
  static const List<String> countryFields = [
    'names.common',
    'codes.alpha_2',
    'flag.url_png',
    'capitals',
    'region',
    'population',
    'currencies',
    'coordinates',
    'area.kilometers',
  ];

  /// Le plan gratuit renvoie au maximum 100 pays par requête.
  static const int pageSize = 100;
  static const int maxPages = 3; // offsets 0, 100, 200
}
