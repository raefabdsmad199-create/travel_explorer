import 'package:flutter/material.dart';

import '../services/api_exception.dart';

/// Message d'erreur + bouton Réessayer (DH-03).
class ErrorView extends StatelessWidget {
  final ApiException error;
  final VoidCallback? onRetry;
  final bool compact;

  const ErrorView({
    super.key,
    required this.error,
    this.onRetry,
    this.compact = false,
  });

  IconData get _icon {
    switch (error.type) {
      case ApiErrorType.noInternet:
        return Icons.wifi_off;
      case ApiErrorType.invalidKey:
      case ApiErrorType.missingKey:
        return Icons.vpn_key_off;
      case ApiErrorType.quotaReached:
        return Icons.hourglass_bottom;
      case ApiErrorType.emptyResult:
        return Icons.search_off;
      case ApiErrorType.unsupportedCurrency:
        return Icons.currency_exchange;
      default:
        return Icons.cloud_off;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final retry = onRetry != null && error.canRetry
        ? FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          )
        : null;

    if (compact) {
      return Row(
        children: [
          Icon(_icon, color: theme.colorScheme.error),
          const SizedBox(width: 12),
          Expanded(child: Text(error.message)),
          if (retry != null) ...[const SizedBox(width: 8), retry],
        ],
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (retry != null) ...[const SizedBox(height: 20), retry],
          ],
        ),
      ),
    );
  }
}
