import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/notifications/domain/entities/app_notification.dart';
import 'package:gbserp/features/notifications/domain/repositories/notification_repository.dart';

class NotificationsState extends Equatable {
  final List<AppNotification> items;
  final bool loading;
  final Failure? failure;

  const NotificationsState({this.items = const [], this.loading = false, this.failure});

  int get unread => items.where((n) => !n.read).length;

  NotificationsState copyWith({List<AppNotification>? items, bool? loading, Failure? Function()? failure}) =>
      NotificationsState(
        items: items ?? this.items,
        loading: loading ?? this.loading,
        failure: failure == null ? this.failure : failure(),
      );

  @override
  List<Object?> get props => [items, loading, failure];
}

/// The user's notifications, for the bell (its unread count) and the notifications page. One
/// instance for the dashboard; the page gets the same one, so reading there clears the bell.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, failure: () => null));
    final result = await _repository.getNotifications();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: () => failure)),
      (items) => emit(NotificationsState(items: items)),
    );
  }

  /// Shown as read at once; the server is told in the background.
  Future<void> markRead(String id) async {
    if (!state.items.any((n) => n.id == id && !n.read)) return;
    emit(state.copyWith(items: [for (final n in state.items) n.id == id ? n.markedRead() : n]));
    await _repository.markRead(id);
  }

  Future<void> markAllRead() async {
    if (state.unread == 0) return;
    emit(state.copyWith(items: [for (final n in state.items) n.read ? n : n.markedRead()]));
    await _repository.markAllRead();
  }
}
