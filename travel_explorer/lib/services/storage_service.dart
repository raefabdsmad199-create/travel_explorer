import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';
import '../models/trip.dart';

/// Persistance locale avec shared_preferences (exigence PE-02).
class StorageService {
  static const _favoritesKey = 'favorites';
  static const _tripsKey = 'trips';
  static const _countriesCacheKey = 'countries_cache';
  static const _countriesCacheDateKey = 'countries_cache_date';
  static const _darkModeKey = 'dark_mode';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // --- Favoris ---
  Future<Set<String>> loadFavorites() async =>
      ((await _prefs).getStringList(_favoritesKey) ?? []).toSet();

  Future<void> saveFavorites(Set<String> codes) async =>
      (await _prefs).setStringList(_favoritesKey, codes.toList());

  // --- Voyages ---
  Future<List<Trip>> loadTrips() async {
    final raw = (await _prefs).getString(_tripsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Trip.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // données corrompues : on repart de zéro
    }
  }

  Future<void> saveTrips(List<Trip> trips) async => (await _prefs)
      .setString(_tripsKey, jsonEncode(trips.map((t) => t.toJson()).toList()));

  // --- Cache hors-ligne de la liste des pays (bonus) ---
  Future<void> cacheCountries(List<Country> countries) async {
    final prefs = await _prefs;
    await prefs.setString(_countriesCacheKey,
        jsonEncode(countries.map((c) => c.toJson()).toList()));
    await prefs.setString(
        _countriesCacheDateKey, DateTime.now().toIso8601String());
  }

  Future<({List<Country> countries, DateTime? date})?>
      loadCachedCountries() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_countriesCacheKey);
    if (raw == null) return null;
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => Country.fromJson(e as Map<String, dynamic>))
          .toList();
      final date =
          DateTime.tryParse(prefs.getString(_countriesCacheDateKey) ?? '');
      return (countries: list, date: date);
    } catch (_) {
      return null;
    }
  }

  // --- Thème ---
  Future<bool> loadDarkMode() async =>
      (await _prefs).getBool(_darkModeKey) ?? false;

  Future<void> saveDarkMode(bool value) async =>
      (await _prefs).setBool(_darkModeKey, value);
}
