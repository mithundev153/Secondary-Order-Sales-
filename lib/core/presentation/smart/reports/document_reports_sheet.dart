import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/domain/entities/document_report.dart';
import 'package:gbserp/core/presentation/smart/dashboard/dashboard_entrance.dart';
import 'package:gbserp/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:gbserp/core/presentation/smart/dashboard/dashboard_pressable.dart';
import 'package:gbserp/core/presentation/smart/dialogs/app_error_dialog.dart';
import 'package:gbserp/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:gbserp/core/presentation/smart/reports/document_reports_cubit.dart';
import 'package:gbserp/core/presentation/smart/reports/document_reports_state.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/presentation/smart/texts/headline.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/theme/app_shadows.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';

/// A record's printable reports, from the print button on its detail page's header: each a PDF the
/// server renders, downloaded on a tap and opened in the device's PDF viewer, from where it prints
/// or shares. Each report also has a share button: it downloads the PDF when needed and opens the
/// phone's share sheet (WhatsApp, email, Drive…) with it. A report fetched once opens straight away the next time while the sheet stays open.
///
/// One sheet for every feature — settlement, purchase order, goods receipt, sales order, delivery.
/// The feature hands over the record's reports and its own download use case:
///
/// ```dart
/// onPrint: () => DocumentReportsSheet.show(
///   context: context,
///   documentName: detail.name,
///   reports: detail.reports,
///   download: (report) => sl<DownloadXReportUseCase>()(id: detail.id, report: report),
/// ),
/// ```
class DocumentReportsSheet extends StatelessWidget {
  /// The record the reports cover, e.g. "DS-2026-11-00066" or "ORD-309-0462", under the title.
  final String documentName;
  final List<DocumentReportEntity> reports;

  const DocumentReportsSheet({super.key, required this.documentName, required this.reports});

  static Future<void> show({
    required BuildContext context,
    required String documentName,
    required List<DocumentReportEntity> reports,
    required DocumentReportDownload download,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.transparent,
      barrierColor: AppColors.scrim,
      builder: (_) => BlocProvider(
        create: (_) => DocumentReportsCubit(download: download),
        child: DocumentReportsSheet(documentName: documentName, reports: reports),
      ),
    );
  }

  static const double _handleWidth = UISpace.space10;
  static const double _closeSize = UISpace.space10;

  /// Past this the reports scroll inside the sheet.
  static const double _listMaxHeight = UISpace.space24 * 4;

  /// Downloads [report] — or reuses the copy already fetched — and opens it.
  Future<void> _open(BuildContext context, DocumentReportEntity report) async {
    final l = AppLocalizations.of(context)!;
    final result = await context.read<DocumentReportsCubit>().fetch(report);
    if (result == null || !context.mounted) return;

    await result.fold(
      (_) => AppErrorDialog.show(context: context, message: l.settlementReportDownloadFailed(report.name)),
      (path) async {
        final opened = await OpenFile.open(path, type: 'application/pdf');
        if (opened.type != ResultType.done && context.mounted) {
          await AppErrorDialog.show(context: context, message: l.settlementReportNoViewer);
        }
      },
    );
  }

  /// Downloads [report] when it isn't yet, then hands the PDF to the phone's share sheet.
  Future<void> _share(BuildContext context, DocumentReportEntity report) async {
    final l = AppLocalizations.of(context)!;
    final result = await context.read<DocumentReportsCubit>().fetch(report);
    if (result == null || !context.mounted) return;
    await result.fold(
      (_) => AppErrorDialog.show(context: context, message: l.settlementReportDownloadFailed(report.name)),
      (path) => Share.shareXFiles(
        [XFile(path, mimeType: 'application/pdf', name: report.filename)],
        text: '${report.name} · $documentName',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final media = MediaQuery.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgDefault,
        borderRadius: UIRadius.sheetTop,
        boxShadow: AppShadows.shadow3,
      ),
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        UISpace.space2Half,
        UISpace.paddingM,
        UISpace.space5 + media.padding.bottom,
      ),
      child: BlocBuilder<DocumentReportsCubit, DocumentReportsState>(
        builder: (context, state) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: _handleWidth,
                height: UISpace.space1,
                decoration: const BoxDecoration(color: AppColors.borderStrong, borderRadius: UIRadius.xs),
              ),
            ),
            const SizedBox(height: UISpace.space4),
            _Header(
              title: l.settlementReportsTitle,
              subtitle: reports.isEmpty
                  ? documentName
                  : '$documentName · ${l.settlementReportCount(reports.length)}',
              closeLabel: l.settlementReportsClose,
              closeSize: _closeSize,
            ),
            const SizedBox(height: UISpace.space5),
            if (reports.isEmpty)
              _EmptyReports(message: l.settlementReportsEmpty)
            else ...[
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: _listMaxHeight),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: reports.length,
                    separatorBuilder: (_, _) => const SizedBox(height: UISpace.space2Half),
                    itemBuilder: (context, i) {
                      final report = reports[i];
                      final status = state.downloadingType == report.type
                          ? _ReportStatus.downloading
                          : state.savedPaths.containsKey(report.type)
                          ? _ReportStatus.saved
                          : _ReportStatus.idle;

                      return DashboardEntrance(
                        index: i,
                        child: _ReportTile(
                          report: report,
                          status: status,
                          // Another report downloading holds the rest back.
                          locked: state.isBusy && status != _ReportStatus.downloading,
                          onTap: () => _open(context, report),
                          onShare: () => _share(context, report),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: UISpace.space4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline_rounded, size: UISpace.iconSm, color: AppColors.fgMuted),
                  const SizedBox(width: UISpace.space1Half),
                  Flexible(child: Caption(l.settlementReportsHint, color: AppColors.fgMuted, align: TextAlign.center)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A printer badge beside the sheet's title and the record it covers, with a close button.
class _Header extends StatelessWidget {
  final String title;
  final String subtitle;
  final String closeLabel;
  final double closeSize;

  const _Header({required this.title, required this.subtitle, required this.closeLabel, required this.closeSize});

  static const double _badgeSize = UISpace.space10 + UISpace.space1;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: _badgeSize,
          height: _badgeSize,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.brand50, borderRadius: UIRadius.md),
          child: const AssetSvgWidget(
            url: AssetIcons.printer,
            width: UISpace.iconMd,
            height: UISpace.iconMd,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: UISpace.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitleSmall(title, color: AppColors.fgDefault, maxLines: 1),
              const SizedBox(height: UISpace.space0),
              Caption(subtitle, color: AppColors.fgSoft, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: UISpace.space3),
        Semantics(
          button: true,
          label: closeLabel,
          excludeSemantics: true,
          child: DashboardPressable(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: closeSize,
              height: closeSize,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.bg, shape: BoxShape.circle),
              child: const AssetSvgWidget(
                url: AssetIcons.x,
                width: UISpace.iconMd,
                height: UISpace.iconMd,
                color: AppColors.fgSoft,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum _ReportStatus { idle, downloading, saved }

/// One report: a badge for its kind, its name over where its download stands, and a round button
/// that downloads it, spins while it does, then opens the saved copy.
class _ReportTile extends StatelessWidget {
  final DocumentReportEntity report;
  final _ReportStatus status;
  final bool locked;
  final VoidCallback onTap;

  /// Share the PDF (downloading it first when needed).
  final VoidCallback? onShare;

  const _ReportTile({
    required this.report,
    required this.status,
    required this.locked,
    required this.onTap,
    this.onShare,
  });

  static const double _badgeSize = UISpace.space10 + UISpace.space1;
  static const double _actionSize = UISpace.controlSm;

  /// The badge's icon and tint, by the report's kind.
  static (String, Color, Color) _lookOf(String type) => switch (type) {
    'picking' || 'delivery-slip' => (AssetIcons.package, AppColors.brand50, AppColors.primary),
    'cash-memo' || 'purchase-order' || 'sale-order' => (AssetIcons.receipt, AppColors.success50, AppColors.success700),
    _ => (AssetIcons.fileCheck, AppColors.bgMuted, AppColors.fgSoft),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (icon, fill, ink) = _lookOf(report.type);

    final (String caption, Color captionInk) = switch (status) {
      _ReportStatus.downloading => (l.settlementReportDownloading, AppColors.primary),
      _ReportStatus.saved => (l.settlementReportSaved, AppColors.success700),
      _ReportStatus.idle => (l.settlementReportTapToDownload, AppColors.fgSoft),
    };

    final tile = Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: BoxDecoration(
        color: AppColors.bgDefault,
        borderRadius: UIRadius.lg,
        border: Border.all(color: status == _ReportStatus.downloading ? AppColors.brand100 : AppColors.borderDefault),
        boxShadow: AppShadows.shadow1,
      ),
      child: Row(
        children: [
          Container(
            width: _badgeSize,
            height: _badgeSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: fill, borderRadius: UIRadius.md),
            child: AssetSvgWidget(url: icon, width: UISpace.iconMd, height: UISpace.iconMd, color: ink),
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: LabelBold(
                        report.name,
                        color: AppColors.fgDefault,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: UISpace.space1Half),
                    const _PdfTag(),
                  ],
                ),
                const SizedBox(height: UISpace.space0),
                AnimatedSwitcher(
                  duration: DashboardMotion.of(context, DashboardMotion.quick),
                  child: Caption(
                    caption,
                    key: ValueKey(status),
                    color: captionInk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (onShare != null && status != _ReportStatus.downloading)
            IconButton(
              tooltip: l.reportShare,
              onPressed: locked ? null : onShare,
              icon: const Icon(Icons.share_rounded, color: AppColors.primary, size: UISpace.iconMd),
            ),
          const SizedBox(width: UISpace.space1),
          _ActionButton(status: status, size: _actionSize),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: !locked,
      label: status == _ReportStatus.saved ? l.settlementReportOpenFor(report.name) : l.settlementReportDownloadFor(report.name),
      excludeSemantics: true,
      child: AnimatedOpacity(
        opacity: locked ? 0.5 : 1,
        duration: DashboardMotion.of(context, DashboardMotion.quick),
        child: DashboardPressable(onTap: locked || status == _ReportStatus.downloading ? () {} : onTap, child: tile),
      ),
    );
  }
}

/// The small "PDF" tag beside a report's name.
class _PdfTag extends StatelessWidget {
  const _PdfTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space1Half, vertical: UISpace.space0),
      decoration: const BoxDecoration(color: AppColors.danger50, borderRadius: UIRadius.xs),
      child: Overline(AppLocalizations.of(context)!.settlementReportPdfTag, color: AppColors.danger700),
    );
  }
}

/// Download, a spinner while it runs, then open.
class _ActionButton extends StatelessWidget {
  final _ReportStatus status;
  final double size;

  const _ActionButton({required this.status, required this.size});

  @override
  Widget build(BuildContext context) {
    final (Color fill, Widget child) = switch (status) {
      _ReportStatus.downloading => (
        AppColors.brand50,
        const SizedBox.square(
          dimension: UISpace.iconMd,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
        ),
      ),
      _ReportStatus.saved => (
        AppColors.success50,
        const Icon(Icons.open_in_new_rounded, size: UISpace.iconMd, color: AppColors.success700),
      ),
      _ReportStatus.idle => (
        AppColors.brand50,
        const Icon(Icons.download_rounded, size: UISpace.iconMd, color: AppColors.primary),
      ),
    };

    return AnimatedContainer(
      duration: DashboardMotion.of(context, DashboardMotion.quick),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: AnimatedSwitcher(
        duration: DashboardMotion.of(context, DashboardMotion.quick),
        child: KeyedSubtree(key: ValueKey(status), child: child),
      ),
    );
  }
}

/// Shown when the server lists no reports for the record.
class _EmptyReports extends StatelessWidget {
  final String message;

  const _EmptyReports({required this.message});

  static const double _badgeSize = UISpace.space12;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space4, vertical: UISpace.space6),
      decoration: const BoxDecoration(color: AppColors.bg, borderRadius: UIRadius.lg),
      child: Column(
        children: [
          Container(
            width: _badgeSize,
            height: _badgeSize,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.bgDefault, shape: BoxShape.circle),
            child: const AssetSvgWidget(
              url: AssetIcons.fileCheck,
              width: UISpace.iconLg,
              height: UISpace.iconLg,
              color: AppColors.fgMuted,
            ),
          ),
          const SizedBox(height: UISpace.space3),
          BodySmall(message, color: AppColors.fgSoft, align: TextAlign.center),
        ],
      ),
    );
  }
}
