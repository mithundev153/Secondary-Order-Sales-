import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/error/failures.dart';

/// Where a paged list stands: what is loaded so far and what is happening to it.
class PagedState<T> extends Equatable {
  final List<T> items;
  final int page;
  final bool hasMore;

  /// The first page is loading (nothing to show yet).
  final bool isLoading;

  /// The next page is loading, under the items already shown.
  final bool isLoadingMore;

  /// Why the first page failed; the list shows it with a retry.
  final Failure? failure;

  /// Why the next page failed; the footer shows it with a retry, the items stay.
  final Failure? loadMoreFailure;

  const PagedState({
    this.items = const [],
    this.page = 0,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.failure,
    this.loadMoreFailure,
  });

  bool get isEmpty => !isLoading && failure == null && items.isEmpty;

  PagedState<T> copyWith({
    List<T>? items,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    Failure? failure,
    Failure? loadMoreFailure,
    bool clearFailures = false,
  }) {
    return PagedState<T>(
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      failure: clearFailures ? null : (failure ?? this.failure),
      loadMoreFailure: clearFailures ? null : (loadMoreFailure ?? this.loadMoreFailure),
    );
  }

  @override
  List<Object?> get props => [items, page, hasMore, isLoading, isLoadingMore, failure, loadMoreFailure];
}

/// A paged list in one place: first load, pull to refresh, infinite scroll, and the errors of
/// each — a feature only says how to fetch a page.
///
/// ```dart
/// class OrdersCubit extends PagedCubit<Order> {
///   OrdersCubit(this._getOrders);
///   final GetOrdersUseCase _getOrders;
///
///   @override
///   Future<Either<Failure, Paged<Order>>> fetch(int page) => _getOrders(page: page);
/// }
/// ```
///
/// Pair it with `SmartPagedListView`, which calls [load], [refresh] and [loadMore] itself.
abstract class PagedCubit<T> extends Cubit<PagedState<T>> {
  PagedCubit() : super(PagedState<T>());

  /// Fetches page [page] (1-based).
  Future<Either<Failure, Paged<T>>> fetch(int page);

  /// Bumped by every fresh load, so a page that lands after a refresh started is dropped.
  int _generation = 0;

  /// The first page, with the full loader.
  Future<void> load() async {
    final generation = ++_generation;
    emit(PagedState<T>(isLoading: true));
    await _firstPage(generation);
  }

  /// The first page again, keeping the current items on screen until it lands. Returns why it
  /// failed, when it did and there were items to keep — the list stays, and the page can say so
  /// (e.g. a toast).
  Future<Failure?> refresh() async {
    final generation = ++_generation;
    emit(state.copyWith(clearFailures: true));
    return _firstPage(generation);
  }

  /// The next page, when there is one and nothing else is loading.
  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading || state.isLoadingMore || state.failure != null) return;

    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true, clearFailures: true));

    final result = await fetch(state.page + 1);
    if (isClosed || generation != _generation) return;

    result.fold(
      (failure) => emit(state.copyWith(isLoadingMore: false, loadMoreFailure: failure)),
      (page) => emit(
        state.copyWith(
          items: [...state.items, ...page.items],
          page: page.page,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      ),
    );
  }

  Future<Failure?> _firstPage(int generation) async {
    final result = await fetch(1);
    if (isClosed || generation != _generation) return null;

    return result.fold(
      (failure) {
        // A failed refresh keeps the list it had; only a list with nothing to show shows the error.
        if (state.items.isEmpty) {
          emit(PagedState<T>(failure: failure, hasMore: false));
          return null;
        }
        emit(state.copyWith(isLoading: false));
        return failure;
      },
      (page) {
        emit(PagedState<T>(items: page.items, page: page.page, hasMore: page.hasMore));
        return null;
      },
    );
  }
}
