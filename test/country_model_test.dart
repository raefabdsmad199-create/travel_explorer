import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/models/trip.dart';
import 'package:travel_explorer/models/weather.dart';

void main() {
  group('Country.fromJson', () {
    test('lit un objet REST Countries v5 complet', () {
      final c = Country.fromJson({
        'names': {'common': 'Tunisia'},
        'codes': {'alpha_2': 'TN'},
        'flag': {'url_png': 'https://flags.example/tn.png'},
        'capitals': [
          {'name': 'Tunis'}
        ],
        'region': 'Africa',
        'population': 11818618,
        'currencies': [
          {'code': 'TND', 'name': 'Tunisian dinar'}
        ],
        'coordinates': {'lat': 34, 'lng': 9},
        'area': {'kilometers': 163610},
      });
      expect(c.name, 'Tunisia');
      expect(c.code, 'TN');
      expect(c.capital, 'Tunis');
      expect(c.population, 11818618);
      expect(c.currencyCode, 'TND');
      expect(c.lat, 34.0);
      expect(c.area, 163610.0);
      expect(c.hasCoordinates, isTrue);
    });

    test('supporte les champs manquants sans planter', () {
      final c = Country.fromJson({
        'names': {'common': 'Antarctica'},
        'codes': {'alpha_2': 'AQ'},
        'capitals': [],
        'currencies': [],
      });
      expect(c.capital, '—');
      expect(c.currencyCode, isNull);
      expect(c.hasCoordinates, isFalse);
      expect(c.flagUrl, contains('/aq.png')); // URL de drapeau de secours
    });

    test('toJson puis fromJson redonne le même pays (cache hors-ligne)', () {
      const original = Country(
        code: 'FR',
        name: 'France',
        capital: 'Paris',
        region: 'Europe',
        population: 68000000,
        flagUrl: 'x.png',
        currencyCode: 'EUR',
        currencyName: 'Euro',
        lat: 46,
        lng: 2,
        area: 551695,
      );
      final copy = Country.fromJson(original.toJson());
      expect(copy.name, original.name);
      expect(copy.capital, original.capital);
      expect(copy.currencyCode, original.currencyCode);
      expect(copy.lat, original.lat);
      expect(copy.area, original.area);
    });
  });

  group('Trip', () {
    test('compte les jours bornes incluses et calcule le budget', () {
      final t = Trip(
        id: '1',
        countryCode: 'TN',
        countryName: 'Tunisia',
        flagUrl: '',
        startDate: DateTime(2027, 7, 1),
        endDate: DateTime(2027, 7, 10),
        dailyBudget: 50,
      );
      expect(t.days, 10);
      expect(t.totalBudget, 500);
      final copy = Trip.fromJson(t.toJson());
      expect(copy.days, 10);
      expect(copy.dailyBudget, 50);
    });
  });

  test('Weather.fromJson lit current_weather', () {
    final w = Weather.fromJson({
      'current_weather': {
        'temperature': 18.4,
        'windspeed': 12,
        'weathercode': 0,
        'is_day': 1,
      }
    });
    expect(w.temperature, 18.4);
    expect(w.description, 'Ciel dégagé');
  });
}
