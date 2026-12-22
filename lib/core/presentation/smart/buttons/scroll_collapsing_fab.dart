import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/buttons/app_floating_action_button.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

/// [child] with a compact [AppFloatingActionButton] floating at its bottom end: icon and label
/// while the user is at the top or scrolling back up, closing to the icon alone while they
/// scroll [child] down, so the button stays out of the way of the rows.
///
/// Every list tab with a main action uses this, so the button looks and moves the same on each.
/// A list inside [child] should leave [clearance] under its last row.
class ScrollCollapsingFab extends StatefulWidget {
  final Widget child;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Put on the button itself, e.g. for tests to find and tap it.
  final Key? buttonKey;

  /// On a long press; the [label] unless set, e.g. why a disabled button can't be used.
  final String? tooltip;

  const ScrollCollapsingFab({
    super.key,
    required this.child,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.buttonKey,
    this.tooltip,
    this.lift = 0,
  });

  /// Extra room under the button, e.g. to clear the phone's navigation bar on a page without a
  /// bottom bar. The phone's own bottom inset is added to it.
  final double lift;

  /// The button's gap from the edges.
  static const double margin = UISpace.paddingM;

  /// Room a list should leave under its last row, so the button never covers it.
  static const double clearance = margin + AppFloatingActionButton.compactSize + UISpace.space6;

  @override
  State<ScrollCollapsingFab> createState() => _ScrollCollapsingFabState();
}

class _ScrollCollapsingFabState extends State<ScrollCollapsingFab> {
  /// Whether the button shows its label. A notifier rather than state, so a scroll rebuilds the
  /// button alone and not the list it floats over.
  final ValueNotifier<bool> _open = ValueNotifier(true);

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  bool _onScroll(UserScrollNotification notification) {
    final open = AppFloatingActionButton.extendedOnScroll(notification);
    if (open != null) _open.value = open;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<UserScrollNotification>(onNotification: _onScroll, child: widget.child),
        Positioned(
          right: ScrollCollapsingFab.margin,
          bottom: ScrollCollapsingFab.margin +
              (widget.lift > 0 ? widget.lift + MediaQuery.viewPaddingOf(context).bottom : 0),
          child: ValueListenableBuilder<bool>(
            valueListenable: _open,
            builder: (context, open, _) => AppFloatingActionButton(
              key: widget.buttonKey,
              compact: true,
              extended: open,
              icon: widget.icon,
              label: widget.label,
              // Always set: the label is hidden once the button closes, and a tooltip that came
              // and went with it would rebuild the button and cut its animation short.
              tooltip: widget.tooltip ?? widget.label,
              onPressed: widget.onPressed,
            ),
          ),
        ),
      ],
    );
  }
}
