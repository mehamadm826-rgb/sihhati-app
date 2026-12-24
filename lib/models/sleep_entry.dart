import '../utils/arabic_date_utils.dart';

class SleepCycleOption {
  final int cycles;
  final int hour;
  final int minute;
  final String formattedTime;
  final String durationLabel;

  const SleepCycleOption({
    required this.cycles,
    required this.hour,
    required this.minute,
    required this.formattedTime,
    required this.durationLabel,
  });
}

class SleepEntry {
  final String id;
  final DateTime date;
  final int bedTimeHour;
  final int bedTimeMinute;
  final int wakeTimeHour;
  final int wakeTimeMinute;
  final int quality; // 1..5
  final String notes;

  const SleepEntry({
    required this.id,
    required this.date,
    required this.bedTimeHour,
    required this.bedTimeMinute,
    required this.wakeTimeHour,
    required this.wakeTimeMinute,
    required this.quality,
    this.notes = '',
  });

  int get durationMinutes {
    final bedTotal = bedTimeHour * 60 + bedTimeMinute;
    final wakeTotal = wakeTimeHour * 60 + wakeTimeMinute;
    final diff = wakeTotal - bedTotal;
    if (diff <= 0) {
      return diff + 24 * 60;
    }
    return diff;
  }

  double get durationHours => durationMinutes / 60.0;

  String get formattedDuration =>
      ArabicDateUtils.formatDurationMinutes(durationMinutes);

  String get formattedBedTime =>
      ArabicDateUtils.formatTime12h(bedTimeHour, bedTimeMinute);

  String get formattedWakeTime =>
      ArabicDateUtils.formatTime12h(wakeTimeHour, wakeTimeMinute);

  String get qualityLabel {
    switch (quality) {
      case 1:
        return 'سيئ';
      case 2:
        return 'متعب';
      case 3:
        return 'مقبول';
      case 4:
        return 'جيد';
      case 5:
        return 'ممتاز';
      default:
        return 'جيد';
    }
  }

  static List<SleepCycleOption> recommendedBedtimes({
    required int wakeHour,
    required int wakeMinute,
  }) {
    final wakeTotal = wakeHour * 60 + wakeMinute;
    const fallAsleepMinutes = 15;
    final cyclesList = [6, 5, 4];

    return cyclesList.map((cycles) {
      final sleepMinutes = cycles * 90 + fallAsleepMinutes;
      var bedTotal = (wakeTotal - sleepMinutes) % (24 * 60);
      if (bedTotal < 0) bedTotal += 24 * 60;
      final h = bedTotal ~/ 60;
      final m = bedTotal % 60;
      return SleepCycleOption(
        cycles: cycles,
        hour: h,
        minute: m,
        formattedTime: ArabicDateUtils.formatTime12h(h, m),
        durationLabel: ArabicDateUtils.formatDurationMinutes(cycles * 90),
      );
    }).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'bedTimeHour': bedTimeHour,
      'bedTimeMinute': bedTimeMinute,
      'wakeTimeHour': wakeTimeHour,
      'wakeTimeMinute': wakeTimeMinute,
      'quality': quality,
      'notes': notes,
    };
  }

  factory SleepEntry.fromJson(Map<String, dynamic> json) {
    return SleepEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      bedTimeHour: (json['bedTimeHour'] as num).toInt(),
      bedTimeMinute: (json['bedTimeMinute'] as num).toInt(),
      wakeTimeHour: (json['wakeTimeHour'] as num).toInt(),
      wakeTimeMinute: (json['wakeTimeMinute'] as num).toInt(),
      quality: (json['quality'] as num).toInt().clamp(1, 5),
      notes: json['notes'] as String? ?? '',
    );
  }
}
