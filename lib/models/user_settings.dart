class UserSettings {
  final String userName;
  final int dailyWaterGoalMl;
  final int defaultCupSizeMl;
  final double dailySleepGoalHours;
  final bool waterReminderEnabled;
  final int waterReminderIntervalMinutes;
  final bool bedtimeReminderEnabled;
  final int bedtimeReminderHour;
  final int bedtimeReminderMinute;
  final bool isDarkMode;

  const UserSettings({
    this.userName = 'صديق صحتي',
    this.dailyWaterGoalMl = 2500,
    this.defaultCupSizeMl = 250,
    this.dailySleepGoalHours = 8.0,
    this.waterReminderEnabled = true,
    this.waterReminderIntervalMinutes = 120,
    this.bedtimeReminderEnabled = true,
    this.bedtimeReminderHour = 22,
    this.bedtimeReminderMinute = 30,
    this.isDarkMode = false,
  });

  UserSettings copyWith({
    String? userName,
    int? dailyWaterGoalMl,
    int? defaultCupSizeMl,
    double? dailySleepGoalHours,
    bool? waterReminderEnabled,
    int? waterReminderIntervalMinutes,
    bool? bedtimeReminderEnabled,
    int? bedtimeReminderHour,
    int? bedtimeReminderMinute,
    bool? isDarkMode,
  }) {
    return UserSettings(
      userName: userName ?? this.userName,
      dailyWaterGoalMl: dailyWaterGoalMl ?? this.dailyWaterGoalMl,
      defaultCupSizeMl: defaultCupSizeMl ?? this.defaultCupSizeMl,
      dailySleepGoalHours: dailySleepGoalHours ?? this.dailySleepGoalHours,
      waterReminderEnabled: waterReminderEnabled ?? this.waterReminderEnabled,
      waterReminderIntervalMinutes:
          waterReminderIntervalMinutes ?? this.waterReminderIntervalMinutes,
      bedtimeReminderEnabled:
          bedtimeReminderEnabled ?? this.bedtimeReminderEnabled,
      bedtimeReminderHour: bedtimeReminderHour ?? this.bedtimeReminderHour,
      bedtimeReminderMinute:
          bedtimeReminderMinute ?? this.bedtimeReminderMinute,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'dailyWaterGoalMl': dailyWaterGoalMl,
      'defaultCupSizeMl': defaultCupSizeMl,
      'dailySleepGoalHours': dailySleepGoalHours,
      'waterReminderEnabled': waterReminderEnabled,
      'waterReminderIntervalMinutes': waterReminderIntervalMinutes,
      'bedtimeReminderEnabled': bedtimeReminderEnabled,
      'bedtimeReminderHour': bedtimeReminderHour,
      'bedtimeReminderMinute': bedtimeReminderMinute,
      'isDarkMode': isDarkMode,
    };
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      userName: json['userName'] as String? ?? 'صديق صحتي',
      dailyWaterGoalMl: (json['dailyWaterGoalMl'] as num?)?.toInt() ?? 2500,
      defaultCupSizeMl: (json['defaultCupSizeMl'] as num?)?.toInt() ?? 250,
      dailySleepGoalHours:
          (json['dailySleepGoalHours'] as num?)?.toDouble() ?? 8.0,
      waterReminderEnabled: json['waterReminderEnabled'] as bool? ?? true,
      waterReminderIntervalMinutes:
          (json['waterReminderIntervalMinutes'] as num?)?.toInt() ?? 120,
      bedtimeReminderEnabled: json['bedtimeReminderEnabled'] as bool? ?? true,
      bedtimeReminderHour: (json['bedtimeReminderHour'] as num?)?.toInt() ?? 22,
      bedtimeReminderMinute:
          (json['bedtimeReminderMinute'] as num?)?.toInt() ?? 30,
      isDarkMode: json['isDarkMode'] as bool? ?? false,
    );
  }
}
