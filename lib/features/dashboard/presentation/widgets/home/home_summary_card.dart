import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/dashboard/presentation/cubit/dashboard_summary_cubit.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The dashboard's figures — from the server when online, from the phone when not, and it says
/// which: "Updated 9:14 AM" or "Saved on this phone · 9:14 AM".
class HomeSummaryCard extends StatelessWidget {
  final DashboardSummaryState state;
  final VoidCallback onRetry;

  const HomeSummaryCard({super.key, required this.state, required this.onRetry});

  static const _tones = [SmartTone.brand, SmartTone.success, SmartTone.info, SmartTone.warning];

  static String _words(String key) {
    final words = key.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    return words.isEmpty ? key : words[0].toUpperCase() + words.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final summary = state.summary;
    final failure = state.failure;

    final String? subtitle;
    if (summary == null) {
      subtitle = null;
    } else {
      final time = DateFormat.jm(l.localeName).format(summary.savedAt);
      subtitle = summary.fromCache ? l.homeSummarySavedAt(time) : l.homeSummaryUpdatedAt(time);
    }

    final Widget body;
    if (summary == null && failure != null) {
      body = DashboardInlineError(
        title: l.homeSummaryError,
        message: ErrorText.ofFailure(l, failure),
        onRetry: onRetry,
        retrying: state.loading,
      );
    } else if (summary == null) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: UISpace.space4),
        child: LinearProgressIndicator(minHeight: 3, color: AppColors.primary, backgroundColor: AppColors.bgMuted),
      );
    } else if (summary.data.figures.isEmpty) {
      body = Text(l.homeSummaryEmpty, style: text.bodyMedium?.copyWith(color: AppColors.fgMuted));
    } else {
      final number = NumberFormat.decimalPattern(l.localeName);
      body = LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - UISpace.space3) / 2;
          return Wrap(
            spacing: UISpace.space3,
            runSpacing: UISpace.space3,
            children: [
              for (final (i, figure) in summary.data.figures.indexed)
                SizedBox(
                  width: width,
                  child: _Figure(
                    value: number.format(figure.value),
                    label: _words(figure.key),
                    tone: _tones[i % _tones.length],
                  ),
                ),
            ],
          );
        },
      );
    }

    return SmartCard(
      icon: summary?.fromCache ?? false ? Icons.cloud_off_rounded : Icons.insights_rounded,
      iconTone: summary?.fromCache ?? false ? SmartTone.warning : SmartTone.brand,
      title: l.homeSummaryTitle,
      subtitle: subtitle,
      child: AnimatedOpacity(
        // A refresh over figures already shown dims them a little instead of hiding them.
        opacity: state.loading && summary != null ? 0.6 : 1,
        duration: const Duration(milliseconds: 200),
        child: body,
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final String value;
  final String label;
  final SmartTone tone;

  const _Figure({required this.value, required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: BoxDecoration(
        gradient: Smart3D.inset(tone.soft),
        borderRadius: UIRadius.lg,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: tone.ink)),
          ),
          const SizedBox(height: UISpace.space0),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: AppColors.fgMuted),
          ),
        ],
      ),
    );
  }
}
