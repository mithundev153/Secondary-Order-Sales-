import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Checks a password on the phone without keeping the password: PBKDF2-HMAC-SHA256 with a random
/// salt, so what is stored cannot be turned back into the password, and trying guesses is slow.
abstract final class PasswordHasher {
  /// Enough to make guessing slow, little enough to check in well under a second on a phone.
  static const defaultIterations = 20000;

  /// A new random salt.
  static List<int> salt([int length = 16]) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  /// The key for [password] — on a background isolate, so the UI never stutters.
  static Future<List<int>> derive(String password, List<int> salt, {int iterations = defaultIterations}) =>
      Isolate.run(() => pbkdf2(password, salt, iterations: iterations));

  /// PBKDF2-HMAC-SHA256 (RFC 8018), [length] bytes.
  static List<int> pbkdf2(String password, List<int> salt, {int iterations = defaultIterations, int length = 32}) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final out = <int>[];

    for (var block = 1; out.length < length; block++) {
      var u = hmac.convert([...salt, (block >> 24) & 0xff, (block >> 16) & 0xff, (block >> 8) & 0xff, block & 0xff]).bytes;
      final t = List<int>.of(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var k = 0; k < t.length; k++) {
          t[k] ^= u[k];
        }
      }
      out.addAll(t);
    }
    return out.sublist(0, length);
  }

  /// Compares in the same time whatever the bytes, so the time taken gives nothing away.
  static bool same(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
