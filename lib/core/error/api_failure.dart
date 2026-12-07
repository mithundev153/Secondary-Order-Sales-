import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:secondary_sales/core/common/models/api_response.dart';
import 'package:secondary_sales/core/error/exceptions.dart';
import 'package:secondary_sales/core/error/failures.dart';

/// Maps a thrown error onto a [Failure], using the same precedence the
/// hand-written repositories already follow: a [ServerException]'s message
/// first, then a [DioException]'s message, then the raw string.
Failure failureFromError(Object error) {
  if (error is ServerException) return ServerFailure(error.message);
  if (error is CacheException) return CacheFailure(error.message);
  if (error is DioException) return ServerFailure(error.message ?? error.toString());
  return ServerFailure(error.toString());
}

/// The server's own failure when a raw response [body] says `success: false` (its `message`, then
/// its `error.message`, then [fallback]); null when the body is a success.
Failure? rejectionOf(Map<String, dynamic> body, String fallback) {
  if (body['success'] == true) return null;
  final error = body['error'];
  final nested = error is Map ? error['message'] : null;
  final message = body['message'];
  if (message is String && message.isNotEmpty) return ServerFailure(message);
  if (nested is String && nested.isNotEmpty) return ServerFailure(nested);
  return ServerFailure(fallback);
}

/// Whether [error] is a request that never reached the server — no network, or it timed out —
/// as opposed to one the server answered with an error.
bool isConnectionError(Object error) {
  if (error is! DioException) return false;
  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => true,
    _ => false,
  };
}

/// Reads the server-supplied message out of a [DioException]'s response body,
/// or `null` when the body carries none.
///
/// A non-2xx response is not guaranteed to be JSON — a gateway or an
/// unauthenticated request can answer with plain text or HTML, leaving
/// `response.data` a [String]. Indexing that with `data['message']` resolves to
/// `String.operator[](int)` and throws `type 'String' is not a subtype of type
/// 'int' of 'index'`, which buries the real failure under a type error. So the
/// shape is checked before it is read.
///
/// Precedence matches [ErrorInterceptor]: the structured `error.message` first,
/// then a top-level `message`. Callers supply their own fallback, because
/// `DioException.message` at this point holds an [ErrorInterceptor] token such
/// as `dioUnauthorized`, which is not a user-facing string.
String? serverMessageOf(DioException e) {
  final data = e.response?.data;
  if (data is! Map) return null;

  final error = data['error'];
  if (error is Map) {
    final nested = error['message'];
    if (nested is String && nested.isNotEmpty) return nested;
  }

  final message = data['message'];
  if (message is String && message.isNotEmpty) return message;

  return null;
}

extension ApiResponseEither<T> on ApiResponse<T> {
  /// Collapses a transport-level [ApiResponse] into the `Either<Failure, T>`
  /// the domain layer speaks, so the DTO stops at the repository boundary.
  ///
  /// An unsuccessful response, or a successful one with no payload, becomes a
  /// [Left] carrying the best message available — the response message, then
  /// the structured error's message, then [fallbackMessage].
  Either<Failure, T> toEither(String fallbackMessage) {
    if (success && data != null) return Right(data as T);
    return Left(ServerFailure(message ?? error?.message ?? fallbackMessage));
  }
}
