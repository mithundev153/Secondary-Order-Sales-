import 'dart:math';

/// Random version 4 UUIDs (RFC 9562) for records made on the phone, such as an action queued
/// offline. The server keys repeats on them, so a resent action is never applied twice.
abstract final class OfflineUuid {
  static final Random _random = Random.secure();

  /// A new UUID, such as `6f1c2a9e-4b7d-4e8a-9c21-7d4e5f6a8b90`.
  static String v4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC variant

    final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
