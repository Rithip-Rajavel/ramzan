import 'package:timezone/timezone.dart' as tz;

class DateTimeUtils {
  static DateTime parseTime(String time, DateTime date) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    
    return DateTime(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    );
  }

  static tz.TZDateTime parseTimeToTimeZone(String time, DateTime date, tz.Location location) {
    final localTime = parseTime(time, date);
    return tz.TZDateTime.from(localTime, location);
  }

  static String formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String formatTimeWithPeriod(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  static DateTime? getNextOccurrence(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final timeToday = DateTime(today.year, today.month, today.day, time.hour, time.minute);
    
    if (timeToday.isAfter(now)) {
      return timeToday;
    } else {
      return timeToday.add(const Duration(days: 1));
    }
  }

  static Duration getTimeUntil(DateTime targetTime) {
    final now = DateTime.now();
    return targetTime.difference(now);
  }

  static String formatDuration(Duration duration) {
    if (duration.isNegative) {
      return '00:00:00';
    }
    
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  static int getCurrentRamadanDay(List<DateTime> ramadanDates) {
    final now = DateTime.now();
    for (int i = 0; i < ramadanDates.length; i++) {
      if (isSameDay(now, ramadanDates[i])) {
        return i + 1;
      }
    }
    return 0;
  }

  static String formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    final day = date.day;
    final year = date.year;
    
    return '$weekday, $month $day, $year';
  }
}
