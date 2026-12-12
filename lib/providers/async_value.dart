import '../services/api_exception.dart';

/// Petit état asynchrone réutilisable : chargement, données ou erreur.
class AsyncValue<T> {
  final bool isLoading;
  final T? data;
  final ApiException? error;

  const AsyncValue.loading()
      : isLoading = true,
        data = null,
        error = null;
  const AsyncValue.data(T this.data)
      : isLoading = false,
        error = null;
  const AsyncValue.error(ApiException this.error)
      : isLoading = false,
        data = null;
}
