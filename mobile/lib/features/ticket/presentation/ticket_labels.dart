import 'package:mobile/core/l10n/generated/app_localizations.dart';

String ticketStatusLabel(AppLocalizations strings, String status) {
  return switch (status) {
    'WAITING' => strings.statusWaiting,
    'CALLED' => strings.statusCalled,
    'SERVING' => strings.statusServing,
    'COMPLETED' => strings.statusCompleted,
    'CANCELLED' => strings.statusCancelled,
    'NO_SHOW' => strings.statusNoShow,
    _ => strings.statusExpired,
  };
}

String confidenceLabel(AppLocalizations strings, String confidence) {
  return switch (confidence) {
    'high' => strings.confidenceHigh,
    'medium' => strings.confidenceMedium,
    _ => strings.confidenceLow,
  };
}
