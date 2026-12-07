import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Turns a failure's message into words for the user.
///
/// The network layer reports transport failures as tokens (`errorOnConnectivity`,
/// `dioNotFound`, …) rather than sentences; those are translated here. A message the server wrote
/// itself is shown as it is.
abstract final class ErrorText {
  /// Token a session that ended carries, e.g. on the sign-in page after a forced logout.
  static const sessionExpired = 'sessionExpired';

  static String of(AppLocalizations l, String message, {String? unauthorized}) => switch (message) {
    'errorOnConnectivity' => l.errorNoInternet,
    'errorOnConnectionTimeout' || 'errorOnSendTimeout' || 'errorOnReceiveTimeout' => l.errorTimeout,
    'dioUnauthorized' => unauthorized ?? l.errorSessionExpired,
    sessionExpired => l.errorSessionExpired,
    'errorOfflineNoData' => l.errorOfflineNoData,
    'leaveDatesInvalid' => l.leaveDatesInvalid,
    'leaveReasonRequired' => l.leaveReasonRequired,
    'offlineLoginUnavailable' => l.offlineLoginUnavailable,
    'offlineLoginWrongPassword' => l.offlineLoginWrongPassword,
    'offlineLoginExpired' => l.offlineLoginExpired,
    'offlineLoginLocked' => l.offlineLoginLocked,
    'syncBlocked' => l.syncErrorBlocked,
    'syncMissingServerId' => l.syncErrorMissingId,
    'syncRejected' => l.syncErrorRejected,
    'dioForbidden' => l.errorForbidden,
    'dioNotFound' => l.errorNotFound,
    'dioTooManyRequests' => l.errorTooManyRequests,
    'dioInternalServerError' || 'dioBadGateway' || 'dioServiceUnavailable' || 'dioGatewayTimeout' => l.errorServer,
    String m when m.startsWith('dio') || m.isEmpty => l.somethingWentWrong,
    _ => message,
  };

  static String ofFailure(AppLocalizations l, Failure failure, {String? unauthorized}) =>
      of(l, failure.message, unauthorized: unauthorized);
}
