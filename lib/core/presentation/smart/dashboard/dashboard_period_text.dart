import 'package:secondary_sales/core/utils/date_time_helper.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The line under a dashboard's period selector, in the one pattern every role dashboard shows:
/// "Today · Tue, 27 Oct 2026" for the day, and "Year to date · 01 Jul – 27 Oct 2026" for a longer
/// window, which runs from its first day to today.
abstract final class DashboardPeriodText {
  /// [title] is the period's name ("Month to date"); [from] is its first day, or null for today.
  static String describe({
    required String title,
    required DateTime today,
    required DateTime? from,
    required AppLocalizations l,
  }) {
    if (from == null) {
      return l.dashboardPeriodWithDates(title, DateTimeHelper.toDate(date: today, format: 'EEE, dd MMM yyyy'));
    }
    final start = DateTimeHelper.toDate(date: from, format: from.year == today.year ? 'dd MMM' : 'dd MMM yyyy');
    return l.dashboardPeriodWithDates(title, '$start – ${DateTimeHelper.toDate(date: today)}');
  }
}
