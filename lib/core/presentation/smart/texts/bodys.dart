import 'package:flutter/material.dart';

/// ======================================================
/// BODY LARGE (design system: body-lg)
/// ------------------------------------------------------
/// Uses: TextTheme.bodyLarge
///
/// Long-form text, empty-state body.
///
/// Inter:
/// - Font Size: 16
/// - Font Weight: 400
/// - Line Height: 24px (1.5)
///
/// Hind Siliguri (bn-body-lg):
/// - Font Size: 16
/// - Font Weight: 400
/// - Line Height: 26px (1.625)
/// ======================================================
class BodyLarge extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const BodyLarge(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// BODY SMALL (design system: body)
/// ------------------------------------------------------
/// Uses: TextTheme.bodyMedium
///
/// Default text in rows, cards and forms.
///
/// Inter:
/// - Font Size: 14
/// - Font Weight: 400
/// - Line Height: 20px (1.43)
///
/// Hind Siliguri (bn-body):
/// - Font Size: 15
/// - Font Weight: 400
/// - Line Height: 24px (1.6)
/// ======================================================
class BodySmall extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const BodySmall(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// LABEL
/// ------------------------------------------------------
/// Uses: TextTheme.labelLarge
///
/// Inter:
/// - Font Size: 14
/// - Font Weight: 500
/// - Line Height: 20px (1.43)
///
/// Hind Siliguri:
/// - Font Size: 15
/// - Font Weight: 500
/// - Line Height: 22px (1.47)
/// ======================================================
class Label extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const Label(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// LABEL BOLD (design system: label, body-strong)
/// ------------------------------------------------------
/// Uses: TextTheme.labelLarge
///
/// Buttons, tabs, input labels; amounts inside body text.
///
/// Inter:
/// - Font Size: 14
/// - Font Weight: 600
/// - Line Height: 20px (1.43)
/// - Letter Spacing: 0.005em
///
/// Hind Siliguri (bn-label):
/// - Font Size: 15
/// - Font Weight: 600
/// - Line Height: 22px (1.47)
/// ======================================================
class LabelBold extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const LabelBold(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// ======================================================
/// CAPTION (design system: caption)
/// ------------------------------------------------------
/// Uses: TextTheme.labelSmall
///
/// Metadata, helper text, chip text.
///
/// Inter:
/// - Font Size: 12
/// - Font Weight: 600
/// - Line Height: 16px (1.33)
///
/// Hind Siliguri (bn-caption):
/// - Font Size: 13
/// - Font Weight: 500
/// - Line Height: 20px (1.54)
///
/// Default Color:
/// - AppColors.fgSoft
/// ======================================================
class Caption extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;
  final TextDecoration? decoration;
  final Color? decorationColor;

  const Caption(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
    this.decoration,
    this.decorationColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: color,
        decoration: decoration,
        decorationColor: decorationColor,
      ),
    );
  }
}

/// ======================================================
/// CAPTION BOLD (caption, 600 in both scripts)
/// ------------------------------------------------------
/// Uses: TextTheme.labelSmall
///
/// Status chip text and emphasis inside captions. Same as [Caption] for Inter; Hind Siliguri's
/// bn-caption is 500, so this is the way to get a bold Bangla caption.
///
/// Inter:
/// - Font Size: 12
/// - Font Weight: 600
/// - Line Height: 16px (1.33)
///
/// Hind Siliguri:
/// - Font Size: 13
/// - Font Weight: 600
/// - Line Height: 20px (1.54)
///
/// Default Color:
/// - AppColors.fgSoft
/// ======================================================
class CaptionBold extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const CaptionBold(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// ======================================================
/// CAPTION Small
/// ------------------------------------------------------
/// Uses: TextTheme.labelSmall
///
/// Inter:
/// - Font Size: 10
/// - Font Weight: 500
/// - Line Height: 1.33
///
/// Hind Siliguri:
/// - Font Size: 10
/// - Font Weight: 500
/// - Line Height: 1.54
///
/// Default Color:
/// - AppColors.fgSoft
/// ======================================================
class CaptionSmall extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;
  final TextDecoration? decoration;
  final Color? decorationColor;

  const CaptionSmall(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
    this.decoration,
    this.decorationColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: color,
        decoration: decoration,
        decorationColor: decorationColor,
        fontSize: 10,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// ======================================================
/// EYEBROW
/// ------------------------------------------------------
/// Uses: TextTheme.labelMedium
///
/// Inter:
/// - Font Size: 12
/// - Font Weight: 600
/// - Line Height: 1.3
///
/// Hind Siliguri:
/// - Font Size: 12
/// - Font Weight: 600
/// - Line Height: 1.5
///
/// Default Color:
/// - AppColors.fgSoft
/// ======================================================
class Eyebrow extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const Eyebrow(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// OVERLINE (design system: overline)
/// ------------------------------------------------------
/// Uses: TextTheme.labelMedium
///
/// Group headers in lists and the label above a KPI figure. Always uppercase.
///
/// Inter:
/// - Font Size: 11
/// - Font Weight: 600
/// - Line Height: 16px (1.45)
/// - Letter Spacing: 0.06em
///
/// Hind Siliguri:
/// - Font Size: 11
/// - Font Weight: 600
/// - Line Height: 16px (1.45)
///
/// Default Color:
/// - AppColors.fgSoft
/// ======================================================
class Overline extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const Overline(
    this.text, {
    super.key,
    this.color,
    this.align,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      (text ?? '').toUpperCase(),
      textAlign: align ?? TextAlign.left,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: color,
        fontSize: 11,
        height: 16 / 11,
        letterSpacing: 0.66,
      ),
    );
  }
}
