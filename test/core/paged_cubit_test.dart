import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/base/paged_cubit.dart';
import 'package:secondary_sales/core/error/failures.dart';

/// Pages of three numbers, three pages in all; page 2 can be made to fail.
class _NumbersCubit extends PagedCubit<int> {
  bool failPageTwo = false;

  @override
  Future<Either<Failure, Paged<int>>> fetch(int page) async {
    if (page == 2 && failPageTwo) return const Left(NetworkFailure('errorOnConnectivity'));
    return Right(Paged(items: [for (var i = 0; i < 3; i++) (page - 1) * 3 + i], page: page, hasMore: page < 3));
  }
}

void main() {
  test('loads the first page, then more until there are none', () async {
    final cubit = _NumbersCubit();
    await cubit.load();
    expect(cubit.state.items, [0, 1, 2]);

    await cubit.loadMore();
    await cubit.loadMore();
    expect(cubit.state.items, [0, 1, 2, 3, 4, 5, 6, 7, 8]);
    expect(cubit.state.hasMore, isFalse);

    await cubit.loadMore();
    expect(cubit.state.items.length, 9);
    await cubit.close();
  });

  test('a failed next page keeps the items and can be retried', () async {
    final cubit = _NumbersCubit()..failPageTwo = true;
    await cubit.load();
    await cubit.loadMore();
    expect(cubit.state.items, [0, 1, 2]);
    expect(cubit.state.loadMoreFailure, isNotNull);

    cubit.failPageTwo = false;
    await cubit.loadMore();
    expect(cubit.state.items, [0, 1, 2, 3, 4, 5]);
    expect(cubit.state.loadMoreFailure, isNull);
    await cubit.close();
  });
}
