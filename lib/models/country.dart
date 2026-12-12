/// Modèle d'un pays, construit à partir de la réponse REST Countries v5.
class Country {
  final String code; // codes.alpha_2, ex : "TN"
  final String name; // names.common
  final String capital; // capitals[0].name
  final String region;
  final int population;
  final String flagUrl; // flag.url_png
  final String? currencyCode; // currencies[0].code
  final String? currencyName;
  final double? lat;
  final double? lng;
  final double? area; // area.kilometers

  const Country({
    required this.code,
    required this.name,
    required this.capital,
    required this.region,
    required this.population,
    required this.flagUrl,
    this.currencyCode,
    this.currencyName,
    this.lat,
    this.lng,
    this.area,
  });

  bool get hasCoordinates => lat != null && lng != null;

  /// Construit un Country à partir d'un objet de `data.objects`.
  /// Chaque champ est lu de façon défensive : un pays sans capitale ou sans
  /// monnaie (ex : Antarctique) ne doit pas faire planter l'application.
  factory Country.fromJson(Map<String, dynamic> json) {
    final names = json['names'];
    final codes = json['codes'];
    final flag = json['flag'];
    final capitals = json['capitals'];
    final currencies = json['currencies'];
    final coordinates = json['coordinates'];
    final area = json['area'];

    final code = (codes is Map ? codes['alpha_2'] : null)?.toString() ?? '';

    String capital = '—';
    if (capitals is List && capitals.isNotEmpty) {
      final first = capitals.first;
      if (first is Map && first['name'] != null) {
        capital = first['name'].toString();
      } else if (first is String) {
        capital = first;
      }
    }

    String? currencyCode;
    String? currencyName;
    if (currencies is List && currencies.isNotEmpty && currencies.first is Map) {
      currencyCode = currencies.first['code']?.toString();
      currencyName = currencies.first['name']?.toString();
    }

    String flagUrl = (flag is Map ? flag['url_png'] : null)?.toString() ?? '';
    if (flagUrl.isEmpty && code.isNotEmpty) {
      // Les drapeaux sont aussi disponibles sans clé.
      flagUrl =
          'https://flags.restcountries.com/v5/w320/${code.toLowerCase()}.png';
    }

    return Country(
      code: code,
      name: (names is Map ? names['common'] : null)?.toString() ?? 'Inconnu',
      capital: capital,
      region: json['region']?.toString() ?? 'Autre',
      population: _toInt(json['population']),
      flagUrl: flagUrl,
      currencyCode: currencyCode,
      currencyName: currencyName,
      lat: coordinates is Map ? _toDouble(coordinates['lat']) : null,
      lng: coordinates is Map ? _toDouble(coordinates['lng']) : null,
      area: area is Map ? _toDouble(area['kilometers']) : _toDouble(area),
    );
  }

  /// Sérialise dans le même format que l'API : ainsi le cache hors-ligne
  /// peut être relu avec [Country.fromJson].
  Map<String, dynamic> toJson() => {
        'names': {'common': name},
        'codes': {'alpha_2': code},
        'flag': {'url_png': flagUrl},
        'capitals': [
          {'name': capital}
        ],
        'region': region,
        'population': population,
        'currencies': currencyCode == null
            ? []
            : [
                {'code': currencyCode, 'name': currencyName}
              ],
        'coordinates': {'lat': lat, 'lng': lng},
        'area': {'kilometers': area},
      };

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  static double? _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '');
  }
}
