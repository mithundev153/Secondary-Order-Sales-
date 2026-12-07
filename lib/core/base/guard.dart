import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/api_failure.dart';
import 'package:secondary_sales/core/error/exceptions.dart';
import 'package:secondary_sales/core/error/failures.dart';

/// Runs [action] and returns its result as a [Right], or the [Failure] its exception stands for
/// as a [Left] — the try/catch every repository method would otherwise repeat.
///
/// ```dart
/// @override
/// Future<Either<Failure, Order>> getOrder(int id) => guard(() => remote.getOrder(id));
/// ```
Future<Either<Failure, T>> guard<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on DeviceOtpRequiredException catch (e) {
    return Left(DeviceOtpRequiredFailure(e.message, e.challengeId));
  } on NetworkException catch (e) {
    return Left(NetworkFailure(e.message));
  } on SessionExpiredException catch (e) {
    return Left(SessionExpiredFailure(e.message));
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message));
  } on CacheException catch (e) {
    return Left(CacheFailure(e.message));
  } catch (e) {
    if (isConnectionError(e)) return const Left(NetworkFailure('errorOnConnectivity'));
    return Left(failureFromError(e));
  }
}
