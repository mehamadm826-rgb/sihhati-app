import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../models/sleep_entry.dart';
import '../models/user_settings.dart';
import '../models/water_entry.dart';
import '../services/health_tips.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../utils/arabic_date_utils.dart';

class DailyMetricPoint {
  final DateTime date;
  final String label;
  final double value;
  final bool isToday;

  const DailyMetricPoint({
    required this.date,
    required this.label,
    required this.value,
    required this.isToday,
  });
}

class HealthController extends ChangeNotifier {
  final StorageService _storage;
  final NotificationService _notifications;

  UserSettings _settings = const UserSettings();
  List<WaterEntry> _waterEntries = [];
  List<Medication> _medications = [];
  List<MedicationLog> _medicationLogs = [];
  List<SleepEntry> _sleepEntries = [];
  bool _isLoaded = false;
  int _tipOffset = 0;

  HealthController({
    StorageService? storage,
    NotificationService? notifications,
  })  : _storage = storage ?? StorageService(),
        _notifications = notifications ?? NotificationService();

  bool get isLoaded => _isLoaded;
  UserSettings get settings => _settings;
  List<WaterEntry> get waterEntries => List.unmodifiable(_waterEntries);
  List<Medication> get medications => List.unmodifiable(_medications);
  List<MedicationLog> get medicationLogs => List.unmodifiable(_medicationLogs);
  List<SleepEntry> get sleepEntries => List.unmodifiable(_sleepEntries);
  List<ReminderItem> get scheduledReminders =>
      _notifications.scheduledReminders;

  HealthTip get currentTip {
    final baseIndex =
        DateTime.now().difference(DateTime(2026, 1, 1)).inDays.abs();
    return HealthTips.all[(baseIndex + _tipOffset) % HealthTips.all.length];
  }

  void nextTip() {
    _tipOffset++;
    notifyListeners();
  }

  Future<void> initialize() async {
    final initialized = await _storage.isInitialized();
    _settings = await _storage.loadSettings();

    if (!initialized) {
      await seedSampleData(persist: true);
      await _storage.markInitialized();
    } else {
      _waterEntries = await _storage.loadWaterEntries();
      _medications = await _storage.loadMedications();
      _medicationLogs = await _storage.loadMedicationLogs();
      _sleepEntries = await _storage.loadSleepEntries();
      _sortCollections();
    }

    _notifications.syncReminders(
      settings: _settings,
      medications: _medications,
    );
    _isLoaded = true;
    notifyListeners();
  }

  void _sortCollections() {
    _waterEntries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _sleepEntries.sort((a, b) => b.date.compareTo(a.date));
  }

  String _generateId(String prefix) {
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }

  // -------------------- WATER --------------------

  List<WaterEntry> get todayWaterEntries {
    final now = DateTime.now();
    return _waterEntries
        .where((entry) => ArabicDateUtils.isSameDay(entry.timestamp, now))
        .toList();
  }

  int get todayWaterMl =>
      todayWaterEntries.fold(0, (sum, entry) => sum + entry.amountMl);

  int get remainingWaterMl =>
      (_settings.dailyWaterGoalMl - todayWaterMl).clamp(0, 99999);

  double get waterProgress {
    if (_settings.dailyWaterGoalMl <= 0) return 0;
    return (todayWaterMl / _settings.dailyWaterGoalMl).clamp(0.0, 1.0);
  }

  int get waterStreakDays {
    var streak = 0;
    final today = ArabicDateUtils.startOfDay(DateTime.now());
    for (var i = 0; i < 30; i++) {
      final day = today.subtract(Duration(days: i));
      final total = _waterTotalForDay(day);
      if (total >= _settings.dailyWaterGoalMl) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }
    return streak;
  }

  int _waterTotalForDay(DateTime day) {
    return _waterEntries
        .where((e) => ArabicDateUtils.isSameDay(e.timestamp, day))
        .fold(0, (sum, e) => sum + e.amountMl);
  }

  List<DailyMetricPoint> last7DaysWater() {
    final today = ArabicDateUtils.startOfDay(DateTime.now());
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      return DailyMetricPoint(
        date: day,
        label: ArabicDateUtils.formatShortWeekday(day),
        value: _waterTotalForDay(day).toDouble(),
        isToday: index == 6,
      );
    });
  }

  Future<void> addWater(int amountMl, {String label = 'كوب ماء'}) async {
    if (amountMl <= 0) return;
    final entry = WaterEntry(
      id: _generateId('w'),
      amountMl: amountMl,
      timestamp: DateTime.now(),
      label: label,
    );
    _waterEntries.insert(0, entry);
    notifyListeners();
    await _storage.saveWaterEntries(_waterEntries);
  }

  Future<void> deleteWaterEntry(String id) async {
    _waterEntries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _storage.saveWaterEntries(_waterEntries);
  }

  Future<void> undoLastWaterEntry() async {
    final todayList = todayWaterEntries;
    if (todayList.isEmpty) return;
    await deleteWaterEntry(todayList.first.id);
  }

  // -------------------- MEDICATIONS --------------------

  List<ScheduledMedicationDose> dosesForDate(DateTime date) {
    final key = ArabicDateUtils.dateKey(date);
    final doses = <ScheduledMedicationDose>[];

    for (final med in _medications.where((m) => m.isActive)) {
      for (final slot in med.times) {
        MedicationLog? matchingLog;
        for (final log in _medicationLogs) {
          if (log.medicationId == med.id &&
              log.dateKey == key &&
              log.timeKey == slot.timeKey) {
            matchingLog = log;
            break;
          }
        }
        doses.add(
          ScheduledMedicationDose(
            medication: med,
            schedule: slot,
            isTaken: matchingLog != null,
            takenAt: matchingLog?.takenAt,
          ),
        );
      }
    }

    doses.sort((a, b) => a.schedule.totalMinutes.compareTo(b.schedule.totalMinutes));
    return doses;
  }

  List<ScheduledMedicationDose> get todayDoses => dosesForDate(DateTime.now());

  int get todayTakenDosesCount => todayDoses.where((d) => d.isTaken).length;

  int get todayTotalDosesCount => todayDoses.length;

  double get medicationAdherenceProgress {
    if (todayTotalDosesCount == 0) return 1.0;
    return (todayTakenDosesCount / todayTotalDosesCount).clamp(0.0, 1.0);
  }

  ScheduledMedicationDose? get nextPendingDose {
    final doses = todayDoses;
    if (doses.isEmpty) return null;
    final pending = doses.where((d) => !d.isTaken).toList();
    if (pending.isEmpty) return null;
    final nowMinutes = DateTime.now().hour * 60 + DateTime.now().minute;
    for (final dose in pending) {
      if (dose.schedule.totalMinutes >= nowMinutes - 60) {
        return dose;
      }
    }
    return pending.first;
  }

  List<DailyMetricPoint> last7DaysMedicationAdherence() {
    final today = ArabicDateUtils.startOfDay(DateTime.now());
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      final doses = dosesForDate(day);
      final pct = doses.isEmpty
          ? 0.0
          : (doses.where((d) => d.isTaken).length / doses.length) * 100.0;
      return DailyMetricPoint(
        date: day,
        label: ArabicDateUtils.formatShortWeekday(day),
        value: pct,
        isToday: index == 6,
      );
    });
  }

  Future<void> toggleDoseTaken(
    Medication medication,
    MedicationSchedule schedule, {
    DateTime? date,
  }) async {
    final targetDate = date ?? DateTime.now();
    final key = ArabicDateUtils.dateKey(targetDate);
    final existingIndex = _medicationLogs.indexWhere(
      (log) =>
          log.medicationId == medication.id &&
          log.dateKey == key &&
          log.timeKey == schedule.timeKey,
    );

    if (existingIndex >= 0) {
      _medicationLogs.removeAt(existingIndex);
    } else {
      _medicationLogs.add(
        MedicationLog(
          medicationId: medication.id,
          dateKey: key,
          timeKey: schedule.timeKey,
          takenAt: DateTime.now(),
        ),
      );
    }

    notifyListeners();
    await _storage.saveMedicationLogs(_medicationLogs);
  }

  Future<void> saveMedication(Medication medication) async {
    final index = _medications.indexWhere((m) => m.id == medication.id);
    final sortedTimes = [...medication.times]
      ..sort((a, b) => a.totalMinutes.compareTo(b.totalMinutes));
    final normalized = medication.copyWith(times: sortedTimes);

    if (index >= 0) {
      _medications[index] = normalized;
    } else {
      _medications.add(normalized);
    }

    _notifications.syncReminders(
      settings: _settings,
      medications: _medications,
    );
    notifyListeners();
    await _storage.saveMedications(_medications);
  }

  Future<void> toggleMedicationActive(String id) async {
    final index = _medications.indexWhere((m) => m.id == id);
    if (index < 0) return;
    _medications[index] =
        _medications[index].copyWith(isActive: !_medications[index].isActive);
    _notifications.syncReminders(
      settings: _settings,
      medications: _medications,
    );
    notifyListeners();
    await _storage.saveMedications(_medications);
  }

  Future<void> deleteMedication(String id) async {
    _medications.removeWhere((m) => m.id == id);
    _medicationLogs.removeWhere((l) => l.medicationId == id);
    _notifications.syncReminders(
      settings: _settings,
      medications: _medications,
    );
    notifyListeners();
    await _storage.saveMedications(_medications);
    await _storage.saveMedicationLogs(_medicationLogs);
  }

  // -------------------- SLEEP --------------------

  SleepEntry? get latestSleepEntry =>
      _sleepEntries.isEmpty ? null : _sleepEntries.first;

  double get sleepProgress {
    final latest = latestSleepEntry;
    if (latest == null || _settings.dailySleepGoalHours <= 0) return 0;
    return (latest.durationHours / _settings.dailySleepGoalHours)
        .clamp(0.0, 1.0);
  }

  double get averageWeeklySleepHours {
    final points = last7DaysSleep().where((p) => p.value > 0).toList();
    if (points.isEmpty) return 0;
    return points.fold(0.0, (sum, p) => sum + p.value) / points.length;
  }

  List<DailyMetricPoint> last7DaysSleep() {
    final today = ArabicDateUtils.startOfDay(DateTime.now());
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      SleepEntry? match;
      for (final entry in _sleepEntries) {
        if (ArabicDateUtils.isSameDay(entry.date, day)) {
          match = entry;
          break;
        }
      }
      return DailyMetricPoint(
        date: day,
        label: ArabicDateUtils.formatShortWeekday(day),
        value: match?.durationHours ?? 0.0,
        isToday: index == 6,
      );
    });
  }

  Future<void> saveSleepEntry(SleepEntry entry) async {
    _sleepEntries.removeWhere(
      (e) =>
          e.id == entry.id ||
          ArabicDateUtils.isSameDay(e.date, entry.date),
    );
    _sleepEntries.add(entry);
    _sortCollections();
    notifyListeners();
    await _storage.saveSleepEntries(_sleepEntries);
  }

  Future<void> deleteSleepEntry(String id) async {
    _sleepEntries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _storage.saveSleepEntries(_sleepEntries);
  }

  // -------------------- WELLNESS SCORE --------------------

  int get dailyWellnessScore {
    final hasMeds = todayTotalDosesCount > 0;
    if (hasMeds) {
      final score = (waterProgress * 35) +
          (medicationAdherenceProgress * 35) +
          (sleepProgress * 30);
      return score.round().clamp(0, 100);
    }
    final score = (waterProgress * 55) + (sleepProgress * 45);
    return score.round().clamp(0, 100);
  }

  String get wellnessStatusMessage {
    final score = dailyWellnessScore;
    if (score >= 85) return 'يوم ممتاز! استمر على هذا النشاط الرائع';
    if (score >= 60) return 'أداء جيد جداً، بقي القليل لإكمال هدفك';
    if (score >= 35) return 'بداية طيبة، لا تنسَ شرب الماء وأخذ دوائك';
    return 'لنبدأ اليوم بخطوات صحية بسيطة ومستمرة';
  }

  // -------------------- SETTINGS & DEMO DATA --------------------

  Future<void> updateSettings(UserSettings newSettings) async {
    _settings = newSettings;
    _notifications.syncReminders(
      settings: _settings,
      medications: _medications,
    );
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> seedSampleData({bool persist = true}) async {
    final now = DateTime.now();
    final today = ArabicDateUtils.startOfDay(now);

    _medications = [
      Medication(
        id: 'med_vit_d',
        name: 'فيتامين D3',
        dosage: '1000 وحدة دولية • كبسولة واحدة',
        category: MedicationCategory.vitamin,
        mealTiming: MedicationMealTiming.afterMeal,
        colorValue: MedicationCategory.vitamin.defaultColorValue,
        notes: 'يفضل بعد وجبة الغداء لامتصاص أفضل',
        times: const [MedicationSchedule(hour: 13, minute: 30)],
      ),
      Medication(
        id: 'med_omega',
        name: 'أوميغا 3',
        dosage: '1000 ملغ • حبة واحدة',
        category: MedicationCategory.capsule,
        mealTiming: MedicationMealTiming.withMeal,
        colorValue: MedicationCategory.capsule.defaultColorValue,
        notes: 'مع كوب ماء كبير',
        times: const [
          MedicationSchedule(hour: 8, minute: 30),
          MedicationSchedule(hour: 20, minute: 0),
        ],
      ),
      Medication(
        id: 'med_mag',
        name: 'مغنيسيوم بيسغليسينات',
        dosage: '300 ملغ • قرص واحد',
        category: MedicationCategory.pill,
        mealTiming: MedicationMealTiming.afterMeal,
        colorValue: MedicationCategory.pill.defaultColorValue,
        notes: 'يساعد على الاسترخاء وتحسين جودة النوم',
        times: const [MedicationSchedule(hour: 21, minute: 30)],
      ),
    ];

    _medicationLogs = [];
    // Mark morning Omega 3 taken today
    _medicationLogs.add(
      MedicationLog(
        medicationId: 'med_omega',
        dateKey: ArabicDateUtils.dateKey(today),
        timeKey: ArabicDateUtils.timeKey(8, 30),
        takenAt: DateTime(now.year, now.month, now.day, 8, 35),
      ),
    );
    // Previous 6 days adherence logs
    for (var d = 1; d <= 6; d++) {
      final day = today.subtract(Duration(days: d));
      final key = ArabicDateUtils.dateKey(day);
      _medicationLogs.add(
        MedicationLog(
          medicationId: 'med_vit_d',
          dateKey: key,
          timeKey: ArabicDateUtils.timeKey(13, 30),
          takenAt: DateTime(day.year, day.month, day.day, 13, 40),
        ),
      );
      _medicationLogs.add(
        MedicationLog(
          medicationId: 'med_omega',
          dateKey: key,
          timeKey: ArabicDateUtils.timeKey(8, 30),
          takenAt: DateTime(day.year, day.month, day.day, 8, 42),
        ),
      );
      if (d != 2 && d != 5) {
        _medicationLogs.add(
          MedicationLog(
            medicationId: 'med_omega',
            dateKey: key,
            timeKey: ArabicDateUtils.timeKey(20, 0),
            takenAt: DateTime(day.year, day.month, day.day, 20, 10),
          ),
        );
      }
      if (d != 4) {
        _medicationLogs.add(
          MedicationLog(
            medicationId: 'med_mag',
            dateKey: key,
            timeKey: ArabicDateUtils.timeKey(21, 30),
            takenAt: DateTime(day.year, day.month, day.day, 21, 35),
          ),
        );
      }
    }

    _waterEntries = [
      WaterEntry(
        id: 'w_today_1',
        amountMl: 250,
        timestamp: DateTime(now.year, now.month, now.day, 8, 10),
        label: 'كوب الصباح',
      ),
      WaterEntry(
        id: 'w_today_2',
        amountMl: 500,
        timestamp: DateTime(now.year, now.month, now.day, 10, 0),
        label: 'قارورة ماء',
      ),
      WaterEntry(
        id: 'w_today_3',
        amountMl: 250,
        timestamp: DateTime(now.year, now.month, now.day, 11, 20),
        label: 'كوب ماء',
      ),
    ];

    final pastWaterTotals = [2250, 2500, 1750, 2750, 2500, 2000];
    for (var i = 1; i <= 6; i++) {
      final day = today.subtract(Duration(days: i));
      _waterEntries.add(
        WaterEntry(
          id: 'w_past_$i',
          amountMl: pastWaterTotals[i - 1],
          timestamp: DateTime(day.year, day.month, day.day, 18, 0),
          label: 'مجموع اليوم',
        ),
      );
    }

    _sleepEntries = [
      SleepEntry(
        id: 's_today',
        date: today,
        bedTimeHour: 23,
        bedTimeMinute: 15,
        wakeTimeHour: 6,
        wakeTimeMinute: 45,
        quality: 4,
        notes: 'نوم هادئ ومريح بعد شرب شاي الأعشاب',
      ),
      SleepEntry(
        id: 's_1',
        date: today.subtract(const Duration(days: 1)),
        bedTimeHour: 23,
        bedTimeMinute: 45,
        wakeTimeHour: 7,
        wakeTimeMinute: 0,
        quality: 4,
      ),
      SleepEntry(
        id: 's_2',
        date: today.subtract(const Duration(days: 2)),
        bedTimeHour: 0,
        bedTimeMinute: 30,
        wakeTimeHour: 6,
        wakeTimeMinute: 30,
        quality: 2,
        notes: 'تأخرت في النوم بسبب استخدام الهاتف',
      ),
      SleepEntry(
        id: 's_3',
        date: today.subtract(const Duration(days: 3)),
        bedTimeHour: 22,
        bedTimeMinute: 45,
        wakeTimeHour: 6,
        wakeTimeMinute: 45,
        quality: 5,
      ),
      SleepEntry(
        id: 's_4',
        date: today.subtract(const Duration(days: 4)),
        bedTimeHour: 23,
        bedTimeMinute: 30,
        wakeTimeHour: 7,
        wakeTimeMinute: 15,
        quality: 4,
      ),
      SleepEntry(
        id: 's_5',
        date: today.subtract(const Duration(days: 5)),
        bedTimeHour: 0,
        bedTimeMinute: 0,
        wakeTimeHour: 6,
        wakeTimeMinute: 45,
        quality: 3,
      ),
      SleepEntry(
        id: 's_6',
        date: today.subtract(const Duration(days: 6)),
        bedTimeHour: 22,
        bedTimeMinute: 30,
        wakeTimeHour: 6,
        wakeTimeMinute: 30,
        quality: 5,
      ),
    ];

    _sortCollections();
    _notifications.syncReminders(
      settings: _settings,
      medications: _medications,
    );
    notifyListeners();

    if (persist) {
      await Future.wait([
        _storage.saveWaterEntries(_waterEntries),
        _storage.saveMedications(_medications),
        _storage.saveMedicationLogs(_medicationLogs),
        _storage.saveSleepEntries(_sleepEntries),
      ]);
    }
  }

  Future<void> clearAllData() async {
    _waterEntries = [];
    _medications = [];
    _medicationLogs = [];
    _sleepEntries = [];
    _notifications.syncReminders(
      settings: _settings,
      medications: _medications,
    );
    notifyListeners();
    await _storage.clearAll();
  }
}
