import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/profile/domain/entities/user_profile.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserProfile>> load();
  Future<Either<Failure, UserProfile>> updateContact({
    required String email,
    required String phone,
    required String mobile,
  });
}
