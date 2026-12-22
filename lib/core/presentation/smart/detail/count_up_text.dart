import 'package:flutter/material.dart';

/// Turns on [CountUpText] for the screen under it — e.g. an order's details, where the figures
/// count up as the page opens. Without it (forms, reviews where totals change as you type) the
/// figures are shown as they are.
class CountUpScope extends InheritedWidget {
  final bool enabled;

  const CountUpScope({super.key, this.enabled = true, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CountUpScope>()?.enabled ?? false;

  @override
  bool updateShouldNotify(CountUpScope old) => old.enabled != enabled;
}

/// Shows [text] with every number in it counting up from zero — "৳ 1,160.00", "12 Pcs", "3 / 10
/// Kg" — keeping its decimals and its grouping (1,234,567 or the Indian 12,34,567). When the text
/// changes later, the numbers glide from the old ones to the new. Only under a [CountUpScope];
/// still when the phone asks for reduced motion.
class CountUpText extends StatefulWidget {
  final String text;
  final Widget Function(String text) builder;
  final Duration duration;

  const CountUpText(
    this.text, {
    super.key,
    required this.builder,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText> with SingleTickerProviderStateMixin {
  static final RegExp _number = RegExp(r'\d[\d,]*(?:\.\d+)?');

  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);

  /// The numbers counted from (zeros at first, the old ones after a change).
  List<double> _from = const [];
  bool _started = false;

  static List<double> _values(String text) => [
    for (final m in _number.allMatches(text)) double.tryParse(m.group(0)!.replaceAll(',', '')) ?? 0,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!CountUpScope.of(context) || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _controller.value = 1;
      return;
    }
    _from = List.filled(_values(widget.text).length, 0);
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(CountUpText old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text) return;
    final before = _values(old.text);
    final after = _values(widget.text);
    final animate = CountUpScope.of(context) && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (!animate || before.length != after.length) {
      _controller.value = 1;
      return;
    }
    // Glide from what was on screen.
    final t = _curve.value;
    _from = [for (var i = 0; i < before.length; i++) _lerp(_from.length > i ? _from[i] : before[i], before[i], t)];
    _controller.forward(from: 0);
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// [value] written like [sample]: the same decimals, and commas only if it had them, in its
  /// grouping (Indian when a group of two digits shows).
  static String _write(double value, String sample) {
    final dot = sample.indexOf('.');
    final decimals = dot < 0 ? 0 : sample.length - dot - 1;
    final fixed = value.toStringAsFixed(decimals);
    if (!sample.contains(',')) return fixed;
    final parts = fixed.split('.');
    final whole = parts.first;
    final groups = sample.split('.').first.split(',');
    final indian = groups.length > 2 && groups.sublist(1, groups.length - 1).any((g) => g.length == 2);
    final out = StringBuffer();
    if (indian && whole.length > 3) {
      final head = whole.substring(0, whole.length - 3);
      final tail = whole.substring(whole.length - 3);
      final pairs = <String>[];
      for (var end = head.length; end > 0; end -= 2) {
        pairs.insert(0, head.substring(end - 2 < 0 ? 0 : end - 2, end));
      }
      out
        ..write(pairs.join(','))
        ..write(',')
        ..write(tail);
    } else {
      for (var i = 0; i < whole.length; i++) {
        if (i > 0 && (whole.length - i) % 3 == 0) out.write(',');
        out.write(whole[i]);
      }
    }
    if (parts.length > 1) out.write('.${parts[1]}');
    return out.toString();
  }

  String _frame(double t) {
    if (t >= 1) return widget.text;
    final targets = _values(widget.text);
    var i = 0;
    return widget.text.replaceAllMapped(_number, (m) {
      final to = targets[i];
      final from = _from.length > i ? _from[i] : 0.0;
      i++;
      return _write(_lerp(from, to, t), m.group(0)!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, _) => widget.builder(_frame(_controller.isCompleted ? 1 : _curve.value)),
    );
  }
}
