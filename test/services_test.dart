import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_explorer/services/api_exception.dart';
import 'package:travel_explorer/services/countries_service.dart';
import 'package:travel_explorer/services/currency_service.dart';

Map<String, dynamic> _country(String code) => {
      'names': {'common': 'Country $code'},
      'codes': {'alpha_2': code},
      'capitals': [
        {'name': 'Capital $code'}
      ],
      'region': 'Europe',
      'population': 1,
    };

void main() {
  group('CountriesService', () {
    test('charge plusieurs pages tant que meta.more est vrai', () async {
      final offsets = <String>[];
      final client = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer test-key');
        final offset = request.url.queryParameters['offset']!;
        offsets.add(offset);
        final more = offset == '0';
        return http.Response(
          jsonEncode({
            'data': {
              'objects': [_country(offset == '0' ? 'AA' : 'BB')],
              'meta': {'more': more},
            }
          }),
          200,
        );
      });
      final service = CountriesService(client: client, apiKey: 'test-key');
      final result = await service.fetchAllCountries();
      expect(result.map((c) => c.code), ['AA', 'BB']);
      expect(offsets, ['0', '100']);
    });

    test('sans clé : erreur missingKey et aucune requête envoyée', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      });
      final service = CountriesService(client: client, apiKey: '');
      await expectLater(
        service.fetchAllCountries(),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.missingKey)),
      );
      expect(calls, 0);
    });

    test('401 -> invalidKey, non relançable', () async {
      final client = MockClient((_) async => http.Response('nope', 401));
      final service = CountriesService(client: client, apiKey: 'bad');
      try {
        await service.fetchAllCountries();
        fail('devrait lever une exception');
      } on ApiException catch (e) {
        expect(e.type, ApiErrorType.invalidKey);
        expect(e.canRetry, isFalse);
      }
    });

    test('429 -> quotaReached, 500 -> apiDown', () async {
      for (final entry in {
        429: ApiErrorType.quotaReached,
        503: ApiErrorType.apiDown,
      }.entries) {
        final client =
            MockClient((_) async => http.Response('err', entry.key));
        final service = CountriesService(client: client, apiKey: 'k');
        await expectLater(
          service.fetchAllCountries(),
          throwsA(isA<ApiException>()
              .having((e) => e.type, 'type', entry.value)),
        );
      }
    });

    test('liste vide -> emptyResult', () async {
      final client = MockClient((_) async => http.Response(
          jsonEncode({
            'data': {'objects': [], 'meta': {'more': false}}
          }),
          200));
      final service = CountriesService(client: client, apiKey: 'k');
      await expectLater(
        service.fetchAllCountries(),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.emptyResult)),
      );
    });

    test('pas de réseau -> noInternet', () async {
      final client = MockClient((_) async => throw http.ClientException('offline'));
      final service = CountriesService(client: client, apiKey: 'k');
      await expectLater(
        service.fetchAllCountries(),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.noInternet)),
      );
    });
  });

  group('CurrencyService', () {
    MockClient frankfurter() => MockClient((request) async {
          if (request.url.path.endsWith('/currencies')) {
            return http.Response(
                jsonEncode({'EUR': 'Euro', 'USD': 'US Dollar'}), 200);
          }
          return http.Response(
              jsonEncode({
                'amount': 1.0,
                'base': 'EUR',
                'rates': {'USD': 1.1}
              }),
              200);
        });

    test('renvoie le taux de change', () async {
      final service = CurrencyService(client: frankfurter());
      expect(await service.getRate('EUR', 'USD'), 1.1);
    });

    test('monnaie non supportée (TND) -> erreur claire, sans appel /latest',
        () async {
      var latestCalls = 0;
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/latest')) latestCalls++;
        return http.Response(jsonEncode({'EUR': 'Euro'}), 200);
      });
      final service = CurrencyService(client: client);
      await expectLater(
        service.getRate('EUR', 'TND'),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.unsupportedCurrency)),
      );
      expect(latestCalls, 0);
    });
  });
}
