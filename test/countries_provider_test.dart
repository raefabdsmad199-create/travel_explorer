import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_explorer/providers/countries_provider.dart';
import 'package:travel_explorer/services/countries_service.dart';
import 'package:travel_explorer/services/storage_service.dart';

Map<String, dynamic> _c(String code, String name, String region, int pop) => {
      'names': {'common': name},
      'codes': {'alpha_2': code},
      'capitals': [
        {'name': '$name City'}
      ],
      'region': region,
      'population': pop,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<CountriesProvider> buildProvider() async {
    final client = MockClient((_) async => http.Response(
        jsonEncode({
          'data': {
            'objects': [
              _c('FR', 'France', 'Europe', 68),
              _c('TN', 'Tunisia', 'Africa', 12),
              _c('DE', 'Germany', 'Europe', 84),
            ],
            'meta': {'more': false}
          }
        }),
        200));
    final p = CountriesProvider(
        CountriesService(client: client, apiKey: 'k'), StorageService());
    // laisse le chargement initial se terminer
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return p;
  }

  test('recherche, filtre par région et tri', () async {
    final p = await buildProvider();
    expect(p.allCountries.length, 3);

    p.setSearchQuery('tun');
    expect(p.filteredCountries.map((c) => c.code), ['TN']);

    p.setSearchQuery('');
    p.setRegion('Europe');
    p.setSortOption(SortOption.populationDesc);
    expect(p.filteredCountries.map((c) => c.code), ['DE', 'FR']);

    p.setRegion(null);
    p.setSortOption(SortOption.nameAsc);
    expect(p.filteredCountries.first.name, 'France');
    expect(p.regions, ['Africa', 'Europe']);
  });
}
