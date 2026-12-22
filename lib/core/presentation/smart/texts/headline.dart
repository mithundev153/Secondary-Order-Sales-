import 'package:flutter/material.dart';

/// ======================================================
/// HEADLINE LARGE (H2)
/// ------------------------------------------------------
/// Uses: TextTheme.headlineLarge
///
/// Inter:
/// - Font Size: 30
/// - Font Weight: 700
/// - Line Height: 1.15
///
/// Hind Siliguri:
/// - Font Size: 30
/// - Font Weight: 700
/// - Line Height: 1.3
/// ======================================================
class HeadlineLarge extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;

  const HeadlineLarge(
    this.text, {
    super.key,
    this.color,
    this.align,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// HEADLINE MEDIUM (H3)
/// ------------------------------------------------------
/// Uses: TextTheme.headlineMedium
///
/// Inter:
/// - Font Size: 24
/// - Font Weight: 600
/// - Line Height: 1.3
///
/// Hind Siliguri:
/// - Font Size: 24
/// - Font Weight: 600
/// - Line Height: 1.4
/// ======================================================
class HeadlineMedium extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;

  const HeadlineMedium(
    this.text, {
    super.key,
    this.color,
    this.align,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// HEADLINE SMALL (design system: title)
/// ------------------------------------------------------
/// Uses: TextTheme.headlineSmall
///
/// Sheet and dialog titles, section heads.
///
/// Inter:
/// - Font Size: 20
/// - Font Weight: 700
/// - Line Height: 28px (1.4)
/// - Letter Spacing: -0.01em
///
/// Hind Siliguri (bn-title):
/// - Font Size: 20
/// - Font Weight: 600
/// - Line Height: 30px (1.5)
/// ======================================================
class HeadlineSmall extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const HeadlineSmall(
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
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// HEADLINE EXTRA SMALL (H5)
/// ------------------------------------------------------
/// Uses: TextTheme.headlineSmall
///
/// Inter:
/// - Font Size: 18
/// - Font Weight: 600
/// - Line Height: 1.4
///
/// Hind Siliguri:
/// - Font Size: 18
/// - Font Weight: 600
/// - Line Height: 1.5
/// ======================================================
class HeadlineExtraSmall extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;

  const HeadlineExtraSmall(
    this.text, {
    super.key,
    this.color,
    this.align,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? '',
      textAlign: align ?? TextAlign.left,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: color,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// ======================================================
/// DISPLAY LARGE (design system: display)
/// ------------------------------------------------------
/// Uses: TextTheme.displayLarge
///
/// Big KPI figures on dashboards. Tabular figures.
///
/// Inter:
/// - Font Size: 32
/// - Font Weight: 800
/// - Line Height: 40px (1.25)
/// - Letter Spacing: -0.02em
///
/// Hind Siliguri (no bn-display; 700 is its heaviest weight):
/// - Font Size: 32
/// - Font Weight: 700
/// - Line Height: 1.4
/// ======================================================
class DisplayLarge extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const DisplayLarge(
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
      style: Theme.of(context).textTheme.displayLarge?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// TITLE LARGE (design system: title-lg)
/// ------------------------------------------------------
/// Uses: TextTheme.displayMedium
///
/// Screen titles in large app bars; figures in a ring.
///
/// Inter:
/// - Font Size: 24
/// - Font Weight: 800
/// - Line Height: 32px (1.33)
/// - Letter Spacing: -0.01em
///
/// Hind Siliguri (bn-title-lg):
/// - Font Size: 24
/// - Font Weight: 700
/// - Line Height: 36px (1.5)
/// ======================================================
class TitleLarge extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const TitleLarge(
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
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
        color: color,
      ),
    );
  }
}

/// ======================================================
/// TITLE SMALL (design system: title-sm)
/// ------------------------------------------------------
/// Uses: TextTheme.displaySmall
///
/// Card titles, list-row titles, app bar titles.
///
/// Inter:
/// - Font Size: 17
/// - Font Weight: 600
/// - Line Height: 24px (1.41)
///
/// Hind Siliguri:
/// - Font Size: 17
/// - Font Weight: 600
/// - Line Height: 1.5
/// ======================================================
class TitleSmall extends StatelessWidget {
  final String? text;
  final Color? color;
  final TextAlign? align;
  final TextOverflow? overflow;
  final int? maxLines;

  const TitleSmall(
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
      style: Theme.of(context).textTheme.displaySmall?.copyWith(
        color: color,
      ),
    );
  }
}
