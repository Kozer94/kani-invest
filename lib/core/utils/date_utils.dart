import 'package:intl/intl.dart';

class AppDateUtils {
  static const String arabicDateFormat = 'yyyy/MM/dd';
  static const String arabicTimeFormat = 'hh:mm a';
  static const String arabicDateTimeFormat = 'yyyy/MM/dd hh:mm a';
  
  static const String englishDateFormat = 'MM/dd/yyyy';
  static const String englishTimeFormat = 'hh:mm a';
  static const String englishDateTimeFormat = 'MM/dd/yyyy hh:mm a';

  static String formatDate(DateTime date, {bool isArabic = true}) {
    final format = isArabic ? arabicDateFormat : englishDateFormat;
    return DateFormat(format).format(date);
  }

  static String formatTime(DateTime time, {bool isArabic = true}) {
    final format = isArabic ? arabicTimeFormat : englishTimeFormat;
    return DateFormat(format).format(time);
  }

  static String formatDateTime(DateTime dateTime, {bool isArabic = true}) {
    final format = isArabic ? arabicDateTimeFormat : englishDateTimeFormat;
    return DateFormat(format).format(dateTime);
  }

  static String formatRelativeDate(DateTime date, {bool isArabic = true}) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return isArabic ? 'الآن' : 'Now';
        }
        return isArabic ? 'منذ ${difference.inMinutes} دقيقة' : '${difference.inMinutes} minutes ago';
      }
      return isArabic ? 'منذ ${difference.inHours} ساعة' : '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return isArabic ? 'أمس' : 'Yesterday';
    } else if (difference.inDays < 7) {
      return isArabic ? 'منذ ${difference.inDays} أيام' : '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return isArabic ? 'منذ $weeks أسبوع' : '$weeks weeks ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return isArabic ? 'منذ $months شهر' : '$months months ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return isArabic ? 'منذ $years سنة' : '$years years ago';
    }
  }

  static String formatDuration(Duration duration, {bool isArabic = true}) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return isArabic 
          ? '$hours ساعة $minutes دقيقة'
          : '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return isArabic 
          ? '$minutes دقيقة $seconds ثانية'
          : '${minutes}m ${seconds}s';
    } else {
      return isArabic 
          ? '$seconds ثانية'
          : '${seconds}s';
    }
  }

  static DateTime? parseDate(String dateString, {bool isArabic = true}) {
    try {
      final format = isArabic ? arabicDateFormat : englishDateFormat;
      return DateFormat(format).parse(dateString);
    } catch (e) {
      return null;
    }
  }

  static DateTime? parseDateTime(String dateTimeString, {bool isArabic = true}) {
    try {
      final format = isArabic ? arabicDateTimeFormat : englishDateTimeFormat;
      return DateFormat(format).parse(dateTimeString);
    } catch (e) {
      return null;
    }
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year && 
           date.month == yesterday.month && 
           date.day == yesterday.day;
  }

  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    return date.isAfter(weekStart.subtract(const Duration(days: 1))) && 
           date.isBefore(weekEnd.add(const Duration(days: 1)));
  }

  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  static bool isThisYear(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year;
  }
}
