import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secondary_sales/core/base/guard.dart';
import 'package:secondary_sales/core/error/exceptions.dart';
import 'package:secondary_sales/core/error/failures.dart';

void main() {
  test('a result comes back as Right', () async {
    expect(await guard(() async => 42), const Right<Failure, int>(42));
  });

  test('each exception becomes its failure', () async {
    expect(await guard<int>(() => throw ServerException('bad')), const Left<Failure, int>(ServerFailure('bad')));
    expect(
      await guard<int>(() => throw NetworkException('errorOnConnectivity')),
      const Left<Failure, int>(NetworkFailure('errorOnConnectivity')),
    );
    expect(
      await guard<int>(() => throw DeviceOtpRequiredException(message: 'verify', challengeId: 9)),
      const Left<Failure, int>(DeviceOtpRequiredFailure('verify', 9)),
    );
  });
}
