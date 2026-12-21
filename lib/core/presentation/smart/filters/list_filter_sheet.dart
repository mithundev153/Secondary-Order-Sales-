import 'package:flutter/material.dart';
import 'package:gbserp/core/common/domain/entities/list_query_options.dart';
import 'package:gbserp/core/presentation/smart/buttons/button_token.dart';
import 'package:gbserp/core/presentation/smart/buttons/primary_button_widget.dart';
import 'package:gbserp/core/presentation/smart/buttons/secondary_button_widget.dart';
import 'package:gbserp/core/presentation/smart/chips/app_filter_chip.dart';
import 'package:gbserp/core/presentation/smart/dropdowns/filter_dropdown_box.dart';
import 'package:gbserp/core/presentation/smart/dropdowns/primary_dropdown_widget.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/presentation/smart/texts/headline.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// A list's filters, built from what its API offers (`meta.allowed_filters`): a date
/// range when it takes `from_date` and `to_date`, a date for any other date filter, and a dropdown
/// for each filter with values to pick from. Filters with nothing to pick from here (an id with no
/// values) are left out.
///
/// A filter with a few values (up to [chipLimit]) shows them as chips rather than a dropdown, with
/// an icon and colour from [valueStyle] when given (e.g. each order status's own). A date range
/// offers quick picks (today, last 7 days, this month, last month) beside a custom range. The
/// header counts the filters chosen; Reset clears them.
///
/// Returns the filter values to apply by key, or null when closed without applying.
class ListFilterSheet extends StatefulWidget {
  final List<FilterFieldOption> options;
  final Map<String, String> current;

  /// The icon and colour of a value's chip, by filter key and value; null for the plain look.
  final FilterValueStyle? Function(String key, String value)? valueStyle;

  const ListFilterSheet({super.key, required this.options, required this.current, this.valueStyle});

  /// The most values shown as chips; a longer list stays a dropdown.
  static const int chipLimit = 10;

  static const String fromKey = 'from_date';
  static const String toKey = 'to_date';

  /// The API's date format, always in Latin digits — the app's Bangla locale would otherwise
  /// write "২০২৬-১১-১৫", which the API cannot read.
  static final DateFormat apiDate = DateFormat('yyyy-MM-dd', 'en');

  /// The filters this sheet can show.
  static List<FilterFieldOption> pickable(List<FilterFieldOption> options) => [
    for (final option in options)
      if (option.type == FilterFieldType.date || (option.type == FilterFieldType.dropdown && option.values.isNotEmpty))
        option,
  ];

  /// The filters in force as chips, each with a ✕ that calls [onRemove] with the keys it covers:
  /// one chip for a from–to date range, one for each other filter, by [options]' labels.
  static List<AppFilterChip> activeChips({
    required List<FilterFieldOption> options,
    required Map<String, String> values,
    required ValueChanged<List<String>> onRemove,
  }) {
    final shown = DateFormat('dd MMM');
    String date(String value) {
      final parsed = DateTime.tryParse(value);
      return parsed == null ? value : shown.format(parsed);
    }

    final chips = <AppFilterChip>[];
    final from = values[fromKey];
    final to = values[toKey];
    final hasRange = from != null && to != null;
    if (hasRange) {
      chips.add(
        AppFilterChip(
          icon: Icons.calendar_today_outlined,
          label: '${date(from)} – ${date(to)}',
          onRemove: () => onRemove(const [fromKey, toKey]),
        ),
      );
    }
    for (final option in options) {
      final value = values[option.key];
      if (value == null) continue;
      if (hasRange && (option.key == fromKey || option.key == toKey)) continue;
      chips.add(
        AppFilterChip(
          icon: option.type == FilterFieldType.date ? Icons.calendar_today_outlined : Icons.tune_rounded,
          label: option.type == FilterFieldType.date
              ? '${option.label}: ${date(value)}'
              : '${option.label}: ${option.labelOf(value)}',
          onRemove: () => onRemove([option.key]),
        ),
      );
    }
    return chips;
  }

  static Future<Map<String, String>?> show(
    BuildContext context, {
    required List<FilterFieldOption> options,
    required Map<String, String> current,
    FilterValueStyle? Function(String key, String value)? valueStyle,
  }) {
    return showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgDefault,
      shape: const RoundedRectangleBorder(borderRadius: UIRadius.sheetTop),
      builder: (_) => ListFilterSheet(options: options, current: current, valueStyle: valueStyle),
    );
  }

  @override
  State<ListFilterSheet> createState() => _ListFilterSheetState();
}

class _ListFilterSheetState extends State<ListFilterSheet> {
  late final Map<String, String> _values = {...widget.current};

  List<FilterFieldOption> get _options => ListFilterSheet.pickable(widget.options);

  bool get _hasRange =>
      _options.any((o) => o.key == ListFilterSheet.fromKey) &&
      _options.any((o) => o.key == ListFilterSheet.toKey);

  DateTime? _date(String key) {
    final value = _values[key];
    return value == null ? null : DateTime.tryParse(value);
  }

  void _setDate(String key, DateTime? date) => setState(() {
    if (date == null) {
      _values.remove(key);
    } else {
      _values[key] = ListFilterSheet.apiDate.format(date);
    }
  });

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final from = _date(ListFilterSheet.fromKey);
    final to = _date(ListFilterSheet.toKey);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: from != null && to != null ? DateTimeRange(start: from, end: to) : null,
    );
    if (picked == null || !mounted) return;
    _setDate(ListFilterSheet.fromKey, picked.start);
    _setDate(ListFilterSheet.toKey, picked.end);
  }

  Future<void> _pickDate(String key) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date(key) ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    _setDate(key, picked);
  }

  static String _shown(DateTime date) => DateFormat('dd MMM yyyy').format(date);

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The quick date ranges: today, the last 7 days, this month, last month.
  List<(String, DateTimeRange)> _presets(AppLocalizations l) {
    final today = _day(DateTime.now());
    final monthStart = DateTime(today.year, today.month);
    final lastMonthStart = DateTime(today.year, today.month - 1);
    return [
      (l.filterToday, DateTimeRange(start: today, end: today)),
      (l.filterLast7Days, DateTimeRange(start: today.subtract(const Duration(days: 6)), end: today)),
      (l.filterThisMonth, DateTimeRange(start: monthStart, end: today)),
      (l.filterLastMonth, DateTimeRange(start: lastMonthStart, end: monthStart.subtract(const Duration(days: 1)))),
    ];
  }

  void _setRange(DateTimeRange? range) {
    _setDate(ListFilterSheet.fromKey, range?.start);
    _setDate(ListFilterSheet.toKey, range?.end);
  }

  /// How many filters are chosen (a from–to range counts once).
  int get _chosen {
    final range = _values.containsKey(ListFilterSheet.fromKey) || _values.containsKey(ListFilterSheet.toKey);
    final others = _values.keys.where((k) => k != ListFilterSheet.fromKey && k != ListFilterSheet.toKey).length;
    return others + (range ? 1 : 0);
  }

  Widget _title(String text, {Widget? trailing}) => Padding(
    padding: const EdgeInsets.only(bottom: UISpace.space2Half),
    child: Row(
      children: [
        Expanded(child: Eyebrow(text, color: AppColors.fgMuted)),
        ?trailing,
      ],
    ),
  );

  Widget _dateRange(AppLocalizations l) {
    final from = _date(ListFilterSheet.fromKey);
    final to = _date(ListFilterSheet.toKey);
    final presets = _presets(l);
    final matched = from == null || to == null
        ? null
        : presets.where((p) => _day(p.$2.start) == _day(from) && _day(p.$2.end) == _day(to)).firstOrNull;
    final custom = from != null && to != null && matched == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(l.dateRangeLabel),
        Wrap(
          spacing: UISpace.space2,
          runSpacing: UISpace.space2,
          children: [
            for (final (label, range) in presets)
              _Chip(
                label: label,
                selected: matched?.$1 == label,
                onTap: () => _setRange(matched?.$1 == label ? null : range),
              ),
            _Chip(
              label: custom ? '${_shown(from)} – ${_shown(to)}' : l.filterCustomRange,
              icon: Icons.date_range_rounded,
              selected: custom,
              onTap: _pickRange,
            ),
          ],
        ),
      ],
    );
  }

  Widget _singleDate(FilterFieldOption option) {
    final date = _date(option.key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(option.label),
        FilterDropdownBox(
          icon: Icons.calendar_today_outlined,
          label: date != null ? _shown(date) : option.label,
          isActive: date != null,
          onTap: () => _pickDate(option.key),
          onClear: () => _setDate(option.key, null),
        ),
      ],
    );
  }

  void _setValue(String key, String? value) => setState(() {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  });

  Widget _choices(AppLocalizations l, FilterFieldOption option) {
    final current = _values[option.key];
    if (option.values.length > ListFilterSheet.chipLimit) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(option.label),
          PrimaryDropdownWidget<String?>(
            value: current,
            hintText: l.allFilter,
            items: [
              DropdownMenuItem<String?>(value: null, child: BodySmall(l.allFilter)),
              for (final value in option.values)
                DropdownMenuItem<String?>(value: value.value, child: BodySmall(value.label)),
            ],
            onChanged: (value) => _setValue(option.key, value),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(option.label),
        Wrap(
          spacing: UISpace.space2,
          runSpacing: UISpace.space2,
          children: [
            _Chip(label: l.allFilter, selected: current == null, onTap: () => _setValue(option.key, null)),
            for (final value in option.values)
              () {
                final style = widget.valueStyle?.call(option.key, value.value);
                return _Chip(
                  label: value.label,
                  icon: style?.icon,
                  color: style?.color,
                  selected: current == value.value,
                  onTap: () => _setValue(option.key, current == value.value ? null : value.value),
                );
              }(),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final options = _options;
    final hasRange = _hasRange;
    final chosen = _chosen;

    final fields = <Widget>[
      if (hasRange) _dateRange(l),
      for (final option in options)
        if (option.type == FilterFieldType.date &&
            !(hasRange && (option.key == ListFilterSheet.fromKey || option.key == ListFilterSheet.toKey)))
          _singleDate(option)
        else if (option.type == FilterFieldType.dropdown)
          _choices(l, option),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: UISpace.space2),
                width: UISpace.space10,
                height: UISpace.space1,
                decoration: BoxDecoration(color: AppColors.borderDefault, borderRadius: UIRadius.pill),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space4, UISpace.space2, UISpace.space3),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.tune_rounded, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeadlineSmall(l.filtersTitle, color: AppColors.fgDefault),
                        Caption(
                          chosen == 0 ? l.filtersNoneChosen : l.filtersChosen(chosen),
                          color: chosen == 0 ? AppColors.fgMuted : AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  if (chosen > 0)
                    TextButton(
                      onPressed: () => setState(_values.clear),
                      child: Text(l.filtersReset, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.fgMuted),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.borderDefault),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space4, UISpace.paddingM, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, field) in fields.indexed) ...[
                      if (i > 0) const SizedBox(height: UISpace.space5),
                      field,
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(UISpace.paddingM),
              child: Row(
                children: [
                  Expanded(
                    child: SecondaryButtonWidget(
                      size: ButtonSize.lg,
                      text: l.clearFilters,
                      onPressed: () => Navigator.of(context).pop(const <String, String>{}),
                    ),
                  ),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    flex: 2,
                    child: PrimaryButtonWidget(
                      size: ButtonSize.lg,
                      text: l.applyFilters,
                      onPressed: () => Navigator.of(context).pop(Map<String, String>.of(_values)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How a value's chip looks: an icon and a colour (e.g. an order status's own).
class FilterValueStyle {
  final IconData? icon;
  final Color? color;

  const FilterValueStyle({this.icon, this.color});
}

/// A choice as a pill: outlined while off; filled in its colour (the brand blue by default) with
/// white text and a check while on.
class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? color;

  const _Chip({required this.label, required this.selected, required this.onTap, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.primary;
    final fg = selected ? Colors.white : AppColors.fgSoft;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: UIRadius.pill,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2),
          decoration: BoxDecoration(
            color: selected ? tint : AppColors.bgDefault,
            borderRadius: UIRadius.pill,
            border: Border.all(color: selected ? tint : AppColors.borderStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(Icons.check_rounded, size: 16, color: Colors.white),
                )
              else if (icon case final i?)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(i, size: 15, color: tint),
                ),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
