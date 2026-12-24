import 'package:material_ui/material_ui.dart';

import '../providers/health_controller.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_date_utils.dart';
import '../widgets/section_card.dart';
import '../widgets/weekly_bar_chart.dart';

class SettingsScreen extends StatelessWidget {
  final HealthController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final theme = Theme.of(context);
    final reminders = controller.scheduledReminders;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Text(
            'الإعدادات والتقارير',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'خصص أهدافك اليومية وتذكيراتك الصحية',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نسبة الالتزام بالأدوية (آخر 7 أيام)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                WeeklyBarChart(
                  points: controller.last7DaysMedicationAdherence(),
                  goalValue: 100,
                  barColor: AppColors.medEmerald.withValues(alpha: 0.7),
                  todayBarColor: AppColors.medEmerald,
                  valueFormatter: (value) => '${value.round()}%',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: const Text(
                    'الاسم الشخصي',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(settings.userName),
                  trailing: const Icon(Icons.edit_outlined, size: 20),
                  onTap: () => _editName(context),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.water_drop_outlined,
                    color: AppColors.waterBlue,
                  ),
                  title: const Text(
                    'هدف الماء اليومي',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${settings.dailyWaterGoalMl} مل يومياً'),
                  trailing: const Icon(Icons.tune_rounded, size: 20),
                  onTap: () => _editWaterGoal(context),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.local_cafe_outlined,
                    color: AppColors.waterBlue,
                  ),
                  title: const Text(
                    'حجم الكوب الافتراضي',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${settings.defaultCupSizeMl} مل'),
                  trailing: const Icon(Icons.tune_rounded, size: 20),
                  onTap: () => _editCupSize(context),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.bedtime_outlined,
                    color: AppColors.sleepIndigo,
                  ),
                  title: const Text(
                    'هدف ساعات النوم',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${settings.dailySleepGoalHours.toStringAsFixed(settings.dailySleepGoalHours % 1 == 0 ? 0 : 1)} ساعات يومياً',
                  ),
                  trailing: const Icon(Icons.tune_rounded, size: 20),
                  onTap: () => _editSleepGoal(context),
                ),
                const Divider(),
                SwitchListTile(
                  secondary: Icon(
                    settings.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                  ),
                  title: const Text(
                    'الوضع الليلي',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  value: settings.isDarkMode,
                  onChanged: (value) {
                    controller.updateSettings(
                      settings.copyWith(isDarkMode: value),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'التذكيرات المجدولة (${reminders.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.waterBlue,
                  ),
                  title: const Text(
                    'تذكير شرب الماء',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'كل ${ArabicDateUtils.formatDurationMinutes(settings.waterReminderIntervalMinutes)}',
                  ),
                  value: settings.waterReminderEnabled,
                  onChanged: (value) {
                    controller.updateSettings(
                      settings.copyWith(waterReminderEnabled: value),
                    );
                  },
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.nightlight_outlined,
                    color: AppColors.sleepIndigo,
                  ),
                  title: const Text(
                    'تذكير وقت النوم',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    ArabicDateUtils.formatTime12h(
                      settings.bedtimeReminderHour,
                      settings.bedtimeReminderMinute,
                    ),
                  ),
                  value: settings.bedtimeReminderEnabled,
                  onChanged: (value) {
                    controller.updateSettings(
                      settings.copyWith(bedtimeReminderEnabled: value),
                    );
                  },
                ),
                if (settings.bedtimeReminderEnabled) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.schedule_rounded),
                    title: const Text('تغيير وقت تذكير النوم'),
                    trailing: Text(
                      ArabicDateUtils.formatTime12h(
                        settings.bedtimeReminderHour,
                        settings.bedtimeReminderMinute,
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.sleepIndigo,
                      ),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: settings.bedtimeReminderHour,
                          minute: settings.bedtimeReminderMinute,
                        ),
                      );
                      if (picked != null) {
                        await controller.updateSettings(
                          settings.copyWith(
                            bedtimeReminderHour: picked.hour,
                            bedtimeReminderMinute: picked.minute,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.auto_fix_high_rounded,
                    color: AppColors.primaryTeal,
                  ),
                  title: const Text(
                    'تحميل بيانات تجريبية',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('لرؤية الإحصائيات والرسوم البيانية فوراً'),
                  onTap: () async {
                    await controller.seedSampleData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تحميل البيانات التجريبية بنجاح'),
                        ),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.delete_sweep_outlined,
                    color: AppColors.softRose,
                  ),
                  title: const Text(
                    'مسح جميع البيانات',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.softRose,
                    ),
                  ),
                  subtitle: const Text('حذف سجل الماء والأدوية والنوم والبدء من جديد'),
                  onTap: () => _confirmClear(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'صحتي • تطبيق Flutter يومي للصحة الشخصية\nالإصدار 1.0.0',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context) async {
    final textController =
        TextEditingController(text: controller.settings.userName);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تغيير الاسم'),
          content: TextField(
            controller: textController,
            decoration: const InputDecoration(labelText: 'الاسم'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    );
    if (saved == true && textController.text.trim().isNotEmpty) {
      await controller.updateSettings(
        controller.settings.copyWith(userName: textController.text.trim()),
      );
    }
  }

  Future<void> _editWaterGoal(BuildContext context) async {
    var value = controller.settings.dailyWaterGoalMl.toDouble();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('هدف الماء اليومي'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${value.round()} مل',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.waterBlue,
                    ),
                  ),
                  Slider(
                    value: value.clamp(1000, 5000),
                    min: 1000,
                    max: 5000,
                    divisions: 16,
                    label: '${value.round()} مل',
                    onChanged: (v) => setState(() => value = v),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
    if (saved == true) {
      await controller.updateSettings(
        controller.settings.copyWith(dailyWaterGoalMl: value.round()),
      );
    }
  }

  Future<void> _editCupSize(BuildContext context) async {
    const sizes = [150, 200, 250, 330, 500];
    final selected = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('اختر حجم الكوب الافتراضي'),
          children: sizes.map((size) {
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, size),
              child: Text(
                '$size مل',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: size == controller.settings.defaultCupSizeMl
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: size == controller.settings.defaultCupSizeMl
                      ? AppColors.waterBlue
                      : null,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
    if (selected != null) {
      await controller.updateSettings(
        controller.settings.copyWith(defaultCupSizeMl: selected),
      );
    }
  }

  Future<void> _editSleepGoal(BuildContext context) async {
    var value = controller.settings.dailySleepGoalHours;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('هدف ساعات النوم'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)} ساعات',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.sleepIndigo,
                    ),
                  ),
                  Slider(
                    value: value.clamp(5, 11),
                    min: 5,
                    max: 11,
                    divisions: 12,
                    label: '${value.toStringAsFixed(1)} س',
                    onChanged: (v) => setState(() => value = v),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
    if (saved == true) {
      await controller.updateSettings(
        controller.settings.copyWith(dailySleepGoalHours: value),
      );
    }
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('مسح جميع البيانات'),
          content: const Text(
            'هل أنت متأكد من حذف جميع سجلات الماء والأدوية والنوم؟ لا يمكن التراجع عن هذه العملية.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.softRose,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('مسح الكل'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await controller.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم مسح جميع البيانات')),
        );
      }
    }
  }
}
