import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Draws its child [lift] pixels higher than it would sit and takes up that much less height — a
/// CSS negative top margin. Use it to overlap a card onto a header whose height depends on its
/// content, where a [Stack] with a fixed offset can't know how far down to start.
///
/// The child still paints, and takes taps, over the lifted strip outside this box's own bounds.
class LiftedBox extends SingleChildRenderObjectWidget {
  final double lift;

  const LiftedBox({super.key, required this.lift, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => RenderLiftedBox(lift);

  @override
  void updateRenderObject(BuildContext context, RenderLiftedBox renderObject) => renderObject.lift = lift;
}

class RenderLiftedBox extends RenderShiftedBox {
  RenderLiftedBox(this._lift) : super(null);

  double _lift;

  set lift(double value) {
    if (value == _lift) return;
    _lift = value;
    markNeedsLayout();
  }

  Size _sizeFor(Size childSize, BoxConstraints constraints) =>
      constraints.constrain(Size(childSize.width, max(0, childSize.height - _lift)));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return _sizeFor(child.getDryLayout(constraints), constraints);
  }

  @override
  double computeMinIntrinsicHeight(double width) => max(0, super.computeMinIntrinsicHeight(width) - _lift);

  @override
  double computeMaxIntrinsicHeight(double width) => max(0, super.computeMaxIntrinsicHeight(width) - _lift);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(0, -_lift);
    size = _sizeFor(child.size, constraints);
  }

  /// The lifted strip lies outside [size], so the child is hit tested directly rather than after
  /// the usual bounds check — as [RenderTransform] does.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!hitTestChildren(result, position: position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}
