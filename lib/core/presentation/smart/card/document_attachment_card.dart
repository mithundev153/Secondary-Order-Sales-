import 'dart:io';

import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/dashed_border_container.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A form's supporting document: a dashed drop zone until one is picked, then the file itself — a
/// thumbnail for photos — with a way to take it off again.
class DocumentAttachmentCard extends StatelessWidget {
  final String title;

  /// Says whether the document is required or optional, on the right of [title].
  final String trailingText;
  final String uploadText;
  final String hintText;
  final String removeTooltip;
  final File? document;
  final String? name;
  final int? size;
  final bool enabled;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const DocumentAttachmentCard({
    super.key,
    required this.title,
    required this.trailingText,
    required this.uploadText,
    required this.hintText,
    required this.removeTooltip,
    required this.document,
    required this.name,
    required this.size,
    required this.enabled,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final file = document;

    return DashboardSectionCard(
      title: title,
      trailingText: trailingText,
      spacing: UISpace.space3,
      children: [
        if (file == null)
          _DocumentDropZone(uploadText: uploadText, hintText: hintText, onTap: enabled ? onPick : null)
        else
          _AttachedDocumentTile(
            file: file,
            name: name ?? file.uri.pathSegments.last,
            size: size,
            fallbackLabel: title,
            removeTooltip: removeTooltip,
            onRemove: enabled ? onRemove : null,
          ),
      ],
    );
  }
}

class _DocumentDropZone extends StatelessWidget {
  final String uploadText;
  final String hintText;
  final VoidCallback? onTap;

  const _DocumentDropZone({required this.uploadText, required this.hintText, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: UIRadius.md,
        child: DashedBorderContainer(
          color: AppColors.brand100,
          strokeWidth: 1.5,
          borderRadius: UIRadius.radiusMd,
          backgroundColor: AppColors.brand50,
          padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM, vertical: UISpace.space6),
          child: Column(
            children: [
              Container(
                width: UISpace.controlMd,
                height: UISpace.controlMd,
                decoration: const BoxDecoration(color: AppColors.bgDefault, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const AssetSvgWidget(
                  url: AssetIcons.cloudUpload,
                  width: UISpace.iconLg,
                  height: UISpace.iconLg,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: UISpace.space3),
              LabelBold(uploadText, color: AppColors.brand700, align: TextAlign.center),
              const SizedBox(height: UISpace.space0),
              Caption(hintText, color: AppColors.fgMuted, align: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachedDocumentTile extends StatelessWidget {
  final File file;
  final String name;
  final int? size;
  final String fallbackLabel;
  final String removeTooltip;
  final VoidCallback? onRemove;

  const _AttachedDocumentTile({
    required this.file,
    required this.name,
    required this.size,
    required this.fallbackLabel,
    required this.removeTooltip,
    required this.onRemove,
  });

  static const _imageExtensions = {'jpg', 'jpeg', 'png', 'webp', 'heic', 'gif'};

  bool get _isImage => _imageExtensions.contains(name.split('.').last.toLowerCase());

  String? get _sizeLabel {
    final bytes = size;
    if (bytes == null || bytes <= 0) return null;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final fileIcon = Container(
      width: UISpace.controlMd,
      height: UISpace.controlMd,
      color: DashboardTone.brand.soft,
      alignment: Alignment.center,
      child: AssetSvgWidget(
        url: _isImage ? AssetIcons.image : AssetIcons.fileCheck,
        width: UISpace.iconMd,
        height: UISpace.iconMd,
        color: AppColors.primary,
      ),
    );

    return Container(
      padding: const EdgeInsets.all(UISpace.space2),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: UIRadius.md,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: UIRadius.sm,
            child: _isImage
                ? Image.file(
                    file,
                    width: UISpace.controlMd,
                    height: UISpace.controlMd,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fileIcon,
                  )
                : fileIcon,
          ),
          const SizedBox(width: UISpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabelBold(name, color: AppColors.fgDefault, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: UISpace.space0),
                Row(
                  children: [
                    const AssetSvgWidget(
                      url: AssetIcons.circleCheck,
                      width: UISpace.iconXs,
                      height: UISpace.iconXs,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: UISpace.space1),
                    Flexible(
                      child: Caption(
                        _sizeLabel ?? fallbackLabel,
                        color: AppColors.fgMuted,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: UISpace.space2),
          IconButton(
            onPressed: onRemove,
            tooltip: removeTooltip,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.bgDefault,
              minimumSize: const Size.square(UISpace.controlSm),
              fixedSize: const Size.square(UISpace.controlSm),
              shape: const CircleBorder(side: BorderSide(color: AppColors.borderDefault)),
            ),
            icon: const AssetSvgWidget(
              url: AssetIcons.x,
              width: UISpace.iconSm,
              height: UISpace.iconSm,
              color: AppColors.fgMuted,
            ),
          ),
        ],
      ),
    );
  }
}
