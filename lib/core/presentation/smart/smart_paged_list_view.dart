import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/base/paged_cubit.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/presentation/smart/smart_button.dart';
import 'package:secondary_sales/core/presentation/smart/smart_state.dart';
import 'package:secondary_sales/core/presentation/smart/smart_toast.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// A whole paged list from a [PagedCubit]: skeletons on the first load, the error with a retry, an
/// empty state, pull to refresh (a failed refresh keeps the list and shows a toast), and the next
/// page loading as the end comes into view, with its own retry in the footer.
///
/// ```dart
/// BlocProvider(
///   create: (_) => sl<OrdersCubit>(),
///   child: Builder(
///     builder: (context) => SmartPagedListView<Order>(
///       cubit: context.read<OrdersCubit>(),
///       itemBuilder: (context, order, index) => OrderTile(order: order),
///     ),
///   ),
/// )
/// ```
class SmartPagedListView<T> extends StatefulWidget {
  final PagedCubit<T> cubit;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Above the items, e.g. a search field or a summary card; scrolls with the list.
  final Widget? header;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final IconData emptyIcon;
  final String? emptyTitle;
  final String? emptyMessage;

  /// Load the first page when shown (unless the cubit already has).
  final bool loadOnStart;

  const SmartPagedListView({
    super.key,
    required this.cubit,
    required this.itemBuilder,
    this.header,
    this.padding = const EdgeInsets.all(UISpace.paddingM),
    this.spacing = UISpace.space3,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle,
    this.emptyMessage,
    this.loadOnStart = true,
  });

  @override
  State<SmartPagedListView<T>> createState() => _SmartPagedListViewState<T>();
}

class _SmartPagedListViewState<T> extends State<SmartPagedListView<T>> {
  final _scroll = ScrollController();

  /// How close to the end the next page starts loading.
  static const double _loadMoreExtent = 320;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    final state = widget.cubit.state;
    if (widget.loadOnStart && state.page == 0 && !state.isLoading) widget.cubit.load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter < _loadMoreExtent) widget.cubit.loadMore();
  }

  Future<void> _refresh() async {
    final l = AppLocalizations.of(context)!;
    final failure = await widget.cubit.refresh();
    if (failure != null && mounted) SmartToast.error(context, ErrorText.ofFailure(l, failure));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocBuilder<PagedCubit<T>, PagedState<T>>(
      bloc: widget.cubit,
      builder: (context, state) {
        final failure = state.failure;
        final header = widget.header;

        // A first page shorter than the screen can't be scrolled to its end, so check once it is laid out.
        if (!state.isLoading && state.hasMore && failure == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _onScroll();
          });
        }

        final Widget? fill = state.isLoading
            ? null
            : failure != null
            ? SmartErrorState(message: ErrorText.ofFailure(l, failure), onRetry: widget.cubit.load)
            : state.isEmpty
            ? SmartEmptyState(icon: widget.emptyIcon, title: widget.emptyTitle, message: widget.emptyMessage)
            : null;

        return RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.primary,
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (header != null)
                SliverPadding(
                  padding: widget.padding.resolve(TextDirection.ltr).copyWith(bottom: 0),
                  sliver: SliverToBoxAdapter(child: header),
                ),
              if (state.isLoading)
                SliverPadding(padding: widget.padding, sliver: const SliverToBoxAdapter(child: SmartSkeletonList()))
              else if (fill != null)
                SliverFillRemaining(hasScrollBody: false, child: fill)
              else
                SliverPadding(
                  padding: widget.padding,
                  sliver: SliverList.separated(
                    itemCount: state.items.length + 1,
                    separatorBuilder: (_, _) => SizedBox(height: widget.spacing),
                    itemBuilder: (context, index) {
                      if (index == state.items.length) return _Footer(state: state, onRetry: widget.cubit.loadMore);
                      return widget.itemBuilder(context, state.items[index], index);
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Under the last item: a spinner while the next page loads, a retry when it failed, nothing
/// otherwise.
class _Footer extends StatelessWidget {
  final PagedState<dynamic> state;
  final VoidCallback onRetry;

  const _Footer({required this.state, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(UISpace.space4),
        child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))),
      );
    }
    if (state.loadMoreFailure != null) {
      return Center(
        child: SmartButton.ghost(label: l.loadMoreFailed, icon: Icons.refresh_rounded, onPressed: onRetry),
      );
    }
    return const SizedBox.shrink();
  }
}
