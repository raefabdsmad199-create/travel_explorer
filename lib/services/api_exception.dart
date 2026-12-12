/// Types d'erreurs réseau gérés par l'application (exigence DH-03).
enum ApiErrorType {
  noInternet,
  apiDown,
  emptyResult,
  invalidKey,
  quotaReached,
  missingKey,
  unsupportedCurrency,
  unknown,
}

class ApiException implements Exception {
  final ApiErrorType type;
  final String? details;

  const ApiException(this.type, [this.details]);

  /// Si vrai, on propose un bouton « Réessayer ». On ne relance jamais
  /// automatiquement une 400/401 (risque de désactivation du compte).
  bool get canRetry =>
      type == ApiErrorType.noInternet ||
      type == ApiErrorType.apiDown ||
      type == ApiErrorType.emptyResult ||
      type == ApiErrorType.unknown;

  String get message {
    switch (type) {
      case ApiErrorType.noInternet:
        return 'Pas de connexion internet. Vérifiez votre réseau.';
      case ApiErrorType.apiDown:
        return 'Le service est indisponible pour le moment.';
      case ApiErrorType.emptyResult:
        return 'Aucun résultat renvoyé par le service.';
      case ApiErrorType.invalidKey:
        return 'Clé API invalide ou refusée (vérifiez aussi les origines autorisées).';
      case ApiErrorType.quotaReached:
        return 'Quota de requêtes atteint. Réessayez plus tard.';
      case ApiErrorType.missingKey:
        return 'Aucune clé API fournie. Lancez l\'app avec '
            '--dart-define=RC_API_KEY=votre_cle';
      case ApiErrorType.unsupportedCurrency:
        return 'Cette monnaie n\'est pas prise en charge par Frankfurter.';
      case ApiErrorType.unknown:
        return 'Une erreur inattendue est survenue.';
    }
  }

  /// Traduit un code HTTP en erreur métier.
  static ApiException fromStatus(int status, [String? body]) {
    if (status == 401 || status == 403) {
      return ApiException(ApiErrorType.invalidKey, body);
    }
    if (status == 429) return ApiException(ApiErrorType.quotaReached, body);
    if (status >= 500) return ApiException(ApiErrorType.apiDown, body);
    return ApiException(ApiErrorType.unknown, 'HTTP $status');
  }

  @override
  String toString() => 'ApiException($type, $details)';
}
