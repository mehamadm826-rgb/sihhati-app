import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/medication.dart';
import '../models/sleep_entry.dart';
import '../models/user_settings.dart';
import '../models/water_entry.dart';

class StorageService {
  static const String _settingsKey = 'sihhati_settings_v1';
  static const String _waterKey = 'sihhati_water_v1';
  static const String _medicationsKey = 'sihhati_medications_v1';
  static const String _medicationLogsKey = 'sihhati_med_logs_v1';
  static const String _sleepKey = 'sihhati_sleep_v1';
  static const String _initializedKey = 'sihhati_initialized_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<bool> isInitialized() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_initializedKey) ?? false;
  }

  Future<void> markInitialized() async {
    final prefs = await _getPrefs();
    await prefs.setBool(_initializedKey, true);
  }

  Future<UserSettings> loadSettings() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const UserSettings();
    try {
      return UserSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const UserSettings();
    }
  }

  Future<void> saveSettings(UserSettings settings) async {
    final prefs = await _getPrefs();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<List<WaterEntry>> loadWaterEntries() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_waterKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => WaterEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveWaterEntries(List<WaterEntry> entries) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _waterKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<Medication>> loadMedications() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_medicationsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => Medication.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMedications(List<Medication> medications) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _medicationsKey,
      jsonEncode(medications.map((m) => m.toJson()).toList()),
    );
  }

  Future<List<MedicationLog>> loadMedicationLogs() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_medicationLogsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => MedicationLog.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMedicationLogs(List<MedicationLog> logs) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _medicationLogsKey,
      jsonEncode(logs.map((l) => l.toJson()).toList()),
    );
  }

  Future<List<SleepEntry>> loadSleepEntries() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_sleepKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => SleepEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSleepEntries(List<SleepEntry> entries) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _sleepKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clearAll() async {
    final prefs = await _getPrefs();
    await prefs.remove(_waterKey);
    await prefs.remove(_medicationsKey);
    await prefs.remove(_medicationLogsKey);
    await prefs.remove(_sleepKey);
  }
}
