import 'package:flutter_test/flutter_test.dart';
import 'package:sihhati_app/models/medication.dart';
import 'package:sihhati_app/models/sleep_entry.dart';
import 'package:sihhati_app/models/user_settings.dart';
import 'package:sihhati_app/models/water_entry.dart';
import 'package:sihhati_app/utils/arabic_date_utils.dart';

void main() {
  group('SleepEntry', () {
    test('calculates overnight duration accurately', () {
      final entry = SleepEntry(
        id: 's1',
        date: DateTime(2026, 12, 24),
        bedTimeHour: 23,
        bedTimeMinute: 15,
        wakeTimeHour: 6,
        wakeTimeMinute: 45,
        quality: 4,
      );

      expect(entry.durationMinutes, 450);
      expect(entry.durationHours, 7.5);
      expect(entry.formattedDuration, '7 س 30 د');
      expect(entry.qualityLabel, 'جيد');
    });

    test('computes recommended bedtimes for 6, 5, and 4 sleep cycles', () {
      final options = SleepEntry.recommendedBedtimes(
        wakeHour: 6,
        wakeMinute: 30,
      );

      expect(options.length, 3);
      expect(options[0].cycles, 6);
      expect(options[0].hour, 21);
      expect(options[0].minute, 15);
      expect(options[1].cycles, 5);
      expect(options[1].hour, 22);
      expect(options[1].minute, 45);
      expect(options[2].cycles, 4);
      expect(options[2].hour, 0);
      expect(options[2].minute, 15);
    });

    test('round-trips JSON serialization', () {
      final original = SleepEntry(
        id: 's_json',
        date: DateTime(2026, 12, 24),
        bedTimeHour: 22,
        bedTimeMinute: 30,
        wakeTimeHour: 6,
        wakeTimeMinute: 0,
        quality: 5,
        notes: 'نوم عميق',
      );
      final restored = SleepEntry.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.bedTimeHour, 22);
      expect(restored.wakeTimeHour, 6);
      expect(restored.quality, 5);
      expect(restored.notes, 'نوم عميق');
    });
  });

  group('Medication & Water serialization', () {
    test('Medication round-trips JSON correctly', () {
      const med = Medication(
        id: 'med1',
        name: 'فيتامين D3',
        dosage: '1000 وحدة',
        category: MedicationCategory.vitamin,
        mealTiming: MedicationMealTiming.afterMeal,
        times: [MedicationSchedule(hour: 13, minute: 30)],
        notes: 'بعد الغداء',
      );

      final restored = Medication.fromJson(med.toJson());
      expect(restored.name, med.name);
      expect(restored.category, MedicationCategory.vitamin);
      expect(restored.mealTiming, MedicationMealTiming.afterMeal);
      expect(restored.times.first.formattedArabic, '1:30 م');
    });

    test('WaterEntry round-trips JSON correctly', () {
      final entry = WaterEntry(
        id: 'w1',
        amountMl: 330,
        timestamp: DateTime(2026, 12, 24, 10, 15),
        label: 'قارورة صغيرة',
      );

      final restored = WaterEntry.fromJson(entry.toJson());
      expect(restored.id, 'w1');
      expect(restored.amountMl, 330);
      expect(restored.label, 'قارورة صغيرة');
    });

    test('UserSettings round-trips JSON correctly', () {
      const settings = UserSettings(
        userName: 'أمين',
        dailyWaterGoalMl: 3000,
        defaultCupSizeMl: 330,
        dailySleepGoalHours: 7.5,
        isDarkMode: true,
      );

      final restored = UserSettings.fromJson(settings.toJson());
      expect(restored.userName, 'أمين');
      expect(restored.dailyWaterGoalMl, 3000);
      expect(restored.defaultCupSizeMl, 330);
      expect(restored.dailySleepGoalHours, 7.5);
      expect(restored.isDarkMode, true);
    });
  });

  group('ArabicDateUtils', () {
    test('formats 12-hour times and durations cleanly', () {
      expect(ArabicDateUtils.formatTime12h(0, 5), '12:05 ص');
      expect(ArabicDateUtils.formatTime12h(12, 0), '12:00 م');
      expect(ArabicDateUtils.formatTime12h(21, 30), '9:30 م');
      expect(ArabicDateUtils.formatDurationMinutes(120), '2 س');
      expect(ArabicDateUtils.formatDurationMinutes(45), '45 د');
      expect(ArabicDateUtils.formatDurationMinutes(135), '2 س 15 د');
    });
  });
}
