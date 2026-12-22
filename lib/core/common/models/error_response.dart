class ApiError {
  final String? code;
  final String? message;
  final ErrorDetails? details;

  ApiError({
    this.code,
    this.message,
    this.details,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code'],
      message: json['message'],
      details: json['details'] != null ? ErrorDetails.fromJson(json['details']) : null,
    );
  }
}

class ErrorDetails {
  final int? challengeId;
  final String? otpState;
  final int? otpTtlMinutes;

  ErrorDetails({
    this.challengeId,
    this.otpState,
    this.otpTtlMinutes,
  });

  factory ErrorDetails.fromJson(Map<String, dynamic> json) {
    return ErrorDetails(
      challengeId: json['challenge_id'],
      otpState: json['otp_state'],
      otpTtlMinutes: json['otp_ttl_minutes'],
    );
  }
}
