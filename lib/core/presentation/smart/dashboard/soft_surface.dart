import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

/// A light white surface for the main tabs: a hairline border and a faint, wide shadow instead of
/// a heavy drop shadow, so stacked cards read as one calm page. With [onTap] it ripples and sinks
/// a little under the finger.
class SoftCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;

  /// A colour strip down the left edge (e.g. an order's status).
  final Color? accent;

  const SoftCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(UISpace.space4),
    this.radius = const BorderRadius.all(Radius.circular(20)),
    this.accent,
  });

  static const List<BoxShadow> shadow = [
    BoxShadow(color: Color(0x0D0F172A), blurRadius: 16, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x080F172A), blurRadius: 2, offset: Offset(0, 1)),
  ];

  @override
  State<SoftCard> createState() => _SoftCardState();
}

class _SoftCardState extends State<SoftCard> {
  bool _down = false;

  void _press(bool down) {
    if (widget.onTap != null && _down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    Widget content = Padding(padding: widget.padding, child: widget.child);
    if (accent != null) {
      content = Stack(
        children: [
          content,
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(width: 4, color: accent),
          ),
        ],
      );
    }

    return AnimatedScale(
      scale: _down ? 0.98 : 1,
      duration: DashboardMotion.of(context, DashboardMotion.quick),
      curve: DashboardMotion.standard,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgDefault,
          borderRadius: widget.radius,
          border: Border.all(color: AppColors.borderDefault),
          boxShadow: SoftCard.shadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: widget.radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: _press,
            splashColor: AppColors.primary.withValues(alpha: 0.06),
            highlightColor: AppColors.primary.withValues(alpha: 0.03),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// The top of a main tab: a large title, a muted line under it (e.g. "1,513 customers"), and an
/// optional widget on the right — the same on Orders, Customers and Profile.
class TabPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const TabPageHeader({super.key, required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: UISpace.space4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault, height: 1.1),
                ),
                if (subtitle case final s? when s.isNotEmpty) ...[
                  const SizedBox(height: UISpace.space1),
                  AnimatedSwitcher(
                    duration: DashboardMotion.of(context, DashboardMotion.quick),
                    child: Caption(s, key: ValueKey(s), color: AppColors.fgMuted),
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A small upper-case label over a group of rows ("ACCOUNT", "WORK").
class SoftSectionLabel extends StatelessWidget {
  final String text;

  const SoftSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(UISpace.space1, UISpace.space6, 0, UISpace.space2),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.fgMuted,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

/// Fades its child in again each time [active] turns true — a tab coming into view — while
/// keeping the child (and its state) alive. Only a short, soft fade: nothing moves.
class TabEntrance extends StatefulWidget {
  final bool active;
  final Widget child;

  const TabEntrance({super.key, required this.active, required this.child});

  @override
  State<TabEntrance> createState() => _TabEntranceState();
}

class _TabEntranceState extends State<TabEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );

  @override
  void didUpdateWidget(TabEntrance old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0.35);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      child: widget.child,
    );
  }
}
