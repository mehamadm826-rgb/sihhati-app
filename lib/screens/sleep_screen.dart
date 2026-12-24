import 'package:material_ui/material_ui.dart';

import '../models/sleep_entry.dart';
import '../providers/health_controller.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_date_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import '../widgets/weekly_bar_chart.dart';

class SleepScreen extends StatefulWidget {
  final HealthController controller;

  const SleepScreen({super.key, required this.controller});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  TimeOfDay _targetWakeTime = const TimeOfDay(hour: 6, minute: 30);

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final latest = controller.latestSleepEntry;
    final sleepGoal = controller.settings.dailySleepGoalHours;
    final cycleOptions = SleepEntry.recommendedBedtimes(
      wakeHour: _targetWakeTime.hour,
      wakeMinute: _targetWakeTime.minute,
    );

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.sleepIndigo,
          foregroundColor: Colors.white,
          onPressed: () => _openSleepEditor(context),
          icon: const Icon(Icons.nightlight_round),
          label: const Text('تسجيل النوم'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
          children: [
            Text(
              'تتبع النوم والراحة',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'متوسط نومك الأسبوعي: ${controller.averageWeeklySleepHours.toStringAsFixed(1)} ساعة',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            if (latest != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF4338CA), Color(0xFF6366F1)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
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
                          child: Text(
                            'آخر ليلة • ${ArabicDateUtils.formatDayMonth(latest.date)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFDE68A),
                                size: 15,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${latest.quality}/5 • ${latest.qualityLabel}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      latest.formattedDuration,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'من ${latest.formattedBedTime} إلى ${latest.formattedWakeTime}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: controller.sleepProgress,
                        minHeight: 8,
                        color: const Color(0xFFC7D2FE),
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'الهدف اليومي: ${sleepGoal.toStringAsFixed(sleepGoal % 1 == 0 ? 0 : 1)} ساعات',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              SectionCard(
                child: EmptyState(
                  icon: Icons.bedtime_outlined,
                  title: 'لم تسجل نومك بعد',
                  subtitle: 'سجّل ساعات نومك لتحصل على إحصائيات واضحة لنشاطك',
                  accentColor: AppColors.sleepIndigo,
                  action: FilledButton(
                    onPressed: () => _openSleepEditor(context),
                    child: const Text('تسجيل أول ليلة'),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.sleepIndigo,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'حاسبة دورات النوم (90 دقيقة)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _targetWakeTime,
                          );
                          if (picked != null) {
                            setState(() => _targetWakeTime = picked);
                          }
                        },
                        icon: const Icon(Icons.alarm_rounded, size: 17),
                        label: Text(
                          ArabicDateUtils.formatTime12h(
                            _targetWakeTime.hour,
                            _targetWakeTime.minute,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'إذا كنت تريد الاستيقاظ في هذا الوقت، إليك أفضل أوقات النوم المقترحة:',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: cycleOptions.map((option) {
                      final isOptimal = option.cycles == 5;
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isOptimal
                                ? AppColors.sleepIndigo.withValues(alpha: 0.14)
                                : theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isOptimal
                                  ? AppColors.sleepIndigo
                                  : Colors.transparent,
                              width: 1.4,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                option.formattedTime,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13.5,
                                  color: isOptimal
                                      ? AppColors.sleepIndigo
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${option.cycles} دورات',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                option.durationLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 10.5,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ساعات النوم آخر 7 أيام',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  WeeklyBarChart(
                    points: controller.last7DaysSleep(),
                    goalValue: sleepGoal,
                    barColor: AppColors.sleepLight,
                    todayBarColor: AppColors.sleepIndigo,
                    valueFormatter: (value) => value.toStringAsFixed(1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'السجل الأخير',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (controller.sleepEntries.isNotEmpty)
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < controller.sleepEntries.length; i++) ...[
                      Builder(
                        builder: (context) {
                          final entry = controller.sleepEntries[i];
                          return ListTile(
                            leading: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.sleepIndigo
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.bedtime_rounded,
                                color: AppColors.sleepIndigo,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              '${entry.formattedDuration} • ${entry.qualityLabel}',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            subtitle: Text(
                              '${ArabicDateUtils.formatDayMonth(entry.date)} (${entry.formattedBedTime} - ${entry.formattedWakeTime})',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              tooltip: 'حذف',
                              onPressed: () =>
                                  controller.deleteSleepEntry(entry.id),
                            ),
                          );
                        },
                      ),
                      if (i < controller.sleepEntries.length - 1)
                        const Divider(),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSleepEditor(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return _SleepEditorSheet(
          onSave: (entry) => widget.controller.saveSleepEntry(entry),
        );
      },
    );
  }
}

class _SleepEditorSheet extends StatefulWidget {
  final Future<void> Function(SleepEntry entry) onSave;

  const _SleepEditorSheet({required this.onSave});

  @override
  State<_SleepEditorSheet> createState() => _SleepEditorSheetState();
}

class _SleepEditorSheetState extends State<_SleepEditorSheet> {
  TimeOfDay _bedTime = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _wakeTime = const TimeOfDay(hour: 6, minute: 30);
  int _quality = 4;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  SleepEntry get _previewEntry => SleepEntry(
        id: 'sleep_${DateTime.now().microsecondsSinceEpoch}',
        date: ArabicDateUtils.startOfDay(DateTime.now()),
        bedTimeHour: _bedTime.hour,
        bedTimeMinute: _bedTime.minute,
        wakeTimeHour: _wakeTime.hour,
        wakeTimeMinute: _wakeTime.minute,
        quality: _quality,
        notes: _notesController.text.trim(),
      );

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);
    final preview = _previewEntry;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'تسجيل ليلة نوم',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.sleepIndigo.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'المدة المحسوبة تلقائياً',
                    style: TextStyle(
                      color: AppColors.sleepIndigo,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preview.formattedDuration,
                    style: const TextStyle(
                      color: AppColors.sleepIndigo,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _bedTime,
                      );
                      if (picked != null) setState(() => _bedTime = picked);
                    },
                    icon: const Icon(Icons.bed_rounded),
                    label: Text(
                      'النوم\n${ArabicDateUtils.formatTime12h(_bedTime.hour, _bedTime.minute)}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _wakeTime,
                      );
                      if (picked != null) setState(() => _wakeTime = picked);
                    },
                    icon: const Icon(Icons.wb_sunny_rounded),
                    label: Text(
                      'الاستيقاظ\n${ArabicDateUtils.formatTime12h(_wakeTime.hour, _wakeTime.minute)}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'جودة النوم: ${preview.qualityLabel} ($_quality/5)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (index) {
                final rating = index + 1;
                final selected = rating == _quality;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ChoiceChip(
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.sleepIndigo,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : null,
                        fontWeight: FontWeight.w800,
                      ),
                      label: Center(child: Text('$rating')),
                      onSelected: (_) => setState(() => _quality = rating),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                hintText: 'مثال: شربت قهوة مساءً أو نمت بهدوء',
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.sleepIndigo,
                ),
                onPressed: () async {
                  await widget.onSave(_previewEntry);
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('حفظ سجل النوم'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
