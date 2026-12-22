import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class DeviceOtpRequiredFailure extends Failure {
  final int challengeId;
  const DeviceOtpRequiredFailure(super.message, this.challengeId);

  @override
  List<Object> get props => [message, challengeId];
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// A request rejected before it reached the network, because the values it
/// carries break a rule the domain enforces.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// A session the server no longer accepts, so its account has to sign in again.
class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure(super.message);
}

/// The phone is offline and the data asked for was never downloaded by a sync, so there is
/// nothing to show until it is back online.
class OfflineDataMissingFailure extends Failure {
  const OfflineDataMissingFailure(super.message);
}

/// Google Play or the App Store could not check for, start, or finish an app update.
class StoreFailure extends Failure {
  const StoreFailure(super.message);
}
