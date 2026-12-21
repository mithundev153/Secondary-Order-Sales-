import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/theme/app_shadows.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

/// One choice offered under a [SearchFieldWidget].
///
/// [T] is whatever the calling screen wants back when the row is tapped —
/// usually its own scope enum, so the callback stays type-safe. [label] is
/// already localized and already carries the query if the screen wants it
/// spelled out ("Products matching \"cola\""); [icon] is optional, since not
/// every screen has a meaningful one.
class SearchSuggestion<T> {
  final T value;
  final String label;
  final IconData? icon;

  const SearchSuggestion({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// A search field for list screens: the input, an optional action beside it
/// (a filter button, say), and an optional panel of suggestions under it.
///
/// The field is the rounded pill of the Orders & Deliveries (product
/// performance) page, [height] tall, so the round filter button beside it
/// lines up.
///
/// Fully controlled — it owns no state, so the screen's cubit stays the single
/// source of truth for the query and for whether the suggestions are showing.
///
/// The minimum is a controller and a change handler:
///
/// ```dart
/// SearchFieldWidget(
///   controller: _searchController,
///   hintText: l.searchOutlets,
///   onChanged: cubit.searchChanged,
/// )
/// ```
///
/// Everything else is opt-in. With a filter button and scope suggestions:
///
/// ```dart
/// SearchFieldWidget<ProductSearchScope>(
///   controller: _searchController,
///   hintText: l.searchProducts,
///   onChanged: cubit.searchDraftChanged,
///   trailing: SearchFilterButton(active: state.hasFilters, onTap: _openFilters),
///   showSuggestions: state.showSearchSuggestions,
///   suggestions: [
///     SearchSuggestion(
///       value: ProductSearchScope.category,
///       label: l.searchCategoriesFor(state.searchDraft),
///       icon: Icons.grid_view_rounded,
///     ),
///     SearchSuggestion(
///       value: ProductSearchScope.product,
///       label: l.searchProductsFor(state.searchDraft),
///     ),
///   ],
///   onSuggestionSelected: _applySearch,
/// )
/// ```
class SearchFieldWidget<T> extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Leading icon inside the field. Pass null for no icon at all.
  final IconData? prefixIcon;

  /// Trailing widget beside the field — a filter button, a scan button, or
  /// nothing.
  final Widget? trailing;

  /// Shows a clear "×" inside the field whenever it holds text, and calls this
  /// after emptying the controller. Leave null to omit the affordance.
  final VoidCallback? onClear;

  /// A suffix of the screen's own. Ignored when [onClear] is set.
  final Widget? suffixIcon;

  /// Rows offered under the field. Rendered only while [showSuggestions] is
  /// true and this is not empty, so a screen without suggestions just leaves
  /// both alone.
  final List<SearchSuggestion<T>> suggestions;
  final bool showSuggestions;
  final ValueChanged<T>? onSuggestionSelected;

  /// Padding around the field row. Defaults to the standard page gutter.
  final EdgeInsetsGeometry? padding;

  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final FocusNode? focusNode;

  /// A search is running: a small spinner takes the clear button's place.
  final bool busy;

  const SearchFieldWidget({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon = Icons.search_rounded,
    this.trailing,
    this.onClear,
    this.suffixIcon,
    this.suggestions = const [],
    this.showSuggestions = false,
    this.onSuggestionSelected,
    this.padding,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.focusNode,
    this.busy = false,
  });

  /// The field's height, and the side of the round button beside it.
  static const double height = UISpace.space12;

  static const EdgeInsets _defaultPadding = EdgeInsets.only(
    left: UISpace.paddingM,
    right: UISpace.paddingM,
    top: UISpace.space2,
    bottom: UISpace.space1,
  );

  bool get _hasSuggestions => showSuggestions && suggestions.isNotEmpty;

  /// The pill outline: fully rounded ends, a hairline until focused.
  static final OutlineInputBorder _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(height),
    borderSide: const BorderSide(color: AppColors.borderDefault),
  );

  /// Rebuilds on the controller alone, so the clear button can follow the text
  /// without the screen holding the query in its own state.
  Widget? _buildSuffix() {
    if (busy) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    final clear = onClear;
    if (clear == null) return suffixIcon;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (value.text.isEmpty) return suffixIcon ?? const SizedBox.shrink();
        return IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.fgMuted),
          tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
          onPressed: () {
            controller.clear();
            clear();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: padding ?? _defaultPadding,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(height),
                    boxShadow: enabled
                        ? const [BoxShadow(color: Color(0x0D0F172A), blurRadius: 14, offset: Offset(0, 4))]
                        : null,
                  ),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    onSubmitted: onSubmitted,
                    enabled: enabled,
                    readOnly: readOnly,
                    onTap: onTap,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: const TextStyle(color: AppColors.fgMuted),
                      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, color: AppColors.fgMuted),
                      suffixIcon: _buildSuffix(),
                      filled: true,
                      fillColor: enabled ? AppColors.bgDefault : AppColors.bgMuted,
                      contentPadding: const EdgeInsets.symmetric(horizontal: UISpace.space4),
                      border: _border,
                      enabledBorder: _border,
                      disabledBorder: _border.copyWith(borderSide: const BorderSide(color: AppColors.borderDefault)),
                      focusedBorder: _border.copyWith(borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                    ),
                  ),
                ),
              ),
              if (trailing case final action?) ...[
                const SizedBox(width: UISpace.space2),
                action,
              ],
            ],
          ),
        ),

        if (_hasSuggestions)
          SearchSuggestionsPanel<T>(
            suggestions: suggestions,
            onSelected: onSuggestionSelected,
          ),
      ],
    );
  }
}

/// The panel of choices under a [SearchFieldWidget]. Public so a screen that
/// positions its search field differently can still reuse the list.
///
/// While the keyboard is up its rows close up, so more of them fit above it.
class SearchSuggestionsPanel<T> extends StatelessWidget {
  final List<SearchSuggestion<T>> suggestions;
  final ValueChanged<T>? onSelected;

  const SearchSuggestionsPanel({
    super.key,
    required this.suggestions,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.space2),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bgDefault,
        borderRadius: UIRadius.md,
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppShadows.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < suggestions.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, color: AppColors.borderDefault),
            _SuggestionRow<T>(
              suggestion: suggestions[i],
              onTap: onSelected == null ? null : () => onSelected!(suggestions[i].value),
            ),
          ],
        ],
      ),
    );
  }
}

class _SuggestionRow<T> extends StatelessWidget {
  final SearchSuggestion<T> suggestion;
  final VoidCallback? onTap;

  const _SuggestionRow({required this.suggestion, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        // Tighter while the keyboard is up and room is short, so every row fits above it.
        padding: MediaQuery.viewInsetsOf(context).bottom > 0
            ? const EdgeInsets.symmetric(horizontal: UISpace.paddingS, vertical: UISpace.space2)
            : const EdgeInsets.all(UISpace.paddingS),
        child: Row(
          children: [
            // A screen with no meaningful icon skips it, and the row closes up
            // rather than leaving a hole where one would have been.
            if (suggestion.icon case final icon?) ...[
              Icon(icon, size: UISpace.iconS, color: AppColors.primary),
              const SizedBox(width: UISpace.space3),
            ],
            Expanded(
              child: BodySmall(suggestion.label, color: AppColors.fgDefault, overflow: TextOverflow.ellipsis),
            ),
            const Icon(Icons.north_west_rounded, size: UISpace.iconXs, color: AppColors.fgMuted),
          ],
        ),
      ),
    );
  }
}
