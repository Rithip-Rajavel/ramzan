import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../ramzan/domain/entities/ramadan_day.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize timezone
      tz.initializeTimeZones();
      
      // Use UTC as default timezone for consistency
      tz.setLocalLocation(tz.getLocation('UTC'));

      // Initialize Android settings
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // Initialize iOS settings
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create notification channel (Android)
      if (Platform.isAndroid) {
        await _createNotificationChannel();
      }

      _isInitialized = true;
      debugPrint('NotificationService initialized successfully');
    } catch (e) {
      throw NotificationException('Failed to initialize notifications: $e');
    }
  }

  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel androidNotificationChannel =
        AndroidNotificationChannel(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      description: AppConstants.notificationChannelDescription,
      importance: Importance.max,
      enableVibration: true,
      playSound: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidNotificationChannel);
  }

  Future<bool> requestPermissions() async {
    if (Platform.isIOS) {
      final bool? result = await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return result ?? false;
    } else if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      final bool? grantedNotificationPermission =
          await androidImplementation?.requestNotificationsPermission();
      
      return grantedNotificationPermission ?? false;
    }
    return false;
  }

  Future<void> scheduleAllRamadanNotifications(
    List<RamadanDay> ramadanDays,
    bool enableSehri,
    bool enableIftar,
    List<int> selectedOffsets,
  ) async {
    await cancelAllNotifications();

    for (final day in ramadanDays) {
      await scheduleDayNotifications(day, enableSehri, enableIftar, selectedOffsets);
    }
  }

  Future<void> scheduleDayNotifications(
    RamadanDay day,
    bool enableSehri,
    bool enableIftar,
    List<int> selectedOffsets,
  ) async {
    if (enableSehri) {
      for (final offset in selectedOffsets) {
        await _scheduleNotification(
          day: day,
          type: NotificationType.sehri,
          offset: offset,
          targetTime: day.sehri,
        );
      }
    }

    if (enableIftar) {
      for (final offset in selectedOffsets) {
        await _scheduleNotification(
          day: day,
          type: NotificationType.iftar,
          offset: offset,
          targetTime: day.iftar,
        );
      }
    }
  }

  Future<void> _scheduleNotification({
    required RamadanDay day,
    required String type,
    required int offset,
    required DateTime targetTime,
  }) async {
    try {
      final scheduledTime = targetTime.subtract(Duration(minutes: offset));
      
      // Don't schedule if the time is in the past
      if (scheduledTime.isBefore(DateTime.now())) {
        debugPrint('Skipping past notification: $type day ${day.day} at $scheduledTime');
        return;
      }

      final tz.TZDateTime scheduledTzTime = tz.TZDateTime.from(scheduledTime, tz.local);

      final String title = _getNotificationTitle(type, offset);
      final String body = _getNotificationBody(type, targetTime);

      final int notificationId = _generateNotificationId(day.day, type, offset);

      AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.max,
        priority: Priority.high,
        showWhen: false,
        icon: '@mipmap/ic_launcher',
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(body),
      );

      const DarwinNotificationDetails iOSPlatformChannelSpecifics =
          DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      );

      NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics,
      );

      try {
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          notificationId,
          title,
          body,
          scheduledTzTime,
          platformChannelSpecifics,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        // Fallback to inexact scheduling if exact alarms are not permitted
        if (e.toString().contains('exact_alarms_not_permitted')) {
          debugPrint('Exact alarms not permitted, falling back to inexact scheduling');
          await _flutterLocalNotificationsPlugin.zonedSchedule(
            notificationId,
            title,
            body,
            scheduledTzTime,
            platformChannelSpecifics,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        } else {
          rethrow;
        }
      }

      debugPrint('Scheduled notification: ID $notificationId, $title at $scheduledTzTime');
    } catch (e) {
      debugPrint('Failed to schedule notification: $e');
      throw NotificationException('Failed to schedule notification: $e');
    }
  }

  String _getNotificationTitle(String type, int offset) {
    final String timeText = _getTimeText(offset);
    final String capitalizedType = type[0].toUpperCase() + type.substring(1);
    return '$capitalizedType in $timeText';
  }

  String _getNotificationBody(String type, DateTime targetTime) {
    final String formattedTime = DateTimeUtils.formatTimeWithPeriod(targetTime);
    final String capitalizedType = type[0].toUpperCase() + type.substring(1);
    return "Today's $capitalizedType time is $formattedTime";
  }

  String _getTimeText(int offset) {
    if (offset == 60) return '1 hour';
    if (offset == 30) return '30 minutes';
    if (offset == 10) return '10 minutes';
    return '$offset minutes';
  }

  int _generateNotificationId(int day, String type, int offset) {
    final int typeCode = type == NotificationType.sehri ? 1 : 2;
    final int offsetCode = offset == 60 ? 1 : (offset == 30 ? 2 : 3);
    return (day * 100) + (typeCode * 10) + offsetCode;
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
    debugPrint('All notifications cancelled');
  }

  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelNotificationsForDay(int day, {String? type}) async {
    for (final offset in AppConstants.notificationOffsets) {
      if (type == null || type == NotificationType.sehri) {
        final sehriId = _generateNotificationId(day, NotificationType.sehri, offset);
        await cancelNotification(sehriId);
      }
      if (type == null || type == NotificationType.iftar) {
        final iftarId = _generateNotificationId(day, NotificationType.iftar, offset);
        await cancelNotification(iftarId);
      }
    }
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  Future<void> rescheduleAll(
    List<RamadanDay> ramadanDays,
    bool enableSehri,
    bool enableIftar,
    List<int> selectedOffsets,
  ) async {
    await cancelAllNotifications();
    await scheduleAllRamadanNotifications(ramadanDays, enableSehri, enableIftar, selectedOffsets);
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    debugPrint('Notification tapped: ${notificationResponse.payload}');
    // Handle navigation or other actions when notification is tapped
  }

  bool get isInitialized => _isInitialized;
}
