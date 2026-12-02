import 'package:flutter/material.dart';

/// What sits under a list's search field: the fields to search in while typing ([suggestions]),
/// the search and filters in force ([criteria]), then the [list] filling the rest.
///
/// The same layout as the Settlement, Sales and Purchase lists:
///
/// * The suggestions push the list down rather than float over it, and take the height they
///   need — all of it, scrolling, when that is more than there is (the keyboard up) — so the list
///   is never left peeking under a cut-off panel.
/// * The criteria take only their own height, leaving the list the rest, and stand aside while
///   the suggestions are open.
class SearchListColumn extends StatelessWidget {
  /// Usually a `SearchSuggestionsPanel`; null while there is nothing to pick.
  final Widget? suggestions;

  /// Usually an `AppFilterChipBar`; null while nothing is applied.
  final Widget? criteria;
  final Widget list;

  const SearchListColumn({super.key, this.suggestions, this.criteria, required this.list});

  @override
  Widget build(BuildContext context) {
    final panel = suggestions;
    final bar = criteria;

    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (panel != null)
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight),
              child: SingleChildScrollView(child: panel),
            ),
          if (bar != null && panel == null)
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight),
              child: ClipRect(child: bar),
            ),
          Expanded(child: list),
        ],
      ),
    );
  }
}
