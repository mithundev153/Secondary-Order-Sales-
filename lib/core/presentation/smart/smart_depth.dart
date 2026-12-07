import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

/// How far a surface stands off the page.
enum SmartDepth {
  /// On the page: no shadow (inputs at rest, ghost buttons).
  flat,

  /// Just off it: chips, small buttons, list badges.
  low,

  /// A card or a button.
  mid,

  /// Floating over everything: dialogs, toasts, the sign-in sheet.
  high,
}

/// The 3D look every widget in `core/presentation/smart` shares, in one place: light comes from
/// above, so a raised surface is a touch lighter at its top with a faint sheen there, sits on a
/// slightly darker "lip", and casts two soft shadows — a tight one where it meets the page and a
/// long one below. A pressed surface sinks: its lip and shadows shrink.
///
/// Tune it for the whole app before `runApp`:
/// - `Smart3D.intensity = 0.4;` — how strong (0 = flat … 1 = full); default [defaultIntensity].
/// - `Smart3D.enabled = false;` — off entirely.
abstract final class Smart3D {
  /// Global switch for the 3D look.
  static bool enabled = true;

  static const double defaultIntensity = 0.5;

  /// How strong the look is, 0 (flat) to 1. Scales the lip, the shadows, the sheen and the shading.
  static double intensity = defaultIntensity;

  static double get _k => enabled ? intensity.clamp(0.0, 1.0) : 0.0;

  static bool get _on => _k > 0;

  /// The two-layer shadow for [depth]. [tint] colours it (a coloured button casts a coloured
  /// shadow); [pressed] flattens it.
  static List<BoxShadow> shadow(SmartDepth depth, {Color tint = AppColors.steel900, bool pressed = false}) {
    if (!_on || depth == SmartDepth.flat) return const [];

    final (contactBlur, contactY, contactAlpha, ambientBlur, ambientY, ambientAlpha) = switch (depth) {
      SmartDepth.flat => (0.0, 0.0, 0.0, 0.0, 0.0, 0.0),
      SmartDepth.low => (2.0, 1.0, 0.12, 6.0, 2.0, 0.08),
      SmartDepth.mid => (3.0, 1.5, 0.12, 14.0, 6.0, 0.10),
      SmartDepth.high => (5.0, 2.0, 0.14, 32.0, 14.0, 0.18),
    };
    final squash = pressed ? 0.4 : 1.0;
    final k = _k;

    return [
      BoxShadow(
        color: tint.withValues(alpha: contactAlpha * k),
        blurRadius: contactBlur * squash,
        offset: Offset(0, contactY * squash),
      ),
      BoxShadow(
        color: tint.withValues(alpha: ambientAlpha * k),
        blurRadius: ambientBlur * (0.6 + 0.4 * k) * squash,
        offset: Offset(0, ambientY * (0.6 + 0.4 * k) * squash),
        spreadRadius: -ambientBlur * 0.15,
      ),
    ];
  }

  /// A fill lit from above: [base] a little lighter at the top, a little deeper at the bottom.
  static Gradient surface(Color base, {double strength = 1}) {
    final s = strength * _k;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [lighten(base, 0.06 * s), base, darken(base, 0.04 * s)],
      stops: const [0, 0.55, 1],
    );
  }

  /// A recessed fill (a text field): a touch darker at the top, as if the light can't reach in.
  static Gradient inset(Color base) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [darken(base, 0.035 * _k), base],
      stops: const [0, 0.45],
    );
  }

  /// The light catching the top of a raised surface: a short white fade laid over it (as a
  /// `foregroundDecoration`), so it works on any shape. Null when 3D is off.
  static Decoration? sheen(BorderRadius radius, {double alpha = 0.3}) {
    if (!_on) return null;
    return BoxDecoration(
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white.withValues(alpha: alpha * _k), Colors.white.withValues(alpha: 0)],
        stops: const [0, 0.22],
      ),
    );
  }

  /// A soft glow in [color] around something important (a focused field, a status icon).
  static List<BoxShadow> glow(Color color, {double alpha = 0.28, double blur = 18}) {
    if (!_on) return const [];
    return [
      BoxShadow(color: color.withValues(alpha: alpha * _k), blurRadius: blur, offset: Offset(0, blur * 0.3)),
    ];
  }

  /// How tall a button's lip is (the darker band it sits on).
  static double lip(double height) => (height >= 48 ? 5.0 : 4.0) * _k;

  /// The lip under a surface of [depth].
  static double lipFor(SmartDepth depth) => switch (depth) {
    SmartDepth.flat => 0,
    SmartDepth.low => 2.0 * _k,
    SmartDepth.mid => 3.0 * _k,
    SmartDepth.high => 4.0 * _k,
  };

  static Color lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  static Color darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

/// Gives any widget the 3D look without touching its insides: a lip under it, the two shadows,
/// the sheen on top, and — with [pressable] — a sink while a finger is on it. Wraps the common
/// widgets (buttons, cards, chips) so they share the smart kit's depth.
///
/// ```dart
/// Smart3DBox(radius: UIRadius.md, lipColor: Smart3D.darken(color, 0.12), pressable: true, child: button)
/// ```
class Smart3DBox extends StatefulWidget {
  final Widget child;

  /// The child's corner radius, so the lip and sheen follow its shape.
  final BorderRadius radius;
  final SmartDepth depth;

  /// The band under the surface; a neutral edge when null. Coloured buttons pass a darker shade of
  /// their own colour.
  final Color? lipColor;

  /// The shadow's colour.
  final Color shadowTint;

  /// Lay the sheen over the top. Off for surfaces where white would wash out the content.
  final bool sheen;

  /// Sink while pressed (buttons, tappable cards). Taps still reach the child.
  final bool pressable;

  const Smart3DBox({
    super.key,
    required this.child,
    required this.radius,
    this.depth = SmartDepth.mid,
    this.lipColor,
    this.shadowTint = AppColors.steel900,
    this.sheen = true,
    this.pressable = false,
  });

  @override
  State<Smart3DBox> createState() => _Smart3DBoxState();
}

class _Smart3DBoxState extends State<Smart3DBox> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (_pressed != pressed && mounted) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    if (Smart3D.intensity <= 0 || !Smart3D.enabled || widget.depth == SmartDepth.flat) return widget.child;

    final lip = Smart3D.lipFor(widget.depth);
    final sunk = widget.pressable && _pressed;

    Widget box = Padding(
      padding: EdgeInsets.only(bottom: lip),
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: lip,
            bottom: -lip,
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                decoration: BoxDecoration(
                  color: widget.lipColor ?? AppColors.steel200,
                  borderRadius: widget.radius,
                  boxShadow: Smart3D.shadow(widget.depth, tint: widget.shadowTint, pressed: sunk),
                ),
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, sunk ? lip * 0.75 : 0, 0),
            foregroundDecoration: widget.sheen ? Smart3D.sheen(widget.radius, alpha: 0.22) : null,
            child: widget.child,
          ),
        ],
      ),
    );

    if (widget.pressable) {
      box = Listener(
        onPointerDown: (_) => _press(true),
        onPointerUp: (_) => _press(false),
        onPointerCancel: (_) => _press(false),
        child: box,
      );
    }
    return box;
  }
}
