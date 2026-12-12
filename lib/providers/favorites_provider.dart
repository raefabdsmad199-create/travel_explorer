import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

/// Favoris partagés entre Explore, Détail et Mes voyages (SM-03).
class FavoritesProvider extends ChangeNotifier {
  final StorageService _storage;
  Set<String> _codes = {};

  FavoritesProvider(this._storage) {
    _load();
  }

  Set<String> get codes => Set.unmodifiable(_codes);
  bool isFavorite(String code) => _codes.contains(code);

  Future<void> _load() async {
    _codes = await _storage.loadFavorites();
    notifyListeners();
  }

  Future<void> toggle(String code) async {
    if (!_codes.remove(code)) _codes.add(code);
    notifyListeners(); // mise à jour instantanée de tous les écrans
    await _storage.saveFavorites(_codes);
  }
}
