import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// Documents going with a record: a photo taken now, or files picked (PDF, images); each
/// removable before saving. Used by the order form (PO, documents) and the new-customer request
/// (trade licence, NID…). [title] and [hint] default to the order's.
class OrderAttachmentsCard extends StatelessWidget {
  final List<OrderAttachment> files;
  final ValueChanged<OrderAttachment> onAdd;
  final ValueChanged<OrderAttachment> onRemove;
  final String? title;
  final String? hint;

  const OrderAttachmentsCard({
    super.key,
    required this.files,
    required this.onAdd,
    required this.onRemove,
    this.title,
    this.hint,
  });

  Future<void> _takePhoto() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70, maxWidth: 1800);
    if (photo == null) return;
    onAdd(OrderAttachment(path: photo.path, name: photo.name, size: await photo.length()));
  }

  Future<void> _chooseFiles() async {
    // file_picker 10.3.10 (pinned in pubspec.yaml): FilePicker.platform, a nullable result.
    final picked = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
    );
    for (final f in picked?.files ?? const <PlatformFile>[]) {
      if (f.path case final path?) onAdd(OrderAttachment(path: path, name: f.name, size: f.size));
    }
  }

  static String _size(int bytes) =>
      bytes >= 1024 * 1024 ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB' : '${(bytes / 1024).ceil()} KB';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return DashboardSectionCard(
      title: title ?? l.salesAttachments,
      spacing: UISpace.space3,
      children: [
        Caption(hint ?? l.salesAttachmentsHint, color: AppColors.fgMuted),
        for (final f in files)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2),
            decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.lg),
            child: Row(
              children: [
                Icon(
                  f.isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined,
                  color: f.isImage ? SmartTone.info.ink : SmartTone.danger.ink,
                ),
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BodySmall(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Caption(_size(f.size), color: AppColors.fgMuted),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l.salesRemove,
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => onRemove(f),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: SmartButton.outline(label: l.salesTakePhoto, icon: Icons.photo_camera_outlined, onPressed: _takePhoto),
            ),
            const SizedBox(width: UISpace.space2),
            Expanded(
              child: SmartButton.outline(label: l.salesChooseFile, icon: Icons.attach_file_rounded, onPressed: _chooseFiles),
            ),
          ],
        ),
      ],
    );
  }
}
