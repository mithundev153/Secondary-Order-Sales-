import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/auth/domain/usecases/password_usecases.dart';

class ChangePasswordState extends Equatable {
  final bool loading;
  final Failure? failure;
  final bool done;

  const ChangePasswordState({this.loading = false, this.failure, this.done = false});

  @override
  List<Object?> get props => [loading, failure, done];
}

/// Change password from the profile: the current password and a new one.
class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit(this._changePassword) : super(const ChangePasswordState());

  final ChangePasswordUseCase _changePassword;

  Future<void> submit({required String currentPassword, required String newPassword}) async {
    emit(const ChangePasswordState(loading: true));
    final result = await _changePassword(currentPassword: currentPassword, newPassword: newPassword);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => ChangePasswordState(failure: failure),
        (_) => const ChangePasswordState(done: true),
      ),
    );
  }
}
