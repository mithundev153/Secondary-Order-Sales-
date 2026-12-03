import 'dart:math';

/// How long to wait before trying a change again: 15 s, 30 s, 1 min, 2 min … up to 30 min, with a
/// little randomness so many phones coming online together don't all hit the server at once.
abstract final class Backoff {
  static const base = Duration(seconds: 15);
  static const max = Duration(minutes: 30);

  /// The wait after the [attempt]-th failure (1 = the first).
  static Duration after(int attempt, {Random? random}) {
    final exponent = (attempt - 1).clamp(0, 16);
    final seconds = min(base.inSeconds * pow(2, exponent).toInt(), max.inSeconds);
    // ±20 %
    final jitter = 0.8 + (random ?? _random).nextDouble() * 0.4;
    return Duration(milliseconds: min((seconds * 1000 * jitter).round(), max.inMilliseconds));
  }

  static final _random = Random();
}
