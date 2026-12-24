import '../models/medication.dart';
import '../models/user_settings.dart';
import '../utils/arabic_date_utils.dart';

class ReminderItem {
  final String title;
  final String subtitle;
  final String timeLabel;
  final String category;

  const ReminderItem({
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.category,
  });
}

/// Manages local reminder schedules across the app.
///
/// Works out of the box across Android, iOS, and Web without extra native setup.
/// To enable background OS push alerts on Android/iOS, connect
/// `flutter_local_notifications` and `timezone` inside [syncReminders].
class NotificationService {
  List<ReminderItem> _scheduled = [];

  List<ReminderItem> get scheduledReminders => List.unmodifiable(_scheduled);

  void syncReminders({
    required UserSettings settings,
    required List<Medication> medications,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final items = <ReminderItem>[];

    if (settings.waterReminderEnabled) {
      final interval = settings.waterReminderIntervalMinutes.clamp(30, 360);
      final next = current.add(Duration(minutes: interval));
      items.add(
        ReminderItem(
          title: 'تذكير شرب الماء',
          subtitle: 'كل ${ArabicDateUtils.formatDurationMinutes(interval)} (+${settings.defaultCupSizeMl} مل)',
          timeLabel: ArabicDateUtils.formatDateTime12h(next),
          category: 'water',
        ),
      );
    }

    for (final med in medications.where((m) => m.isActive)) {
      for (final slot in med.times) {
        items.add(
          ReminderItem(
            title: 'موعد دواء: ${med.name}',
            subtitle: '${med.dosage} • ${med.mealTiming.label}',
            timeLabel: slot.formattedArabic,
            category: 'medication',
          ),
        );
      }
    }

    if (settings.bedtimeReminderEnabled) {
      items.add(
        ReminderItem(
          title: 'موعد الاستعداد للنوم',
          subtitle: 'هدف النوم: ${settings.dailySleepGoalHours.toStringAsFixed(settings.dailySleepGoalHours % 1 == 0 ? 0 : 1)} ساعات',
          timeLabel: ArabicDateUtils.formatTime12h(
            settings.bedtimeReminderHour,
            settings.bedtimeReminderMinute,
          ),
          category: 'sleep',
        ),
      );
    }

    _scheduled = items;
  }
}
