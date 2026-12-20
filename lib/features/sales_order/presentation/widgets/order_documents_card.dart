import 'dart:io';

import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/presentation/smart/dialogs/app_error_dialog.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/date_time_helper.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';

/// The files on an order in Odoo — what was uploaded with it from the app or the web. Pictures
/// show as thumbnails and open full screen; other files open in the phone's own app.
class OrderDocumentsCard extends StatefulWidget {
  final Future<Either<Failure, List<OrderDocument>>> Function() load;
  final Future<Either<Failure, String>> Function(OrderDocument document) file;

  const OrderDocumentsCard({super.key, required this.load, required this.file});

  @override
  State<OrderDocumentsCard> createState() => _OrderDocumentsCardState();
}

class _OrderDocumentsCardState extends State<OrderDocumentsCard> {
  late Future<Either<Failure, List<OrderDocument>>> _documents = widget.load();

  /// Downloads once per document: thumbnails and opening share it.
  final Map<int, Future<Either<Failure, String>>> _files = {};

  Future<Either<Failure, String>> _fileOf(OrderDocument d) => _files[d.id] ??= widget.file(d).then((result) {
    if (result.isLeft()) _files.remove(d.id); // a failed download can be tried again
    return result;
  });

  Future<void> _open(OrderDocument d) async {
    final l = AppLocalizations.of(context)!;
    final result = await _fileOf(d);
    if (!mounted) return;
    await result.fold(
      (failure) => AppErrorDialog.show(context: context, message: ErrorText.ofFailure(l, failure)),
      (path) async {
        if (d.isImage) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => _ImageViewer(path: path, name: d.name)),
          );
          return;
        }
        final opened = await OpenFile.open(path, type: d.mimetype.isEmpty ? null : d.mimetype);
        if (opened.type != ResultType.done && mounted) {
          // No app on the phone opens it: hand it to the share sheet instead.
          await Share.shareXFiles([XFile(path, name: d.name, mimeType: d.mimetype.isEmpty ? null : d.mimetype)]);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FutureBuilder<Either<Failure, List<OrderDocument>>>(
      future: _documents,
      builder: (context, snap) {
        final result = snap.data;
        return DashboardSectionCard(
          title: l.salesDocuments,
          trailingText: result?.fold((_) => null, (docs) => '${docs.length}'),
          spacing: UISpace.space2,
          children: [
            if (result == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(UISpace.space3),
                  child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2)),
                ),
              )
            else
              ...result.fold(
                (failure) => [
                  Caption(ErrorText.ofFailure(l, failure), color: AppColors.danger),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SmartButton.ghost(
                      label: l.retry,
                      icon: Icons.refresh_rounded,
                      size: SmartButtonSize.sm,
                      onPressed: () => setState(() => _documents = widget.load()),
                    ),
                  ),
                ],
                (docs) => docs.isEmpty
                    ? [Caption(l.salesDocumentsNone, color: AppColors.fgMuted)]
                    : [
                        // Pictures first as a strip of thumbnails, then the other files as rows.
                        if (docs.any((d) => d.isImage))
                          Wrap(
                            spacing: UISpace.space2,
                            runSpacing: UISpace.space2,
                            children: [
                              for (final d in docs.where((d) => d.isImage))
                                _Thumb(document: d, file: _fileOf(d), onTap: () => _open(d)),
                            ],
                          ),
                        for (final d in docs.where((d) => !d.isImage)) _FileRow(document: d, onTap: () => _open(d)),
                        Caption(l.salesDocumentsHint, color: AppColors.fgMuted),
                      ],
              ),
          ],
        );
      },
    );
  }
}

class _Thumb extends StatelessWidget {
  final OrderDocument document;
  final Future<Either<Failure, String>> file;
  final VoidCallback onTap;

  const _Thumb({required this.document, required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const side = 84.0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: side,
          height: side,
          color: AppColors.bgMuted,
          child: FutureBuilder<Either<Failure, String>>(
            future: file,
            builder: (context, snap) {
              final path = snap.data?.fold((_) => null, (p) => p);
              if (snap.data == null) {
                return const Center(child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)));
              }
              if (path == null) return const Icon(Icons.broken_image_outlined, color: AppColors.fgMuted);
              return Image.file(
                File(path),
                fit: BoxFit.cover,
                cacheWidth: 240,
                errorBuilder: (_, _, _) => const Icon(Icons.image_outlined, color: AppColors.fgMuted),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  final OrderDocument document;
  final VoidCallback onTap;

  const _FileRow({required this.document, required this.onTap});

  String _size(int bytes) => bytes >= 1024 * 1024
      ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
      : bytes >= 1024
      ? '${(bytes / 1024).toStringAsFixed(0)} KB'
      : '$bytes B';

  @override
  Widget build(BuildContext context) {
    final d = document;
    final meta = [
      if (d.size > 0) _size(d.size),
      if (d.at case final at?) DateTimeHelper.toDate(date: at, format: 'dd MMM yyyy'),
      if (d.author.isNotEmpty) d.author,
    ].join(' · ');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: UISpace.space2),
        child: Row(
          children: [
            Icon(
              d.isPdf ? Icons.picture_as_pdf_outlined : Icons.insert_drive_file_outlined,
              color: d.isPdf ? AppColors.danger : AppColors.fgMuted,
            ),
            const SizedBox(width: UISpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelBold(d.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (meta.isNotEmpty) Caption(meta, color: AppColors.fgMuted),
                ],
              ),
            ),
            const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.fgMuted),
          ],
        ),
      ),
    );
  }
}

/// A picture full screen: pinch to zoom, share from the top bar.
class _ImageViewer extends StatelessWidget {
  final String path;
  final String name;

  const _ImageViewer({required this.path, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => Share.shareXFiles([XFile(path, name: name)]),
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          maxScale: 5,
          child: Image.file(
            File(path),
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
          ),
        ),
      ),
    );
  }
}
