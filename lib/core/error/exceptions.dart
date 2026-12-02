class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

class DeviceOtpRequiredException implements Exception {
  final String message;
  final int challengeId;
  DeviceOtpRequiredException({required this.message, required this.challengeId});
}

class CacheException implements Exception {
  final String message;
  CacheException(this.message);
}

/// The server turned a session down, e.g. a refresh token it no longer accepts.
class SessionExpiredException implements Exception {
  final String message;
  SessionExpiredException(this.message);
}

/// The server could not be reached: no connection, or no answer in time.
class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
}

/// Google Play or the App Store could not check for, start, or finish an app update.
class StoreException implements Exception {
  final String message;
  StoreException(this.message);
}
