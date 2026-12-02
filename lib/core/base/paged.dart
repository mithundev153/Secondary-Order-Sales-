import 'package:equatable/equatable.dart';

/// One page of a list the server pages: its [items] and where it sits in the whole.
class Paged<T> extends Equatable {
  final List<T> items;
  final int page;
  final int perPage;

  /// All items across every page, when the server says.
  final int total;
  final bool hasMore;

  const Paged({required this.items, required this.page, this.perPage = 20, this.total = 0, required this.hasMore});

  const Paged.empty() : items = const [], page = 1, perPage = 20, total = 0, hasMore = false;

  @override
  List<Object?> get props => [items, page, perPage, total, hasMore];
}
