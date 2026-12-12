import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../services/storage_service.dart';

/// Voyages planifiés, persistés avec shared_preferences (PE-01, PE-02).
class TripsProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Trip> _trips = [];

  TripsProvider(this._storage) {
    _load();
  }

  /// Triés par date de départ.
  List<Trip> get trips =>
      List.unmodifiable([..._trips]..sort((a, b) => a.startDate.compareTo(b.startDate)));

  Trip? findById(String id) {
    for (final t in _trips) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> _load() async {
    _trips = await _storage.loadTrips();
    notifyListeners();
  }

  Future<void> addTrip(Trip trip) async {
    _trips.add(trip);
    notifyListeners();
    await _storage.saveTrips(_trips);
  }

  Future<void> updateTrip(Trip trip) async {
    final i = _trips.indexWhere((t) => t.id == trip.id);
    if (i == -1) return;
    _trips[i] = trip;
    notifyListeners();
    await _storage.saveTrips(_trips);
  }

  Future<void> removeTrip(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _storage.saveTrips(_trips);
  }
}
