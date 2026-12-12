import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Bonus : mode clair / sombre, mémorisé.
class ThemeProvider extends ChangeNotifier {
  final StorageService _storage;
  bool _isDark = false;

  ThemeProvider(this._storage) {
    _storage.loadDarkMode().then((v) {
      _isDark = v;
      notifyListeners();
    });
  }

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  void toggle() {
    _isDark = !_isDark;
    notifyListeners();
    _storage.saveDarkMode(_isDark);
  }
}
