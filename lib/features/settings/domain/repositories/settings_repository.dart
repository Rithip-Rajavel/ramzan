import 'package:dartz/dartz.dart';
import 'package:ramadan_reminder/core/errors/failures.dart';
import 'package:ramadan_reminder/features/settings/domain/entities/notification_settings.dart';

abstract class SettingsRepository {
  Future<Either<Failure, NotificationSettings>> getNotificationSettings();
  Future<Either<Failure, void>> saveNotificationSettings(NotificationSettings settings);
}
