import 'package:material_ui/material_ui.dart';

import '../utils/arabic_date_utils.dart';

enum MedicationCategory {
  pill('حبوب', Icons.medication_rounded, 0xFF0D9488),
  capsule('كبسولة', Icons.healing_rounded, 0xFF2563EB),
  syrup('شراب', Icons.local_drink_rounded, 0xFF7C3AED),
  vitamin('فيتامينات', Icons.wb_sunny_rounded, 0xFFD97706),
  injection('حقنة', Icons.vaccines_rounded, 0xFFDC2626),
  drops('قطرة', Icons.water_drop_rounded, 0xFF0284C7);

  final String label;
  final IconData icon;
  final int defaultColorValue;

  const MedicationCategory(this.label, this.icon, this.defaultColorValue);
}

enum MedicationMealTiming {
  beforeMeal('قبل الأكل'),
  afterMeal('بعد الأكل'),
  withMeal('مع الأكل'),
  anytime('في أي وقت');

  final String label;
  const MedicationMealTiming(this.label);
}

class MedicationSchedule {
  final int hour;
  final int minute;

  const MedicationSchedule({
    required this.hour,
    required this.minute,
  });

  int get totalMinutes => hour * 60 + minute;

  String get timeKey => ArabicDateUtils.timeKey(hour, minute);

  String get formattedArabic => ArabicDateUtils.formatTime12h(hour, minute);

  Map<String, dynamic> toJson() {
    return {
      'hour': hour,
      'minute': minute,
    };
  }

  factory MedicationSchedule.fromJson(Map<String, dynamic> json) {
    return MedicationSchedule(
      hour: (json['hour'] as num).toInt(),
      minute: (json['minute'] as num).toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicationSchedule &&
          other.hour == hour &&
          other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

class Medication {
  final String id;
  final String name;
  final String dosage;
  final MedicationCategory category;
  final MedicationMealTiming mealTiming;
  final List<MedicationSchedule> times;
  final int colorValue;
  final String notes;
  final bool isActive;

  const Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.category,
    this.mealTiming = MedicationMealTiming.afterMeal,
    required this.times,
    int? colorValue,
    this.notes = '',
    this.isActive = true,
  }) : colorValue = colorValue ?? 0xFF0D9488;

  Color get color => Color(colorValue);

  Medication copyWith({
    String? id,
    String? name,
    String? dosage,
    MedicationCategory? category,
    MedicationMealTiming? mealTiming,
    List<MedicationSchedule>? times,
    int? colorValue,
    String? notes,
    bool? isActive,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      category: category ?? this.category,
      mealTiming: mealTiming ?? this.mealTiming,
      times: times ?? this.times,
      colorValue: colorValue ?? this.colorValue,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'category': category.name,
      'mealTiming': mealTiming.name,
      'times': times.map((t) => t.toJson()).toList(),
      'colorValue': colorValue,
      'notes': notes,
      'isActive': isActive,
    };
  }

  factory Medication.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'pill';
    final mealTimingName = json['mealTiming'] as String? ?? 'afterMeal';
    final rawTimes = (json['times'] as List<dynamic>? ?? [])
        .map((item) => MedicationSchedule.fromJson(item as Map<String, dynamic>))
        .toList();

    return Medication(
      id: json['id'] as String,
      name: json['name'] as String,
      dosage: json['dosage'] as String,
      category: MedicationCategory.values.firstWhere(
        (c) => c.name == categoryName,
        orElse: () => MedicationCategory.pill,
      ),
      mealTiming: MedicationMealTiming.values.firstWhere(
        (m) => m.name == mealTimingName,
        orElse: () => MedicationMealTiming.afterMeal,
      ),
      times: rawTimes,
      colorValue: (json['colorValue'] as num?)?.toInt(),
      notes: json['notes'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

class MedicationLog {
  final String medicationId;
  final String dateKey;
  final String timeKey;
  final DateTime takenAt;

  const MedicationLog({
    required this.medicationId,
    required this.dateKey,
    required this.timeKey,
    required this.takenAt,
  });

  String get compositeKey => '${medicationId}_${dateKey}_$timeKey';

  Map<String, dynamic> toJson() {
    return {
      'medicationId': medicationId,
      'dateKey': dateKey,
      'timeKey': timeKey,
      'takenAt': takenAt.toIso8601String(),
    };
  }

  factory MedicationLog.fromJson(Map<String, dynamic> json) {
    return MedicationLog(
      medicationId: json['medicationId'] as String,
      dateKey: json['dateKey'] as String,
      timeKey: json['timeKey'] as String,
      takenAt: DateTime.parse(json['takenAt'] as String),
    );
  }
}

class ScheduledMedicationDose {
  final Medication medication;
  final MedicationSchedule schedule;
  final bool isTaken;
  final DateTime? takenAt;

  const ScheduledMedicationDose({
    required this.medication,
    required this.schedule,
    required this.isTaken,
    this.takenAt,
  });
}
