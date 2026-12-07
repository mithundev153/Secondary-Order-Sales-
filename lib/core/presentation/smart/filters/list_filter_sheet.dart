import 'package:flutter/material.dart';
import 'package:secondary_sales/core/common/domain/entities/list_query_options.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/primary_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/secondary_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/chips/app_filter_chip.dart';
import 'package:secondary_sales/core/presentation/smart/dropdowns/filter_dropdown_box.dart';
import 'package:secondary_sales/core/presentation/smart/dropdowns/primary_dropdown_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// A list's filters, built from what its API offers (`meta.allowed_filters`): a date
/// range when it takes `from_date` and `to_date`, a date for any other date filter, and a dropdown
/// for each filter with values to pick from. Filters with nothing to pick from here (an id with no
/// values) are left out.
///
/// Returns the filter values to apply by key, or null when closed without applying.
class ListFilterSheet extends StatefulWidget {
  final List<FilterFieldOption> options;
  final Map<String, String> current;

  const ListFilterSheet({super.key, required this.options, required this.current});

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
  }) {
    return showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgDefault,
      shape: const RoundedRectangleBorder(borderRadius: UIRadius.sheetTop),
      builder: (_) => ListFilterSheet(options: options, current: current),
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

  List<Widget> _section(String title, Widget child) => [
    Eyebrow(title, color: AppColors.fgMuted),
    const SizedBox(height: UISpace.space2),
    child,
    const SizedBox(height: UISpace.space5),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final options = _options;
    final hasRange = _hasRange;
    final from = _date(ListFilterSheet.fromKey);
    final to = _date(ListFilterSheet.toKey);

    final fields = <Widget>[
      if (hasRange)
        ..._section(
          l.dateRangeLabel,
          FilterDropdownBox(
            icon: Icons.calendar_today_outlined,
            label: from != null && to != null ? '${_shown(from)} - ${_shown(to)}' : l.dateRangeLabel,
            isActive: from != null && to != null,
            onTap: _pickRange,
            onClear: () {
              _setDate(ListFilterSheet.fromKey, null);
              _setDate(ListFilterSheet.toKey, null);
            },
          ),
        ),
      for (final option in options)
        if (option.type == FilterFieldType.date &&
            !(hasRange &&
                (option.key == ListFilterSheet.fromKey || option.key == ListFilterSheet.toKey)))
          ..._section(
            option.label,
            FilterDropdownBox(
              icon: Icons.calendar_today_outlined,
              label: _date(option.key) != null ? _shown(_date(option.key)!) : option.label,
              isActive: _date(option.key) != null,
              onTap: () => _pickDate(option.key),
              onClear: () => _setDate(option.key, null),
            ),
          )
        else if (option.type == FilterFieldType.dropdown)
          ..._section(
            option.label,
            PrimaryDropdownWidget<String?>(
              value: _values[option.key],
              hintText: l.allFilter,
              items: [
                DropdownMenuItem<String?>(value: null, child: BodySmall(l.allFilter)),
                for (final value in option.values)
                  DropdownMenuItem<String?>(value: value.value, child: BodySmall(value.label)),
              ],
              onChanged: (value) => setState(() {
                if (value == null) {
                  _values.remove(option.key);
                } else {
                  _values[option.key] = value;
                }
              }),
            ),
          ),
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
              padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space4, UISpace.space2, UISpace.space2),
              child: Row(
                children: [
                  Expanded(child: HeadlineSmall(l.filtersTitle, color: AppColors.fgDefault)),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.fgMuted),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: fields),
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
                      onPressed: () => setState(_values.clear),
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
