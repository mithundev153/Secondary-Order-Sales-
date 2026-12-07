import 'package:secondary_sales/core/common/models/error_response.dart';

class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final ApiError? error;
  final PaginationMeta? meta;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
    this.meta,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json)? fromJsonT,
  ) {
    final data = json['data'];

    return ApiResponse<T>(
      success: json['success'],
      message: json['message'],
      data: json['success'] == true && fromJsonT != null ? fromJsonT(data) : null,
      error: json['success'] == false && json['error'] != null ? ApiError.fromJson(json['error']) : null,

      /// Meta only available for paginated list response
      meta: data is List && json['meta'] != null ? PaginationMeta.fromJson(json['meta']) : null,
    );
  }
}

class PaginationMeta {
  final int total;
  final int page;
  final int perPage;

  PaginationMeta({
    required this.total,
    required this.page,
    required this.perPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      total: json['total'] ?? 0,
      page: json['page'] ?? 0,
      perPage: json['per_page'] ?? 0,
    );
  }

  /// Guards against a `meta` block that carries no `per_page` — a plain
  /// `total / 0` yields Infinity, and `.ceil()` on that throws.
  int get totalPages => perPage > 0 ? (total / perPage).ceil() : 0;

  bool get hasNextPage => page < totalPages;

  bool get hasPreviousPage => page > 1;
}
