import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/presentation/smart/text_fields/search_field_widget.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/presentation/smart/texts/headline.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// A dropdown field you can search in, like the web's many2one fields (Customer, Product…): it looks
/// like [PrimaryDropdownWidget], and a tap opens a sheet with a search box over the choices. The
/// choices come from [search], called with what is typed (empty at first), so a long list can be
/// searched on the server.
class SearchableDropdownWidget<T> extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final bool isRequired;
  final bool enabled;
  final T? value;

  /// The choices for a query; '' for the first list.
  final Future<List<T>> Function(String query) search;

  /// Optional paging: the choices for a query from an offset, [pageSize] at a time. When given,
  /// the sheet loads the next page as the list is scrolled to its end (a long list such as all
  /// customers), and [search] is not used.
  final Future<List<T>> Function(String query, int offset)? searchPage;
  final int pageSize;

  /// A choice's text, e.g. "[ADC-0007-A] Green Board & Fibre Mills Ltd (ADC)".
  final String Function(T item) itemLabel;

  /// An optional second line under a choice in the sheet.
  final String? Function(T item)? itemSubtitle;

  /// Two choices are the same item (by id); defaults to ==.
  final bool Function(T a, T b)? same;
  final ValueChanged<T>? onChanged;

  /// The sheet's search box hint, and what it says with nothing found.
  final String searchHint;
  final String emptyText;

  const SearchableDropdownWidget({
    super.key,
    this.labelText,
    this.hintText,
    this.isRequired = false,
    this.enabled = true,
    this.value,
    required this.search,
    this.searchPage,
    this.pageSize = 20,
    required this.itemLabel,
    this.itemSubtitle,
    this.same,
    this.onChanged,
    required this.searchHint,
    required this.emptyText,
  });

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<_Picked<T>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bgDefault,
      shape: const RoundedRectangleBorder(borderRadius: UIRadius.sheetTop),
      builder: (_) => _SearchSheet<T>(
        title: labelText ?? hintText ?? '',
        search: search,
        searchPage: searchPage,
        pageSize: pageSize,
        itemLabel: itemLabel,
        itemSubtitle: itemSubtitle,
        isSelected: (item) {
          final current = value;
          if (current == null) return false;
          return same?.call(current, item) ?? current == item;
        },
        searchHint: searchHint,
        emptyText: emptyText,
      ),
    );
    if (picked != null) onChanged?.call(picked.item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = value;
    final active = enabled && onChanged != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText case final label?) ...[
          if (isRequired)
            RichText(
              text: TextSpan(
                style: theme.textTheme.labelLarge?.copyWith(color: AppColors.fgDefault),
                children: [
                  TextSpan(text: label),
                  const TextSpan(text: ' *', style: TextStyle(color: AppColors.danger)),
                ],
              ),
            )
          else
            Label(label),
          const SizedBox(height: UISpace.space2),
        ],
        Material(
          color: active ? Colors.white : AppColors.bgMuted,
          shape: const RoundedRectangleBorder(
            borderRadius: UIRadius.md,
            side: BorderSide(color: AppColors.borderStrong),
          ),
          child: InkWell(
            borderRadius: UIRadius.md,
            onTap: active ? () => _open(context) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: current == null
                        ? BodyLarge(hintText ?? '', color: AppColors.fgFaint, maxLines: 1, overflow: TextOverflow.ellipsis)
                        : BodyLarge(itemLabel(current), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: UISpace.space2),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.fgMuted),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What the sheet hands back: a box, so a null item can't be mistaken for "closed".
class _Picked<T> {
  final T item;

  const _Picked(this.item);
}

class _SearchSheet<T> extends StatefulWidget {
  final String title;
  final Future<List<T>> Function(String query) search;
  final String Function(T item) itemLabel;
  final String? Function(T item)? itemSubtitle;
  final bool Function(T item) isSelected;
  final String searchHint;
  final String emptyText;

  final Future<List<T>> Function(String query, int offset)? searchPage;
  final int pageSize;

  const _SearchSheet({
    required this.title,
    required this.search,
    required this.searchPage,
    required this.pageSize,
    required this.itemLabel,
    required this.itemSubtitle,
    required this.isSelected,
    required this.searchHint,
    required this.emptyText,
  });

  @override
  State<_SearchSheet<T>> createState() => _SearchSheetState<T>();
}

class _SearchSheetState<T> extends State<_SearchSheet<T>> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<T> _items = const [];
  bool _loading = true;
  bool _failed = false;

  /// Why the last search failed, shown above the retry.
  Object? _error;

  /// Answers to an older query are dropped.
  int _request = 0;

  /// Paging: more pages may follow; one is being loaded.
  bool _hasMore = false;
  bool _loadingMore = false;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _query.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _loadingMore || _loading || !_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) _loadMore();
  }

  /// The next page, added under the list.
  Future<void> _loadMore() async {
    final page = widget.searchPage;
    if (page == null) return;
    final request = _request;
    setState(() => _loadingMore = true);
    try {
      final more = await page(_query.text.trim(), _items.length);
      if (!mounted || request != _request) return;
      setState(() {
        _items = [..._items, ...more];
        _hasMore = more.length >= widget.pageSize;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      // Scrolling again retries.
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _load(String query) async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
      _hasMore = false;
    });
    try {
      final page = widget.searchPage;
      final items = page != null ? await page(query.trim(), 0) : await widget.search(query.trim());
      if (!mounted || request != _request) return;
      setState(() {
        _items = items;
        _loading = false;
        _hasMore = page != null && items.length >= widget.pageSize;
      });
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _failed = true;
        _error = error;
      });
    }
  }

  void _onChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _load(query));
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.8;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: UISpace.space2),
                width: UISpace.space10,
                height: UISpace.space1,
                decoration: const BoxDecoration(color: AppColors.borderDefault, borderRadius: UIRadius.pill),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space3, UISpace.space2, UISpace.space2),
              child: Row(
                children: [
                  Expanded(child: TitleSmall(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.fgMuted),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
              child: SearchFieldWidget<void>(
                controller: _query,
                hintText: widget.searchHint,
                onChanged: _onChanged,
                onSubmitted: _load,
                onClear: () {
                  _query.clear();
                  _load('');
                },
              ),
            ),
            const SizedBox(height: UISpace.space2),
            Expanded(
              child: switch (_items) {
                _ when _loading && _items.isEmpty => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                ),
                _ when _failed => Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BodySmall(
                          switch (_error) {
                            final Failure failure => ErrorText.ofFailure(AppLocalizations.of(context)!, failure),
                            final Object error => '$error',
                            null => '',
                          },
                          color: AppColors.fgMuted,
                          align: TextAlign.center,
                        ),
                        TextButton.icon(
                          onPressed: () => _load(_query.text),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  ),
                ),
                [] => Center(child: BodySmall(widget.emptyText, color: AppColors.fgMuted, align: TextAlign.center)),
                final items => ListView.separated(
                  controller: _scroll,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(0, 0, 0, MediaQuery.paddingOf(context).bottom + UISpace.space4),
                  // One more row at the end while further pages load.
                  itemCount: items.length + (_hasMore || _loadingMore ? 1 : 0),
                  separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.borderDefault),
                  itemBuilder: (context, i) {
                    if (i >= items.length) {
                      return const Padding(
                        padding: EdgeInsets.all(UISpace.space4),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                          ),
                        ),
                      );
                    }
                    final item = items[i];
                    final selected = widget.isSelected(item);
                    final subtitle = widget.itemSubtitle?.call(item);
                    return Material(
                      color: selected ? AppColors.brand50 : Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(_Picked(item)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM, vertical: UISpace.space3),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    selected
                                        ? LabelBold(widget.itemLabel(item), color: AppColors.primary)
                                        : Label(widget.itemLabel(item)),
                                    if (subtitle != null && subtitle.isNotEmpty)
                                      Caption(subtitle, color: AppColors.fgMuted, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                              if (selected) const Icon(Icons.check_rounded, color: AppColors.primary, size: UISpace.iconS),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
