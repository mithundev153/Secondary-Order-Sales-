import 'package:dio/dio.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/common/models/api_response.dart';
import 'package:secondary_sales/core/error/api_failure.dart';
import 'package:secondary_sales/core/error/exceptions.dart';
import 'package:secondary_sales/core/network/api_client.dart';

/// What every remote datasource shares: one call per HTTP verb that sends the request, unwraps the
/// `{ success, data, error, meta }` envelope and hands back typed data — or throws the right
/// exception, which `guard` (in the repository) turns into a `Failure`.
///
/// ```dart
/// class OrderRemoteDataSourceImpl extends BaseRemoteDataSource implements OrderRemoteDataSource {
///   OrderRemoteDataSourceImpl({required ApiClient apiClient}) : super(apiClient);
///
///   @override
///   Future<OrderModel> getOrder(int id) =>
///       get(ApiEndpoints.order(id), parse: (data) => OrderModel.fromJson(asMap(data)));
///
///   @override
///   Future<Paged<OrderModel>> getOrders({required int page}) =>
///       getPaged(ApiEndpoints.orders, page: page, item: OrderModel.fromJson);
/// }
/// ```
///
/// Thrown:
/// - [NetworkException] — no connection or a timeout (the message is a token such as
///   `errorOnConnectivity`; `ErrorText` turns it into words);
/// - [DeviceOtpRequiredException] — the server wants this device verified first;
/// - [ServerException] — anything else, with the server's own message when it sent one.
abstract class BaseRemoteDataSource {
  BaseRemoteDataSource(this.apiClient);

  final ApiClient apiClient;

  Dio get _dio => apiClient.dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Object? data) parse,
    String fallbackMessage = 'Could not load the data',
  }) => _send(() => _dio.get<dynamic>(path, queryParameters: query), parse, fallbackMessage);

  Future<T> post<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) parse,
    String fallbackMessage = 'Could not save',
  }) => _send(() => _dio.post<dynamic>(path, data: body, queryParameters: query), parse, fallbackMessage);

  Future<T> put<T>(
    String path, {
    Object? body,
    required T Function(Object? data) parse,
    String fallbackMessage = 'Could not save',
  }) => _send(() => _dio.put<dynamic>(path, data: body), parse, fallbackMessage);

  Future<T> patch<T>(
    String path, {
    Object? body,
    required T Function(Object? data) parse,
    String fallbackMessage = 'Could not save',
  }) => _send(() => _dio.patch<dynamic>(path, data: body), parse, fallbackMessage);

  Future<T> delete<T>(
    String path, {
    Object? body,
    required T Function(Object? data) parse,
    String fallbackMessage = 'Could not delete',
  }) => _send(() => _dio.delete<dynamic>(path, data: body), parse, fallbackMessage);

  /// A page of a paged list: sends `page` and `per_page` with [query], and reads `meta`
  /// (`total`, `page`, `per_page`) to tell whether more pages follow.
  Future<Paged<T>> getPaged<T>(
    String path, {
    required int page,
    int perPage = 20,
    Map<String, dynamic>? query,
    required T Function(Map<String, dynamic> json) item,
    String fallbackMessage = 'Could not load the list',
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: {...?query, 'page': page, 'per_page': perPage},
      );
      final api = _envelope(response.data, fallbackMessage);
      final items = asList(api.data).map(item).toList();
      final meta = api.meta;

      return Paged(
        items: items,
        page: meta?.page ?? page,
        perPage: meta?.perPage ?? perPage,
        total: meta?.total ?? items.length,
        // Without meta, a full page is taken to mean there may be another.
        hasMore: meta != null ? meta.hasNextPage : items.length >= perPage,
      );
    } on DioException catch (e) {
      throw _fromDio(e, fallbackMessage);
    }
  }

  /// [data] as a JSON object; empty when it is anything else.
  static Map<String, dynamic> asMap(Object? data) => data is Map<String, dynamic> ? data : const {};

  /// [data] as a list of JSON objects, skipping anything that isn't one.
  static List<Map<String, dynamic>> asList(Object? data) =>
      data is List ? data.whereType<Map<String, dynamic>>().toList() : const [];

  Future<T> _send<T>(
    Future<Response<dynamic>> Function() call,
    T Function(Object? data) parse,
    String fallbackMessage,
  ) async {
    try {
      final response = await call();
      final api = _envelope(response.data, fallbackMessage);
      return parse(api.data);
    } on DioException catch (e) {
      throw _fromDio(e, fallbackMessage);
    }
  }

  /// The response body as an [ApiResponse]; throws when it is not one or says `success: false`.
  ApiResponse<Object?> _envelope(Object? body, String fallbackMessage) {
    if (body is! Map<String, dynamic>) throw ServerException(fallbackMessage);

    final api = ApiResponse<Object?>.fromJson(body, (data) => data);
    if (api.success != true) {
      throw _fromApiError(api.error?.message ?? api.message, api.error?.details?.challengeId, fallbackMessage);
    }
    return api;
  }

  static Exception _fromApiError(String? message, int? challengeId, String fallbackMessage) {
    final text = (message == null || message.isEmpty) ? fallbackMessage : message;
    if (challengeId != null) return DeviceOtpRequiredException(message: text, challengeId: challengeId);
    return ServerException(text);
  }

  static Exception _fromDio(DioException e, String fallbackMessage) {
    if (isConnectionError(e)) return NetworkException(e.message ?? 'errorOnConnectivity');

    final data = e.response?.data;
    if (data is Map) {
      final error = data['error'];
      final details = error is Map ? error['details'] : null;
      final challengeId = details is Map ? details['challenge_id'] : null;
      return _fromApiError(serverMessageOf(e), challengeId is num ? challengeId.toInt() : null, fallbackMessage);
    }

    // No body to read: the interceptor's token (dioNotFound, …) or the fallback.
    return ServerException(e.message ?? fallbackMessage);
  }
}
