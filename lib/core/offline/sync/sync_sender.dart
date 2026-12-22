import 'package:dio/dio.dart';
import 'package:gbserp/core/error/api_failure.dart';
import 'package:gbserp/core/network/api_client.dart';

/// What happened to one change sent to the server.
sealed class SyncOutcome {
  const SyncOutcome();
}

/// The server has it. [serverId] is the `data.id` of the answer, for a create.
class SyncDone extends SyncOutcome {
  final String? serverId;
  const SyncDone(this.serverId);
}

/// It did not get through — no network, a timeout, a busy or broken server (408, 429, 5xx).
/// Sending it again later may work.
class SyncRetryLater extends SyncOutcome {
  final String reason;

  /// No network at all: the run stops instead of trying the changes behind it.
  final bool offline;

  const SyncRetryLater(this.reason, {this.offline = false});
}

/// The session is gone (401 after the refresh was tried). Nothing more is sent until the user
/// signs in again; the change itself is fine and stays in line.
class SyncSignedOut extends SyncOutcome {
  const SyncSignedOut();
}

/// The server turned it down (400, 403, 404, 409, 422 …). Sending it again as it is will fail the
/// same way, so it is set aside for the user.
class SyncRejected extends SyncOutcome {
  final String reason;
  const SyncRejected(this.reason);
}

/// Sends one queued change through the app's [ApiClient] — so it carries the same token, refresh,
/// device headers and logging as every other request — and sorts the answer into a [SyncOutcome].
/// Sends a queued change some other way than the REST API — e.g. an Odoo order. Gets the change's
/// body and operation id; answers like [SyncSender.send].
typedef SyncHandler = Future<SyncOutcome> Function(Object? body, String operationId);

class SyncSender {
  SyncSender(this._apiClient);

  final ApiClient _apiClient;
  final _handlers = <String, SyncHandler>{};

  /// Changes queued with [endpoint] go to [handler] instead of the REST API. Endpoints made up for
  /// this start with a scheme of their own, e.g. `odoo:sale.order/save`.
  void register(String endpoint, SyncHandler handler) => _handlers[endpoint] = handler;

  Future<SyncOutcome> send({
    required String method,
    required String endpoint,
    required Object? body,
    required String operationId,
  }) async {
    if (_handlers[endpoint] case final handler?) {
      try {
        return await handler(body, operationId);
      } catch (e) {
        return SyncRetryLater(e.toString());
      }
    }
    try {
      final response = await _apiClient.dio.request<dynamic>(
        endpoint,
        data: body,
        options: Options(method: method, headers: {'Idempotency-Key': operationId}),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final rejection = rejectionOf(data, 'syncRejected');
        // `success` missing altogether is taken as fine: not every endpoint wraps its answer.
        if (rejection != null && data.containsKey('success')) return SyncRejected(rejection.message);
        return SyncDone(_idOf(data['data']));
      }
      return const SyncDone(null);
    } on DioException catch (e) {
      if (isConnectionError(e)) {
        final offline = e.type == DioExceptionType.connectionError;
        return SyncRetryLater(offline ? 'errorOnConnectivity' : 'errorOnConnectionTimeout', offline: offline);
      }

      final status = e.response?.statusCode;
      final message = serverMessageOf(e) ?? e.message ?? 'syncRejected';
      if (status == 401) return const SyncSignedOut();
      if (status == null || status == 408 || status == 429 || status >= 500) return SyncRetryLater(message);
      return SyncRejected(message);
    } catch (e) {
      return SyncRetryLater(e.toString());
    }
  }

  /// `data.id`, or `data.uuid`, as text.
  static String? _idOf(Object? data) {
    if (data is! Map) return null;
    final id = data['id'] ?? data['uuid'];
    return id?.toString();
  }
}
