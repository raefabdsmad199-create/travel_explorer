import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/countries_service.dart';
import '../services/storage_service.dart';

enum SortOption { nameAsc, nameDesc, populationDesc, populationAsc }

extension SortOptionLabel on SortOption {
  String get label {
    switch (this) {
      case SortOption.nameAsc:
        return 'Nom (A → Z)';
      case SortOption.nameDesc:
        return 'Nom (Z → A)';
      case SortOption.populationDesc:
        return 'Population (décroissante)';
      case SortOption.populationAsc:
        return 'Population (croissante)';
    }
  }
}

/// Gère la liste des pays et l'état recherche / filtre / tri (SM-01).
class CountriesProvider extends ChangeNotifier {
  final CountriesService _service;
  final StorageService _storage;

  /// Durée pendant laquelle le cache est jugé « frais » : au démarrage
  /// (ou après un hot restart) on ne consomme pas de quota si le cache a
  /// moins de 24 h. Le pull-to-refresh force toujours un appel réseau.
  static const cacheMaxAge = Duration(hours: 24);

  CountriesProvider(this._service, this._storage) {
    loadCountries();
  }

  List<Country> _countries = [];
  bool _isLoading = false;
  ApiException? _error;
  bool _isFromCache = false;
  DateTime? _cacheDate;

  String _searchQuery = '';
  String? _selectedRegion; // null = toutes les régions
  SortOption _sortOption = SortOption.nameAsc;

  // ---------- Getters ----------
  List<Country> get allCountries => List.unmodifiable(_countries);
  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  bool get isFromCache => _isFromCache;
  DateTime? get cacheDate => _cacheDate;
  String get searchQuery => _searchQuery;
  String? get selectedRegion => _selectedRegion;
  SortOption get sortOption => _sortOption;

  List<String> get regions {
    final set = _countries.map((c) => c.region).toSet().toList()..sort();
    return set;
  }

  /// Liste visible : recherche + filtre région + tri.
  List<Country> get filteredCountries {
    final q = _searchQuery.trim().toLowerCase();
    final result = _countries.where((c) {
      final matchesRegion =
          _selectedRegion == null || c.region == _selectedRegion;
      final matchesSearch = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.capital.toLowerCase().contains(q);
      return matchesRegion && matchesSearch;
    }).toList();

    switch (_sortOption) {
      case SortOption.nameAsc:
        result.sort((a, b) => a.name.compareTo(b.name));
      case SortOption.nameDesc:
        result.sort((a, b) => b.name.compareTo(a.name));
      case SortOption.populationDesc:
        result.sort((a, b) => b.population.compareTo(a.population));
      case SortOption.populationAsc:
        result.sort((a, b) => a.population.compareTo(b.population));
    }
    return result;
  }

  Country? findByCode(String code) {
    for (final c in _countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  // ---------- Actions ----------
  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setRegion(String? region) {
    _selectedRegion = region;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  /// Chargement initial : cache frais d'abord, réseau sinon.
  Future<void> loadCountries() async {
    final cached = await _storage.loadCachedCountries();
    if (cached != null &&
        cached.countries.isNotEmpty &&
        cached.date != null &&
        DateTime.now().difference(cached.date!) < cacheMaxAge) {
      _countries = cached.countries;
      _isFromCache = true;
      _cacheDate = cached.date;
      _error = null;
      notifyListeners();
      return;
    }
    await refresh();
  }

  /// Appel réseau (pull-to-refresh et bouton Réessayer).
  Future<void> refresh() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final countries = await _service.fetchAllCountries();
      _countries = countries;
      _isFromCache = false;
      _cacheDate = DateTime.now();
      await _storage.cacheCountries(countries);
    } on ApiException catch (e) {
      _error = e;
      await _fallbackToCache();
    } catch (e) {
      _error = ApiException(ApiErrorType.unknown, e.toString());
      await _fallbackToCache();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mode hors-ligne : si le réseau échoue, on affiche la dernière liste.
  Future<void> _fallbackToCache() async {
    if (_countries.isNotEmpty) {
      _isFromCache = true;
      return;
    }
    final cached = await _storage.loadCachedCountries();
    if (cached != null && cached.countries.isNotEmpty) {
      _countries = cached.countries;
      _isFromCache = true;
      _cacheDate = cached.date;
    }
  }
}
