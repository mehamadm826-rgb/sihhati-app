import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../providers/health_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';

class MedicationsScreen extends StatefulWidget {
  final HealthController controller;

  const MedicationsScreen({super.key, required this.controller});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  int _selectedView = 0; // 0 = today's schedule, 1 = all medications

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final todayDoses = controller.todayDoses;
    final takenCount = controller.todayTakenDosesCount;
    final totalCount = controller.todayTotalDosesCount;

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openMedicationSheet(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('إضافة دواء'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
          children: [
            Text(
              'إدارة الأدوية',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              totalCount == 0
                  ? 'أضف أدويتك لتتبع مواعيدها بسهولة'
                  : 'أخذت $takenCount من أصل $totalCount جرعات اليوم',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'نسبة الالتزام اليوم',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${(controller.medicationAdherenceProgress * 100).round()}%',
                        style: const TextStyle(
                          color: AppColors.medEmerald,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: controller.medicationAdherenceProgress,
                      minHeight: 9,
                      color: AppColors.medEmerald,
                      backgroundColor:
                          AppColors.medEmerald.withValues(alpha: 0.14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  label: Text('جدول اليوم'),
                  icon: Icon(Icons.checklist_rounded),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('قائمة أدويتي'),
                  icon: Icon(Icons.medication_rounded),
                ),
              ],
              selected: {_selectedView},
              onSelectionChanged: (selection) {
                setState(() => _selectedView = selection.first);
              },
            ),
            const SizedBox(height: 16),
            if (_selectedView == 0)
              _buildTodaySchedule(context, todayDoses)
            else
              _buildAllMedications(context, controller.medications),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaySchedule(
    BuildContext context,
    List<ScheduledMedicationDose> doses,
  ) {
    final theme = Theme.of(context);
    if (doses.isEmpty) {
      return SectionCard(
        child: EmptyState(
          icon: Icons.medication_outlined,
          title: 'لا توجد جرعات مجدولة اليوم',
          subtitle: 'أضف أول دواء لك وسنرتب لك جدولك اليومي تلقائياً',
          accentColor: AppColors.primaryTeal,
          action: FilledButton.icon(
            onPressed: () => _openMedicationSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة دواء الآن'),
          ),
        ),
      );
    }

    return Column(
      children: doses.map((dose) {
        final med = dose.medication;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SectionCard(
            onTap: () =>
                widget.controller.toggleDoseTaken(med, dose.schedule),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (dose.isTaken ? AppColors.medEmerald : med.color)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    dose.isTaken
                        ? Icons.check_rounded
                        : med.category.icon,
                    color: dose.isTaken ? AppColors.medEmerald : med.color,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          decoration:
                              dose.isTaken ? TextDecoration.lineThrough : null,
                          color: dose.isTaken
                              ? theme.colorScheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${med.dosage} • ${med.mealTiming.label}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: med.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            dose.schedule.formattedArabic,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: med.color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Checkbox(
                  value: dose.isTaken,
                  activeColor: AppColors.medEmerald,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  onChanged: (_) =>
                      widget.controller.toggleDoseTaken(med, dose.schedule),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAllMedications(
    BuildContext context,
    List<Medication> medications,
  ) {
    final theme = Theme.of(context);
    if (medications.isEmpty) {
      return const SectionCard(
        child: EmptyState(
          icon: Icons.vaccines_outlined,
          title: 'قائمة الأدوية فارغة',
          subtitle: 'يمكنك حفظ جميع أدويتك وفيتاميناتك في مكان واحد آمن',
          accentColor: AppColors.primaryTeal,
        ),
      );
    }

    return Column(
      children: medications.map((med) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SectionCard(
            onTap: () => _openMedicationSheet(context, existing: med),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: med.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        med.category.icon,
                        color: med.color,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            med.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${med.dosage} • ${med.category.label}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: med.isActive,
                      onChanged: (_) =>
                          widget.controller.toggleMedicationActive(med.id),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: med.times.map((slot) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: med.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        slot.formattedArabic,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: med.color,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (med.notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    med.notes,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          _openMedicationSheet(context, existing: med),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('تعديل'),
                    ),
                    TextButton.icon(
                      onPressed: () => _confirmDelete(context, med),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.softRose,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 17),
                      label: const Text('حذف'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Medication med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف الدواء'),
          content: Text('هل تريد حذف "${med.name}" من قائمتك؟'),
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
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await widget.controller.deleteMedication(med.id);
    }
  }

  Future<void> _openMedicationSheet(
    BuildContext context, {
    Medication? existing,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return _MedicationEditorSheet(
          existing: existing,
          onSave: (medication) async {
            await widget.controller.saveMedication(medication);
          },
        );
      },
    );
  }
}

class _MedicationEditorSheet extends StatefulWidget {
  final Medication? existing;
  final Future<void> Function(Medication medication) onSave;

  const _MedicationEditorSheet({
    this.existing,
    required this.onSave,
  });

  @override
  State<_MedicationEditorSheet> createState() => _MedicationEditorSheetState();
}

class _MedicationEditorSheetState extends State<_MedicationEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _notesController;
  late MedicationCategory _category;
  late MedicationMealTiming _mealTiming;
  late List<MedicationSchedule> _times;
  String? _error;

  @override
  void initState() {
    super.initState();
    final med = widget.existing;
    _nameController = TextEditingController(text: med?.name ?? '');
    _dosageController = TextEditingController(text: med?.dosage ?? '');
    _notesController = TextEditingController(text: med?.notes ?? '');
    _category = med?.category ?? MedicationCategory.pill;
    _mealTiming = med?.mealTiming ?? MedicationMealTiming.afterMeal;
    _times = med != null && med.times.isNotEmpty
        ? [...med.times]
        : [const MedicationSchedule(hour: 9, minute: 0)];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addTimeSlot() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 20, minute: 0),
    );
    if (picked == null) return;
    final slot = MedicationSchedule(hour: picked.hour, minute: picked.minute);
    if (!_times.contains(slot)) {
      setState(() => _times.add(slot));
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final dosage = _dosageController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'يرجى إدخال اسم الدواء');
      return;
    }
    if (_times.isEmpty) {
      setState(() => _error = 'يرجى إضافة موعد واحد على الأقل');
      return;
    }

    final medication = Medication(
      id: widget.existing?.id ?? 'med_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      dosage: dosage.isEmpty ? 'جرعة واحدة' : dosage,
      category: _category,
      mealTiming: _mealTiming,
      times: _times,
      colorValue: _category.defaultColorValue,
      notes: _notesController.text.trim(),
      isActive: widget.existing?.isActive ?? true,
    );

    await widget.onSave(medication);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);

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
              widget.existing == null ? 'إضافة دواء جديد' : 'تعديل الدواء',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الدواء',
                hintText: 'مثال: باراسيتامول أو فيتامين C',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'الجرعة',
                hintText: 'مثال: 500 ملغ • حبة واحدة',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'نوع الدواء',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MedicationCategory.values.map((cat) {
                final selected = _category == cat;
                return ChoiceChip(
                  selected: selected,
                  label: Text(cat.label),
                  avatar: Icon(
                    cat.icon,
                    size: 16,
                    color: selected ? Colors.white : Color(cat.defaultColorValue),
                  ),
                  selectedColor: Color(cat.defaultColorValue),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : null,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'الوقت بالنسبة للأكل',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MedicationMealTiming.values.map((timing) {
                return ChoiceChip(
                  selected: _mealTiming == timing,
                  label: Text(timing.label),
                  onSelected: (_) => setState(() => _mealTiming = timing),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'مواعيد التناول',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _addTimeSlot,
                  icon: const Icon(Icons.add_alarm_rounded, size: 18),
                  label: const Text('إضافة وقت'),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _times.map((slot) {
                return InputChip(
                  label: Text(slot.formattedArabic),
                  onDeleted: _times.length > 1
                      ? () => setState(() => _times.remove(slot))
                      : null,
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'ملاحظات إضافية (اختياري)',
                hintText: 'مثال: مع كوب ماء كبير',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.softRose,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: Text(widget.existing == null ? 'حفظ الدواء' : 'تحديث'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
