class AppConstants {
  static const String ramadanDataAssetPath = 'assets/json/ramadan_2026.json';
  static const String notificationChannelId = 'ramadan_reminder_channel';
  static const String notificationChannelName = 'Ramadan Reminders';
  static const String notificationChannelDescription = 'Notifications for Sehri and Iftar times';
  
  static const String sharedPreferencesKey = 'ramadan_settings';
  
  static const int maxNotificationId = 9999;
  static const int notificationIdBase = 1000;
  
  static const List<int> notificationOffsets = [
    60, // 1 hour before
    30, // 30 minutes before
    10, // 10 minutes before
  ];
}

class NotificationType {
  static const String sehri = 'sehri';
  static const String iftar = 'iftar';
}

class NotificationOffset {
  static const int oneHour = 60;
  static const int thirtyMinutes = 30;
  static const int tenMinutes = 10;
}
