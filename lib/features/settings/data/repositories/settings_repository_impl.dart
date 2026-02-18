import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:ramadan_reminder/core/constants/app_constants.dart';
import 'package:ramadan_reminder/core/errors/exceptions.dart';
import 'package:ramadan_reminder/core/errors/failures.dart';
import 'package:ramadan_reminder/features/settings/domain/entities/notification_settings.dart';
import 'package:ramadan_reminder/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  @override
  Future<Either<Failure, NotificationSettings>> getNotificationSettings() async {
    try {
      final sharedPreferences = await SharedPreferences.getInstance();
      final settingsJson = sharedPreferences.getString(AppConstants.sharedPreferencesKey);
      
      if (settingsJson == null) {
        return const Right(NotificationSettings());
      }
      
      final Map<String, dynamic> settingsMap = json.decode(settingsJson);
      final settings = NotificationSettings(
        enableSehriNotifications: settingsMap['enableSehriNotifications'] ?? true,
        enableIftarNotifications: settingsMap['enableIftarNotifications'] ?? true,
        enableOneHourBefore: settingsMap['enableOneHourBefore'] ?? true,
        enableThirtyMinutesBefore: settingsMap['enableThirtyMinutesBefore'] ?? true,
        enableTenMinutesBefore: settingsMap['enableTenMinutesBefore'] ?? true,
      );
      
      return Right(settings);
    } catch (e) {
      return Left(CacheFailure('Failed to load settings: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveNotificationSettings(NotificationSettings settings) async {
    try {
      final sharedPreferences = await SharedPreferences.getInstance();
      
      final settingsMap = {
        'enableSehriNotifications': settings.enableSehriNotifications,
        'enableIftarNotifications': settings.enableIftarNotifications,
        'enableOneHourBefore': settings.enableOneHourBefore,
        'enableThirtyMinutesBefore': settings.enableThirtyMinutesBefore,
        'enableTenMinutesBefore': settings.enableTenMinutesBefore,
      };
      
      final settingsJson = json.encode(settingsMap);
      final success = await sharedPreferences.setString(AppConstants.sharedPreferencesKey, settingsJson);
      
      if (!success) {
        throw CacheException('Failed to save settings to SharedPreferences');
      }
      
      return Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to save settings: $e'));
    }
  }
}
