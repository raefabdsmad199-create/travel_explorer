import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/api_exception.dart';
import '../services/currency_service.dart';
import '../services/weather_service.dart';
import 'async_value.dart';

/// Données des API chaînées (DH-05) : météo et taux de change.
/// Les résultats sont gardés en mémoire pour ne pas rappeler l'API
/// à chaque ouverture du même pays.
class TravelInfoProvider extends ChangeNotifier {
  final WeatherService _weatherService;
  final CurrencyService _currencyService;

  TravelInfoProvider(this._weatherService, this._currencyService);

  final Map<String, AsyncValue<Weather>> _weather = {};
  final Map<String, AsyncValue<double>> _rates = {};
  AsyncValue<List<String>>? _currencies;

  // ---------- Météo ----------
  AsyncValue<Weather>? weatherFor(String countryCode) => _weather[countryCode];

  Future<void> loadWeather(Country country, {bool force = false}) async {
    if (!country.hasCoordinates) return;
    final current = _weather[country.code];
    if (!force && current != null && current.error == null) return;

    _weather[country.code] = const AsyncValue.loading();
    notifyListeners();
    try {
      final w =
          await _weatherService.fetchCurrentWeather(country.lat!, country.lng!);
      _weather[country.code] = AsyncValue.data(w);
    } on ApiException catch (e) {
      _weather[country.code] = AsyncValue.error(e);
    } catch (e) {
      _weather[country.code] =
          AsyncValue.error(ApiException(ApiErrorType.unknown, '$e'));
    }
    notifyListeners();
  }

  // ---------- Monnaies ----------
  /// Liste des codes de monnaie supportés (pour les menus déroulants).
  AsyncValue<List<String>>? get supportedCurrencies => _currencies;

  Future<void> loadSupportedCurrencies({bool force = false}) async {
    if (!force && _currencies?.data != null) return;
    if (_currencies?.isLoading == true) return;
    _currencies = const AsyncValue.loading();
    notifyListeners();
    try {
      final map = await _currencyService.supportedCurrencies();
      _currencies = AsyncValue.data(map.keys.toList()..sort());
    } on ApiException catch (e) {
      _currencies = AsyncValue.error(e);
    }
    notifyListeners();
  }

  static String _rateKey(String from, String to) => '$from->$to';

  AsyncValue<double>? rate(String from, String to) =>
      _rates[_rateKey(from, to)];

  Future<void> loadRate(String from, String to, {bool force = false}) async {
    final key = _rateKey(from, to);
    final current = _rates[key];
    if (!force && current != null && !current.isLoading && current.error == null) {
      return;
    }
    if (current?.isLoading == true) return;

    _rates[key] = const AsyncValue.loading();
    notifyListeners();
    try {
      final r = await _currencyService.getRate(from, to);
      _rates[key] = AsyncValue.data(r);
    } on ApiException catch (e) {
      _rates[key] = AsyncValue.error(e);
    } catch (e) {
      _rates[key] = AsyncValue.error(ApiException(ApiErrorType.unknown, '$e'));
    }
    notifyListeners();
  }

  /// Convertit un montant si le taux est déjà chargé, sinon null.
  double? convert(double amount, String from, String to) {
    final r = rate(from, to)?.data;
    return r == null ? null : amount * r;
  }
}
