import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_explorer/main.dart';
import 'package:travel_explorer/providers/countries_provider.dart';
import 'package:travel_explorer/providers/favorites_provider.dart';
import 'package:travel_explorer/providers/theme_provider.dart';
import 'package:travel_explorer/providers/travel_info_provider.dart';
import 'package:travel_explorer/providers/trips_provider.dart';
import 'package:travel_explorer/services/countries_service.dart';
import 'package:travel_explorer/services/currency_service.dart';
import 'package:travel_explorer/services/storage_service.dart';
import 'package:travel_explorer/services/weather_service.dart';

/// Faux serveur qui répond pour les 3 API.
final _fakeApi = MockClient((request) async {
  final host = request.url.host;
  if (host.contains('restcountries')) {
    return http.Response(
        jsonEncode({
          'data': {
            'objects': [
              {
                'names': {'common': 'France'},
                'codes': {'alpha_2': 'FR'},
                'capitals': [
                  {'name': 'Paris'}
                ],
                'region': 'Europe',
                'population': 68000000,
                'currencies': [
                  {'code': 'EUR', 'name': 'Euro'}
                ],
                'coordinates': {'lat': 46, 'lng': 2},
                'area': {'kilometers': 551695},
              },
              {
                'names': {'common': 'Tunisia'},
                'codes': {'alpha_2': 'TN'},
                'capitals': [
                  {'name': 'Tunis'}
                ],
                'region': 'Africa',
                'population': 12000000,
                'currencies': [
                  {'code': 'TND', 'name': 'Tunisian dinar'}
                ],
                'coordinates': {'lat': 34, 'lng': 9},
              },
            ],
            'meta': {'more': false}
          }
        }),
        200);
  }
  if (host.contains('open-meteo')) {
    return http.Response(
        jsonEncode({
          'current_weather': {
            'temperature': 21.5,
            'windspeed': 10,
            'weathercode': 1,
            'is_day': 1
          }
        }),
        200);
  }
  if (request.url.path.endsWith('/currencies')) {
    return http.Response(jsonEncode({'EUR': 'Euro', 'USD': 'US Dollar'}), 200);
  }
  return http.Response(
      jsonEncode({
        'rates': {'EUR': 0.9}
      }),
      200);
});

Widget _app() {
  final storage = StorageService();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
          create: (_) => CountriesProvider(
              CountriesService(client: _fakeApi, apiKey: 'k'), storage)),
      ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
      ChangeNotifierProvider(create: (_) => TripsProvider(storage)),
      ChangeNotifierProvider(
          create: (_) => TravelInfoProvider(WeatherService(client: _fakeApi),
              CurrencyService(client: _fakeApi))),
      ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
    ],
    child: const TravelExplorerApp(),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Explore -> Détail -> favori visible dans Mes voyages',
      (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('France'), findsOneWidget);
    expect(find.text('Tunisia'), findsOneWidget);

    // Recherche
    await tester.enterText(find.byType(TextField).first, 'tun');
    await tester.pumpAndSettle();
    expect(find.text('France'), findsNothing);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    // Ouvrir le détail de la France
    await tester.tap(find.text('France'));
    await tester.pumpAndSettle();
    expect(find.text('Paris'), findsWidgets);
    expect(find.textContaining('21.5'), findsOneWidget); // météo

    // Favori depuis le détail
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsWidgets);

    // Retour et onglet Mes voyages > Favoris
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes voyages').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('France'), findsWidgets);
  });

  testWidgets('Détail d\'un pays en TND : message monnaie non supportée',
      (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tunisia'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
        find.textContaining('pas prise en charge'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('pas prise en charge'), findsOneWidget);
  });
}
