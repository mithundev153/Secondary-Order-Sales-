import 'package:equatable/equatable.dart';

/// What the server answers to "forgot password": a code is on its way, and where to.
class PasswordResetChallenge extends Equatable {
  /// Sent back with the code and the new password.
  final String challengeId;

  /// Where the code went, masked: "+880 17•• •••• 21" or "ra•••@genweb2.com". May be empty.
  final String sentTo;

  /// How many digits the code has.
  final int codeLength;

  /// How long before another code can be asked for.
  final Duration resendAfter;

  const PasswordResetChallenge({
    required this.challengeId,
    this.sentTo = '',
    this.codeLength = 6,
    this.resendAfter = const Duration(seconds: 60),
  });

  @override
  List<Object?> get props => [challengeId, sentTo, codeLength, resendAfter];
}
