import 'package:material_ui/material_ui.dart';

import '../providers/health_controller.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_date_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import '../widgets/weekly_bar_chart.dart';
import '../widgets/wellness_ring.dart';

class WaterScreen extends StatelessWidget {
  final HealthController controller;

  const WaterScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = controller.todayWaterEntries;
    final goal = controller.settings.dailyWaterGoalMl;
    final remaining = controller.remainingWaterMl;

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
                      'تتبع شرب الماء',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      remaining == 0
                          ? 'أكملت هدفك اليومي من الماء! رائع 🎉'
                          : 'بقي لك $remaining مل للوصول إلى الهدف',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warmAmber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.warmAmber,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${controller.waterStreakDays} يوم',
                      style: const TextStyle(
                        color: AppColors.warmAmber,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SectionCard(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            child: Column(
              children: [
                WellnessRing(
                  progress: controller.waterProgress,
                  size: 186,
                  strokeWidth: 16,
                  gradientColors: const [
                    AppColors.waterBlue,
                    AppColors.waterLight,
                  ],
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.water_drop_rounded,
                        color: AppColors.waterBlue,
                        size: 28,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${controller.todayWaterMl}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.waterBlue,
                        ),
                      ),
                      Text(
                        'من $goal مل',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    _QuickWaterButton(
                      amountMl: 150,
                      label: 'فنجان',
                      icon: Icons.coffee_rounded,
                      onTap: () => _addWater(context, 150, 'فنجان ماء'),
                    ),
                    _QuickWaterButton(
                      amountMl: 250,
                      label: 'كوب',
                      icon: Icons.local_cafe_rounded,
                      onTap: () => _addWater(context, 250, 'كوب ماء'),
                    ),
                    _QuickWaterButton(
                      amountMl: 330,
                      label: 'قارورة ص',
                      icon: Icons.local_drink_rounded,
                      onTap: () => _addWater(context, 330, 'قارورة صغيرة'),
                    ),
                    _QuickWaterButton(
                      amountMl: 500,
                      label: 'قارورة ك',
                      icon: Icons.water_rounded,
                      onTap: () => _addWater(context, 500, 'قارورة كبيرة'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showCustomAmountDialog(context),
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: const Text('كمية مخصصة'),
                      ),
                    ),
                    if (entries.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: controller.undoLastWaterEntry,
                        icon: const Icon(Icons.undo_rounded),
                        label: const Text('تراجع'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'إحصائيات آخر 7 أيام',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'الهدف: ${(goal / 1000).toStringAsFixed(goal % 1000 == 0 ? 0 : 1)} ل',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.waterBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                WeeklyBarChart(
                  points: controller.last7DaysWater(),
                  goalValue: goal.toDouble(),
                  barColor: AppColors.waterLight,
                  todayBarColor: AppColors.waterBlue,
                  valueFormatter: (value) {
                    if (value >= 1000) {
                      return '${(value / 1000).toStringAsFixed(1)}ل';
                    }
                    return '${value.round()}';
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'سجل اليوم (${entries.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            const SectionCard(
              child: EmptyState(
                icon: Icons.water_drop_outlined,
                title: 'لم تسجل أي كوب ماء اليوم',
                subtitle: 'اضغط على أحد الأزرار أعلاه للبدء في تتبع ترطيب جسمك',
                accentColor: AppColors.waterBlue,
              ),
            )
          else
            SectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < entries.length; i++) ...[
                    ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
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
                      title: Text(
                        '${entries[i].amountMl} مل • ${entries[i].label}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        ArabicDateUtils.formatDateTime12h(entries[i].timestamp),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        tooltip: 'حذف',
                        onPressed: () =>
                            controller.deleteWaterEntry(entries[i].id),
                      ),
                    ),
                    if (i < entries.length - 1) const Divider(),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _addWater(BuildContext context, int amountMl, String label) {
    controller.addWater(amountMl, label: label);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة $amountMl مل ($label)'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showCustomAmountDialog(BuildContext context) async {
    final textController = TextEditingController(text: '200');
    final labelController = TextEditingController(text: 'شاي أعشاب / ماء');

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('إضافة كمية مخصصة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'الكمية بالمليلتر (مل)',
                  suffixText: 'مل',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: labelController,
                decoration: const InputDecoration(
                  labelText: 'الوصف (اختياري)',
                ),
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
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );

    if (result == true && context.mounted) {
      final parsed = int.tryParse(textController.text.trim()) ?? 0;
      if (parsed > 0 && parsed <= 3000) {
        _addWater(
          context,
          parsed,
          labelController.text.trim().isEmpty
              ? 'كمية مخصصة'
              : labelController.text.trim(),
        );
      }
    }
  }
}

class _QuickWaterButton extends StatelessWidget {
  final int amountMl;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickWaterButton({
    required this.amountMl,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: AppColors.waterBlue.withValues(alpha: isDark ? 0.16 : 0.09),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 76,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: AppColors.waterBlue, size: 22),
              const SizedBox(height: 6),
              Text(
                '+$amountMl',
                style: const TextStyle(
                  color: AppColors.waterBlue,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
