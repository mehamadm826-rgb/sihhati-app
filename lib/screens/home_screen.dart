import 'package:material_ui/material_ui.dart';

import '../providers/health_controller.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_date_utils.dart';
import '../widgets/section_card.dart';
import '../widgets/wellness_ring.dart';

class HomeScreen extends StatelessWidget {
  final HealthController controller;
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final nextDose = controller.nextPendingDose;
    final latestSleep = controller.latestSleepEntry;
    final tip = controller.currentTip;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${ArabicDateUtils.greetingForHour(now.hour)}، ${controller.settings.userName}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ArabicDateUtils.formatFullDate(now),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () {
                  controller.updateSettings(
                    controller.settings.copyWith(isDarkMode: !isDark),
                  );
                },
                tooltip: isDark ? 'الوضع النهاري' : 'الوضع الليلي',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: isDark
                    ? const [Color(0xFF0F766E), Color(0xFF1E3A8A)]
                    : const [Color(0xFF0D9488), Color(0xFF0284C7)],
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'مؤشر صحتك اليومي',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            controller.wellnessStatusMessage,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'سلسلة الترطيب: ${controller.waterStreakDays} يوم',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    WellnessRing(
                      progress: controller.dailyWellnessScore / 100.0,
                      size: 112,
                      strokeWidth: 11,
                      trackColor: Colors.white.withValues(alpha: 0.22),
                      gradientColors: const [
                        Color(0xFFFFFFFF),
                        Color(0xFF99F6E4),
                      ],
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${controller.dailyWellnessScore}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'مكتمل',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _HeroMetricPill(
                      icon: Icons.water_drop_rounded,
                      label: 'الماء',
                      value: '${(controller.waterProgress * 100).round()}%',
                    ),
                    const SizedBox(width: 8),
                    _HeroMetricPill(
                      icon: Icons.medication_rounded,
                      label: 'الأدوية',
                      value:
                          '${controller.todayTakenDosesCount}/${controller.todayTotalDosesCount}',
                    ),
                    const SizedBox(width: 8),
                    _HeroMetricPill(
                      icon: Icons.bedtime_rounded,
                      label: 'النوم',
                      value: latestSleep?.formattedDuration ?? '—',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SectionCard(
                  onTap: () => onNavigateTab(1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.waterBlue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.water_drop_rounded,
                              color: AppColors.waterBlue,
                              size: 20,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${(controller.waterProgress * 100).round()}%',
                            style: const TextStyle(
                              color: AppColors.waterBlue,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${controller.todayWaterMl} مل',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'الهدف ${controller.settings.dailyWaterGoalMl} مل',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: controller.waterProgress,
                          minHeight: 7,
                          color: AppColors.waterBlue,
                          backgroundColor:
                              AppColors.waterBlue.withValues(alpha: 0.14),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            final size = controller.settings.defaultCupSizeMl;
                            controller.addWater(size, label: 'كوب ماء');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('تمت إضافة $size مل ماء بنجاح'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                AppColors.waterBlue.withValues(alpha: 0.12),
                            foregroundColor: AppColors.waterBlue,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(
                            '+${controller.settings.defaultCupSizeMl} مل',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SectionCard(
                  onTap: () => onNavigateTab(3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.sleepIndigo.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.bedtime_rounded,
                              color: AppColors.sleepIndigo,
                              size: 20,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            latestSleep?.qualityLabel ?? '—',
                            style: const TextStyle(
                              color: AppColors.sleepIndigo,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        latestSleep?.formattedDuration ?? 'لم يُسجّل',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'الهدف ${controller.settings.dailySleepGoalHours.toStringAsFixed(controller.settings.dailySleepGoalHours % 1 == 0 ? 0 : 1)} ساعات',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: controller.sleepProgress,
                          minHeight: 7,
                          color: AppColors.sleepIndigo,
                          backgroundColor:
                              AppColors.sleepIndigo.withValues(alpha: 0.14),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: () => onNavigateTab(3),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                AppColors.sleepIndigo.withValues(alpha: 0.12),
                            foregroundColor: AppColors.sleepIndigo,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          icon: const Icon(Icons.nightlight_round, size: 18),
                          label: const Text(
                            'سجل النوم',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'الجرعة القادمة',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(2),
                child: const Text('كل الأدوية'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (nextDose != null)
            SectionCard(
              onTap: () => onNavigateTab(2),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: nextDose.medication.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      nextDose.medication.category.icon,
                      color: nextDose.medication.color,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nextDose.medication.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${nextDose.schedule.formattedArabic} • ${nextDose.medication.mealTiming.label}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () {
                      controller.toggleDoseTaken(
                        nextDose.medication,
                        nextDose.schedule,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'تم تسجيل تناول ${nextDose.medication.name}',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    child: const Text('تم'),
                  ),
                ],
              ),
            )
          else
            SectionCard(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.medEmerald.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.medEmerald,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.todayTotalDosesCount == 0
                              ? 'لا توجد أدوية مجدولة اليوم'
                              : 'أحسنت! أخذت جميع جرعات اليوم',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          controller.todayTotalDosesCount == 0
                              ? 'يمكنك إضافة أدويتك من قسم الأدوية'
                              : 'التزامك بالموعد يحافظ على صحتك',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          SectionCard(
            color: AppColors.warmAmber.withValues(alpha: isDark ? 0.14 : 0.08),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_rounded,
                      color: AppColors.warmAmber,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'نصيحة اليوم • ${tip.category}',
                      style: const TextStyle(
                        color: AppColors.warmAmber,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: controller.nextTip,
                      icon: const Icon(Icons.refresh_rounded, size: 19),
                      tooltip: 'نصيحة أخرى',
                      color: AppColors.warmAmber,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tip.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tip.body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetricPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HeroMetricPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
