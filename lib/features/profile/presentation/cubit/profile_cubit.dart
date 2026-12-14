import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/profile/domain/entities/user_profile.dart';
import 'package:gbserp/features/profile/domain/repositories/profile_repository.dart';

class ProfileState extends Equatable {
  /// Null until the first load arrives; the tab shows the sign-in details meanwhile.
  final UserProfile? profile;
  final bool loading;
  final bool saving;

  /// Why the last load failed.
  final Failure? failure;

  /// Why the last save failed; cleared on the next try.
  final Failure? saveFailure;

  /// Bumped by each successful save, so the edit page knows to close.
  final int saved;

  const ProfileState({
    this.profile,
    this.loading = false,
    this.saving = false,
    this.failure,
    this.saveFailure,
    this.saved = 0,
  });

  @override
  List<Object?> get props => [profile, loading, saving, failure, saveFailure, saved];
}

/// The signed-in user's Odoo profile, shared by the Profile tab and its edit page.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState());

  final ProfileRepository _repository;

  Future<void> load() async {
    if (state.loading) return;
    emit(ProfileState(profile: state.profile, loading: true, saved: state.saved));
    final result = await _repository.load();
    if (isClosed) return;
    result.fold(
      (failure) => emit(ProfileState(profile: state.profile, failure: failure, saved: state.saved)),
      (profile) => emit(ProfileState(profile: profile, saved: state.saved)),
    );
  }

  Future<void> saveContact({required String email, required String phone, required String mobile}) async {
    if (state.saving) return;
    emit(ProfileState(profile: state.profile, saving: true, saved: state.saved));
    final result = await _repository.updateContact(email: email, phone: phone, mobile: mobile);
    if (isClosed) return;
    result.fold(
      (failure) => emit(ProfileState(profile: state.profile, saveFailure: failure, saved: state.saved)),
      (profile) => emit(ProfileState(profile: profile, saved: state.saved + 1)),
    );
  }
}
