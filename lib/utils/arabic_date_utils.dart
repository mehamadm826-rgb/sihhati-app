class ArabicDateUtils {
  ArabicDateUtils._();

  static const List<String> weekdays = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> shortWeekdays = [
    'إث',
    'ثل',
    'أر',
    'خم',
    'جم',
    'سب',
    'أح',
  ];

  static const List<String> months = [
    'جانفي',
    'فيفري',
    'مارس',
    'أفريل',
    'ماي',
    'جوان',
    'جويلية',
    'أوت',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String timeKey(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatFullDate(DateTime date) {
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return '$weekday، ${date.day} $month ${date.year}';
  }

  static String formatDayMonth(DateTime date) {
    final month = months[date.month - 1];
    return '${date.day} $month';
  }

  static String formatShortWeekday(DateTime date) {
    return shortWeekdays[date.weekday - 1];
  }

  static String formatTime12h(int hour, int minute) {
    final isPm = hour >= 12;
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final m = minute.toString().padLeft(2, '0');
    final period = isPm ? 'م' : 'ص';
    return '$displayHour:$m $period';
  }

  static String formatDateTime12h(DateTime dateTime) {
    return formatTime12h(dateTime.hour, dateTime.minute);
  }

  static String formatDurationMinutes(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours == 0) return '$minutes د';
    if (minutes == 0) return '$hours س';
    return '$hours س $minutes د';
  }

  static String greetingForHour(int hour) {
    if (hour >= 5 && hour < 12) return 'صباح الخير';
    if (hour >= 12 && hour < 17) return 'نهارك سعيد';
    return 'مساء الخير';
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
