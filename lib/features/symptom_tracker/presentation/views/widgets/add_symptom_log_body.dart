import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/view_models/symptom_tracker_view_model.dart';

class AddSymptomLogBody extends StatefulWidget {
  final SymptomLogModel? existingLog;
  final DateTime? initialDate;

  const AddSymptomLogBody({
    super.key,
    this.existingLog,
    this.initialDate,
  });

  @override
  State<AddSymptomLogBody> createState() => _AddSymptomLogBodyState();
}

class _AddSymptomLogBodyState extends State<AddSymptomLogBody> {
  late int _severity;
  late Set<SymptomType> _selectedSymptoms;
  late List<String> _customSymptoms;
  late Set<SymptomTrigger> _selectedTriggers;
  late MedicationAdherence _adherence;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late TextEditingController _notesController;
  final TextEditingController _customSymptomController =
      TextEditingController();

  bool get _isEditing => widget.existingLog != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingLog;
    if (existing != null) {
      _severity = existing.severity;
      _selectedSymptoms = existing.symptoms.toSet();
      _customSymptoms = List<String>.from(existing.customSymptoms);
      _selectedTriggers = existing.triggers.toSet();
      _adherence = existing.medicationAdherence;
      _selectedDate = existing.normalizedDate;
      _selectedTime = existing.timeOfDay;
      _notesController = TextEditingController(text: existing.notes ?? '');
    } else {
      final now = DateTime.now();
      _severity = 2;
      _selectedSymptoms = {};
      _customSymptoms = [];
      _selectedTriggers = {};
      _adherence = MedicationAdherence.yes;
      _selectedDate = normalizeSymptomDate(widget.initialDate ?? now);
      _selectedTime = TimeOfDay.fromDateTime(now);
      _notesController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _customSymptomController.dispose();
    super.dispose();
  }

  void _addCustomSymptom() {
    final text = _customSymptomController.text.trim();
    if (text.isEmpty) return;
    if (!_customSymptoms.contains(text)) {
      setState(() {
        _customSymptoms.add(text);
        _customSymptomController.clear();
      });
    } else {
      _customSymptomController.clear();
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _selectedDate = normalizeSymptomDate(picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _save() {
    final l10n = context.l10n;
    // Allow saving with zero symptoms ONLY if severity == 1 ("No Symptoms")
    if (_severity > 1 &&
        _selectedSymptoms.isEmpty &&
        _customSymptoms.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.selectAtLeastOneSymptomError),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.errorColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      return;
    }

    final combinedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final vm = SymptomTrackerViewModel.instance;
    if (_isEditing) {
      vm.updateLog(
        widget.existingLog!.copyWith(
          dateTime: combinedDateTime,
          severity: _severity,
          symptoms: _selectedSymptoms.toList(),
          customSymptoms: _customSymptoms,
          triggers: _selectedTriggers.toList(),
          medicationAdherence: _adherence,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        ),
      );
    } else {
      vm.addLog(
        dateTime: combinedDateTime,
        severity: _severity,
        symptoms: _selectedSymptoms.toList(),
        customSymptoms: _customSymptoms,
        triggers: _selectedTriggers.toList(),
        medicationAdherence: _adherence,
        notes: _notesController.text.trim(),
      );
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? l10n.symptomUpdatedSnack : l10n.symptomSavedSnack,
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final sevColor = SymptomSeverityStyle.color(_severity, context);
    final sevBg = SymptomSeverityStyle.bgColor(_severity, context);

    final primarySymptoms =
        SymptomType.values.where((s) => s.isPrimary).toList();
    final secondarySymptoms =
        SymptomType.values.where((s) => !s.isPrimary).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 650;
        final horizontalPad = isTablet ? 28.0 : 16.0;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                10,
                horizontalPad,
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Severity Section
                  Text(
                    l10n.howAreYouFeelingToday,
                    style: Styles.text16BlackW700(context),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: sevColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${l10n.severityLevelPrefix}: $_severity / 5',
                              style: Styles.text14BlackW700(context).copyWith(
                                color: sevColor,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: sevBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                SymptomSeverityStyle.label(_severity, l10n),
                                style: TextStyle(
                                  fontSize: getResponsiveFontSize(
                                    context,
                                    fontSize: 12,
                                  ),
                                  fontWeight: FontWeight.w700,
                                  color: sevColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: sevColor,
                            inactiveTrackColor: AppColors.border(context),
                            thumbColor: sevColor,
                            overlayColor: sevColor.withValues(alpha: 0.16),
                            trackHeight: 6,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 11,
                            ),
                          ),
                          child: Slider(
                            value: _severity.toDouble(),
                            min: 1,
                            max: 5,
                            divisions: 4,
                            onChanged: (v) =>
                                setState(() => _severity = v.round()),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(5, (i) {
                            final lvl = i + 1;
                            final selected = lvl == _severity;
                            return GestureDetector(
                              onTap: () => setState(() => _severity = lvl),
                              child: Container(
                                width: 32,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? sevColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$lvl',
                                  style: Styles.text12BlackW700(context)
                                      .copyWith(
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textSecondary(context),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // 2. Common Symptoms Visual Grid (from Screen 2, multi-select)
                  Text(
                    l10n.commonSymptomsLabel,
                    style: Styles.text16BlackW700(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.commonSymptomsHint,
                    style: Styles.text12GrayW400(context),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: primarySymptoms.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isTablet ? 6 : 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.98,
                    ),
                    itemBuilder: (context, index) {
                      final sym = primarySymptoms[index];
                      final isSelected = _selectedSymptoms.contains(sym);

                      return InkWell(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedSymptoms.remove(sym);
                            } else {
                              _selectedSymptoms.add(sym);
                              if (_severity == 1) _severity = 2;
                            }
                          });
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primary.withValues(alpha: 0.14)
                                : AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? primary
                                  : AppColors.subtleBorder(context),
                              width: isSelected ? 1.8 : 1,
                            ),
                          ),
                          child: Stack(
                            children: [
                              if (isSelected)
                                PositionedDirectional(
                                  top: 0,
                                  end: 0,
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: primary,
                                    size: 16,
                                  ),
                                ),
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      sym.icon,
                                      size: 30,
                                      color: primary,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      sym.label(l10n),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Styles.text12W500(context)
                                          .copyWith(
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? primary
                                            : AppColors.textPrimary(context),
                                        height: 1.25,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 22),

                  // 3. Other / Accompanying Lupus Symptoms (from Screen 4)
                  Text(
                    l10n.otherSymptomsLabel,
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...secondarySymptoms.map((sym) {
                        final selected = _selectedSymptoms.contains(sym);
                        return FilterChip(
                          label: Text(
                            sym.label(l10n),
                            style: Styles.text12W500(context).copyWith(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary(context),
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: primary,
                          backgroundColor: AppColors.lavenderCard(context),
                          side: BorderSide(
                            color: selected
                                ? primary
                                : AppColors.subtleBorder(context),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onSelected: (val) {
                            setState(() {
                              if (val) {
                                _selectedSymptoms.add(sym);
                                if (_severity == 1) _severity = 2;
                              } else {
                                _selectedSymptoms.remove(sym);
                              }
                            });
                          },
                        );
                      }),
                      ..._customSymptoms.map((custom) {
                        return InputChip(
                          label: Text(
                            custom,
                            style: Styles.text12W500(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          backgroundColor: primary,
                          deleteIconColor: Colors.white,
                          side: BorderSide(color: primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onDeleted: () {
                            setState(() => _customSymptoms.remove(custom));
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Custom symptom quick input
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _customSymptomController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addCustomSymptom(),
                          style: Styles.textStyle14(context).copyWith(
                            color: AppColors.textPrimary(context),
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.customSymptomHint,
                            filled: true,
                            fillColor: AppColors.surface(context),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: _addCustomSymptom,
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(l10n.addCustomSymptomBtn),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // 4. Possible Triggers (Optional - high clinical value for Lupus)
                  Text(
                    l10n.possibleTriggersLabel,
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: SymptomTrigger.values.map((trigger) {
                      final selected = _selectedTriggers.contains(trigger);
                      return FilterChip(
                        avatar: Icon(
                          trigger.icon,
                          size: 16,
                          color: selected ? Colors.white : primary,
                        ),
                        label: Text(
                          trigger.label(l10n),
                          style: Styles.text12W500(context).copyWith(
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary(context),
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: primary,
                        backgroundColor: AppColors.surface(context),
                        side: BorderSide(
                          color: selected
                              ? primary
                              : AppColors.subtleBorder(context),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _selectedTriggers.add(trigger);
                            } else {
                              _selectedTriggers.remove(trigger);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 22),

                  // 5. Medication Adherence Question (from Screen 4)
                  Text(
                    l10n.medicationAdherenceQuestion,
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: MedicationAdherence.values.map((option) {
                      final selected = _adherence == option;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: option == MedicationAdherence.no ? 0 : 8,
                          ),
                          child: InkWell(
                            onTap: () => setState(() => _adherence = option),
                            borderRadius: BorderRadius.circular(14),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? option.bgColor(context)
                                    : AppColors.lavenderCard(context),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? option.color(context)
                                      : AppColors.subtleBorder(context),
                                  width: selected ? 1.6 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    option.icon,
                                    size: 16,
                                    color: selected
                                        ? option.color(context)
                                        : AppColors.textSecondary(context),
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      option.label(l10n),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Styles.text12W500(context)
                                          .copyWith(
                                        color: selected
                                            ? option.color(context)
                                            : AppColors.textPrimary(context),
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 22),

                  // 6. Date & Time Pickers (from Screen 2)
                  Text(
                    l10n.dateAndTimeSection,
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _PickerTile(
                          icon: Icons.calendar_today_rounded,
                          text: l10n.formatDate(_selectedDate),
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _PickerTile(
                          icon: Icons.access_time_rounded,
                          text: l10n.formatTime(_selectedTime),
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // 7. Notes
                  Text(
                    l10n.symptomNotesLabel,
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    style: Styles.textStyle14(context).copyWith(
                      color: AppColors.textPrimary(context),
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.symptomNotesHint,
                      filled: true,
                      fillColor: AppColors.surface(context),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // 8. Save CTA Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _isEditing
                            ? l10n.updateSymptomBtn
                            : l10n.saveSymptomBtn,
                        style: Styles.text16WhiteW700(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.subtleBorder(context)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: primary),
            const SizedBox(width: 8),
            Text(
              text,
              style: Styles.text12BlackW700(context),
            ),
          ],
        ),
      ),
    );
  }
}
