import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/profile/domain/entities/user_profile.dart';

abstract class ProfileRepository {
  /// The signed-in user's profile, fresh from the server.
  Future<Either<Failure, UserProfile>> load();

  /// Saves the contact details the user may change themselves, and returns the profile after.
  Future<Either<Failure, UserProfile>> updateContact({required String email, required String phone, required String mobile});
}
