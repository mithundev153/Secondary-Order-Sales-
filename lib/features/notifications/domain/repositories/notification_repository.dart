import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/notifications/domain/entities/app_notification.dart';

abstract class NotificationRepository {
  /// The user's notifications, newest first.
  Future<Either<Failure, List<AppNotification>>> getNotifications();

  /// Marks one as read.
  Future<Either<Failure, Unit>> markRead(String id);

  /// Marks every one as read.
  Future<Either<Failure, Unit>> markAllRead();
}
