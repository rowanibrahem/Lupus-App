import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';
import 'package:uuid/uuid.dart';

class _PhaseDraft {
  final String id;
  final TextEditingController dosageController;
  final TextEditingController quantityController;
  String quantityUnit;
  MedicationFrequency frequency;
  List<TimeOfDay> doseTimes;
  String mealTiming;
  DateTime startDate;
  DateTime? endDate;
  bool isOngoing;

  _PhaseDraft({
    required this.id,
    String dosage = '',
    String quantity = '1',
    this.quantityUnit = 'قرص',
    this.frequency = MedicationFrequency.daily,
    List<TimeOfDay>? doseTimes,
    this.mealTiming = 'قبل الفطار',
    required this.startDate,
    this.endDate,
    this.isOngoing = false,
  })  : dosageController = TextEditingController(text: dosage),
        quantityController = TextEditingController(text: quantity),
        doseTimes = doseTimes ?? [const TimeOfDay(hour: 21, minute: 0)];

  void dispose() {
    dosageController.dispose();
    quantityController.dispose();
  }
}

class AddMedicationBody extends StatefulWidget {
  final MedicationModel? existingMedication;

  const AddMedicationBody({
    super.key,
    this.existingMedication,
  });

  @override
  State<AddMedicationBody> createState() => _AddMedicationBodyState();
}

class _AddMedicationBodyState extends State<AddMedicationBody> {
  static const List<String> _mealTimingOptions = [
    'قبل الفطار',
    'بعد الفطار',
    'قبل الغداء',
    'بعد الغداء',
    'قبل العشاء',
    'بعد العشاء',
    'قبل النوم',
    'في أي وقت',
  ];

  static const List<String> _unitOptions = [
    'قرص',
    'كبسولة',
    'مل',
    'حقنة',
  ];

  static const List<int> _reminderBeforeOptions = [10, 15, 30, 60];
  static const List<int> _repeatEveryOptions = [15, 30, 60];

  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();
  final _nameController = TextEditingController();
  final _scientificNameController = TextEditingController();
  final _notesController = TextEditingController();

  final List<_PhaseDraft> _phases = [];
  bool _isMultiPhase = false;
  int _reminderBeforeMinutes = 15;
  int _repeatEveryMinutes = 15;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingMedication;
    if (existing != null) {
      _nameController.text = existing.name;
      _scientificNameController.text = existing.scientificName ?? '';
      _notesController.text = existing.notes ?? '';
      _reminderBeforeMinutes = existing.reminderBeforeMinutes;
      _repeatEveryMinutes = existing.repeatReminderEveryMinutes;
      _isMultiPhase = existing.phases.length > 1;
      for (final p in existing.phases) {
        final qtyStr = p.quantityCount == p.quantityCount.roundToDouble()
            ? p.quantityCount.toInt().toString()
            : p.quantityCount.toString();
        _phases.add(
          _PhaseDraft(
            id: p.id,
            dosage: p.dosage,
            quantity: qtyStr,
            quantityUnit: _unitOptions.contains(p.quantityUnit)
                ? p.quantityUnit
                : 'قرص',
            frequency: p.frequency,
            doseTimes: List<TimeOfDay>.from(p.doseTimes),
            mealTiming: _mealTimingOptions.contains(p.mealTiming)
                ? p.mealTiming
                : _mealTimingOptions.first,
            startDate: p.normalizedStart,
            endDate: p.normalizedEnd,
            isOngoing: p.normalizedEnd == null,
          ),
        );
      }
    } else {
      final today = normalizeDate(DateTime.now());
      _phases.add(
        _PhaseDraft(
          id: _uuid.v4(),
          startDate: today,
          endDate: DateTime(today.year, today.month + 1, today.day),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _scientificNameController.dispose();
    _notesController.dispose();
    for (final p in _phases) {
      p.dispose();
    }
    super.dispose();
  }

  InputDecoration _transparentDecoration(
    BuildContext context, {
    required String hintText,
    Widget? suffixIcon,
  }) {
    final borderColor = AppColors.border(context);
    final primary = AppColors.primary(context);

    return InputDecoration(
      hintText: hintText,
      filled: false,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.errorColor, width: 1.4),
      ),
    );
  }

  void _addNewPhase() {
    final last = _phases.last;
    final nextStart = last.endDate != null
        ? last.endDate!.add(const Duration(days: 1))
        : last.startDate.add(const Duration(days: 30));
    final nextEnd =
        DateTime(nextStart.year, nextStart.month + 2, nextStart.day);

    setState(() {
      if (last.isOngoing) {
        last.isOngoing = false;
        last.endDate = last.startDate.add(const Duration(days: 30));
      }
      _phases.add(
        _PhaseDraft(
          id: _uuid.v4(),
          dosage: last.dosageController.text,
          quantity: '1',
          quantityUnit: last.quantityUnit,
          frequency: last.frequency,
          doseTimes: List<TimeOfDay>.from(last.doseTimes),
          mealTiming: last.mealTiming,
          startDate: nextStart,
          endDate: nextEnd,
        ),
      );
    });
  }

  void _removePhase(int index) {
    if (_phases.length <= 1) return;
    setState(() {
      final removed = _phases.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _pickDate({
    required _PhaseDraft draft,
    required bool isStart,
  }) async {
    final initial = isStart
        ? draft.startDate
        : (draft.endDate ?? draft.startDate.add(const Duration(days: 30)));
    final first = isStart ? DateTime(2020) : draft.startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: DateTime(2035),
    );

    if (picked == null) return;
    setState(() {
      final normalized = normalizeDate(picked);
      if (isStart) {
        draft.startDate = normalized;
        if (draft.endDate != null && draft.endDate!.isBefore(normalized)) {
          draft.endDate = normalized.add(const Duration(days: 30));
        }
      } else {
        draft.isOngoing = false;
        draft.endDate = normalized;
      }
    });
  }

  Future<void> _pickTime(_PhaseDraft draft, int timeIndex) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: draft.doseTimes[timeIndex],
    );

    if (picked != null) {
      setState(() => draft.doseTimes[timeIndex] = picked);
    }
  }

  void _applyQuickDuration(
    _PhaseDraft draft, {
    int? days,
    int? months,
    bool ongoing = false,
  }) {
    setState(() {
      if (ongoing) {
        draft.isOngoing = true;
        draft.endDate = null;
      } else {
        draft.isOngoing = false;
        if (months != null) {
          draft.endDate = DateTime(
            draft.startDate.year,
            draft.startDate.month + months,
            draft.startDate.day,
          );
        } else if (days != null) {
          draft.endDate = draft.startDate.add(Duration(days: days));
        }
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final activeDrafts = _isMultiPhase ? _phases : [_phases.first];
    final builtPhases = <MedicationDosePhase>[];

    for (final draft in activeDrafts) {
      final parsedQty =
          double.tryParse(draft.quantityController.text.trim()) ?? 1;
      if (!draft.isOngoing &&
          draft.endDate != null &&
          draft.endDate!.isBefore(draft.startDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.endDateAfterStartError),
            backgroundColor: AppColors.errorColor,
          ),
        );
        return;
      }

      builtPhases.add(
        MedicationDosePhase(
          id: draft.id,
          startDate: draft.startDate,
          endDate: draft.isOngoing ? null : draft.endDate,
          dosage: draft.dosageController.text.trim(),
          quantityCount: parsedQty <= 0 ? 1 : parsedQty,
          quantityUnit: draft.quantityUnit,
          frequency: draft.frequency,
          doseTimes: List<TimeOfDay>.from(draft.doseTimes),
          mealTiming: draft.mealTiming,
        ),
      );
    }

    final viewModel = MedicationViewModel.instance;
    final existing = widget.existingMedication;

    if (existing == null) {
      await viewModel.addMedication(
        name: _nameController.text,
        scientificName: _scientificNameController.text,
        phases: builtPhases,
        reminderBeforeMinutes: _reminderBeforeMinutes,
        repeatReminderEveryMinutes: _repeatEveryMinutes,
        notes: _notesController.text,
      );
    } else {
      await viewModel.updateMedication(
        existing.copyWith(
          name: _nameController.text.trim(),
          scientificName: _scientificNameController.text.trim().isEmpty
              ? null
              : _scientificNameController.text.trim(),
          phases: builtPhases,
          reminderBeforeMinutes: _reminderBeforeMinutes,
          repeatReminderEveryMinutes: _repeatEveryMinutes,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        ),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? context.l10n.medicationAddedSuccess
              : context.l10n.medicationUpdatedSuccess,
        ),
        backgroundColor: AppColors.primary(context),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final visiblePhases = _isMultiPhase ? _phases : [_phases.first];
    final primary = AppColors.primary(context);
    final borderColor = AppColors.border(context);
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;
        final isVeryNarrow = constraints.maxWidth < 340;
        final horizontalPad = isTablet ? 28.0 : 18.0;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPad,
                      vertical: 12,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Medication Name
                          _FieldLabel(l10n.medicationName),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _nameController,
                            style: Styles.text14BlackW700(context).copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return l10n.requiredField;
                              }
                              return null;
                            },
                            decoration: _transparentDecoration(
                              context,
                              hintText: l10n.enterMedicationName,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Optional Scientific Name
                          _FieldLabel(l10n.scientificNameOptional),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _scientificNameController,
                            style: Styles.text14BlackW700(context).copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: _transparentDecoration(
                              context,
                              hintText: l10n.scientificNameHint,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Multi-phase / tapering toggle
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _isMultiPhase ? primary : borderColor,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.doseChangesQuestion,
                                        style: Styles.text12BlackW700(context),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        l10n.doseChangesHint,
                                        style: Styles.text11GrayW500(context),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: _isMultiPhase,
                                  activeThumbColor: primary,
                                  onChanged: (value) {
                                    setState(() {
                                      _isMultiPhase = value;
                                      if (value && _phases.length == 1) {
                                        _addNewPhase();
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Phase sections
                          ...List.generate(visiblePhases.length, (index) {
                            final draft = visiblePhases[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: _buildPhaseSection(
                                context: context,
                                draft: draft,
                                index: index,
                                showPhaseHeader: _isMultiPhase,
                                isVeryNarrow: isVeryNarrow,
                              ),
                            );
                          }),

                          if (_isMultiPhase) ...[
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _addNewPhase,
                                icon: const Icon(Icons.add_rounded, size: 20),
                                label: Text(l10n.addNewPhase),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                          ],

                          // Smart Reminders Settings
                          _FieldLabel(l10n.smartRemindersTitle),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l10n.remindBefore,
                                        style: Styles.text12BlackW700(context)
                                            .copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DropdownButtonHideUnderline(
                                      child: DropdownButton<int>(
                                        value: _reminderBeforeMinutes,
                                        dropdownColor:
                                            AppColors.surface(context),
                                        icon: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: primary,
                                        ),
                                        items: _reminderBeforeOptions
                                            .map(
                                              (m) => DropdownMenuItem<int>(
                                                value: m,
                                                child: Text(
                                                  l10n.minutesLabel(m),
                                                  style: Styles.text12BlackW700(
                                                          context)
                                                      .copyWith(
                                                    color: primary,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(
                                              () =>
                                                  _reminderBeforeMinutes = val,
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(
                                  height: 14,
                                  color: AppColors.subtleBorder(context),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l10n.repeatWhenOverdue,
                                        style: Styles.text12BlackW700(context)
                                            .copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DropdownButtonHideUnderline(
                                      child: DropdownButton<int>(
                                        value: _repeatEveryMinutes,
                                        dropdownColor:
                                            AppColors.surface(context),
                                        icon: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: primary,
                                        ),
                                        items: _repeatEveryOptions
                                            .map(
                                              (m) => DropdownMenuItem<int>(
                                                value: m,
                                                child: Text(
                                                  l10n.everyMinutesLabel(m),
                                                  style: Styles.text12BlackW700(
                                                          context)
                                                      .copyWith(
                                                    color: primary,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(
                                              () => _repeatEveryMinutes = val,
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Optional Notes
                          _FieldLabel(l10n.notesOptional),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 2,
                            style: Styles.text14BlackW700(context).copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: _transparentDecoration(
                              context,
                              hintText: l10n.notesHint,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Add / Save button
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    8,
                    horizontalPad,
                    16,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        widget.existingMedication == null
                            ? l10n.add
                            : l10n.saveChanges,
                        style: Styles.text16WhiteW700(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhaseSection({
    required BuildContext context,
    required _PhaseDraft draft,
    required int index,
    required bool showPhaseHeader,
    required bool isVeryNarrow,
  }) {
    final primary = AppColors.primary(context);
    final borderColor = AppColors.border(context);
    final l10n = context.l10n;

    final dosageField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(l10n.dosage),
        const SizedBox(height: 8),
        TextFormField(
          controller: draft.dosageController,
          style: Styles.text14BlackW700(context).copyWith(
            fontWeight: FontWeight.w500,
          ),
          decoration: _transparentDecoration(context, hintText: l10n.dosageHint),
        ),
      ],
    );

    final quantityField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(l10n.quantity),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: draft.quantityController,
                style: Styles.text14BlackW700(context).copyWith(
                  fontWeight: FontWeight.w500,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.requiredField;
                  }
                  final parsed = double.tryParse(val.trim());
                  if (parsed == null || parsed <= 0) return l10n.validNumber;
                  return null;
                },
                decoration: _transparentDecoration(context, hintText: '1'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 4,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: draft.quantityUnit,
                    isExpanded: true,
                    dropdownColor: AppColors.surface(context),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.textSecondary(context),
                    ),
                    items: _unitOptions
                        .map(
                          (u) => DropdownMenuItem<String>(
                            value: u,
                            child: Text(
                              l10n.translateUnit(u),
                              style: Styles.text12BlackW700(context).copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => draft.quantityUnit = val);
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    final timeField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldLabel(l10n.timeLabel),
            GestureDetector(
              onTap: () {
                setState(() {
                  draft.doseTimes.add(const TimeOfDay(hour: 9, minute: 0));
                });
              },
              child: Text(
                l10n.addAnotherTime,
                style: Styles.text11PrimaryW600(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...List.generate(draft.doseTimes.length, (tIdx) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: tIdx < draft.doseTimes.length - 1 ? 8 : 0,
            ),
            child: InkWell(
              onTap: () => _pickTime(draft, tIdx),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.formatTime(draft.doseTimes[tIdx]),
                      style: Styles.text12BlackW700(context).copyWith(
                        color: AppColors.textHeading(context),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 17,
                          color: primary,
                        ),
                        if (draft.doseTimes.length > 1) ...[
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                draft.doseTimes.removeAt(tIdx);
                              });
                            },
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.errorColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );

    final mealField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(l10n.mealTimingLabel),
        const SizedBox(height: 8),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: draft.mealTiming,
              isExpanded: true,
              dropdownColor: AppColors.surface(context),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AppColors.textSecondary(context),
              ),
              items: _mealTimingOptions
                  .map(
                    (opt) => DropdownMenuItem<String>(
                      value: opt,
                      child: Text(
                        l10n.translateMealTiming(opt),
                        style: Styles.text12BlackW700(context).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => draft.mealTiming = val);
                }
              },
            ),
          ),
        ),
      ],
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showPhaseHeader) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.phaseLabel(index + 1),
                  style: Styles.text12BlackW700(context).copyWith(
                    color: primary,
                  ),
                ),
              ),
              if (_phases.length > 1)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _removePhase(index),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.errorColor,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],

        // Dosage & Quantity (responsive)
        if (isVeryNarrow) ...[
          dosageField,
          const SizedBox(height: 12),
          quantityField,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: dosageField),
              const SizedBox(width: 12),
              Expanded(child: quantityField),
            ],
          ),
        const SizedBox(height: 16),

        // Frequency Dropdown (Purple button)
        _FieldLabel(l10n.frequencyLabel),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<MedicationFrequency>(
              value: draft.frequency,
              isExpanded: true,
              dropdownColor: AppColors.surface(context),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.whiteColor,
              ),
              selectedItemBuilder: (context) {
                return MedicationFrequency.values
                    .map(
                      (f) => Center(
                        child: Text(
                          l10n.translateFrequency(f.label),
                          style: Styles.text13WhiteW600(context).copyWith(
                            fontSize:
                                getResponsiveFontSize(context, fontSize: 14),
                          ),
                        ),
                      ),
                    )
                    .toList();
              },
              items: MedicationFrequency.values
                  .map(
                    (f) => DropdownMenuItem<MedicationFrequency>(
                      value: f,
                      child: Text(
                        l10n.translateFrequency(f.label),
                        style: Styles.text12BlackW700(context),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => draft.frequency = val);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Time & Meal Timing (responsive)
        if (isVeryNarrow) ...[
          timeField,
          const SizedBox(height: 12),
          mealField,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: timeField),
              const SizedBox(width: 12),
              Expanded(child: mealField),
            ],
          ),
        const SizedBox(height: 16),

        // Treatment Duration
        _FieldLabel(
          showPhaseHeader ? l10n.phaseDuration : l10n.treatmentDuration,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _DurationPresetChip(
              label: l10n.oneMonth,
              onTap: () => _applyQuickDuration(draft, months: 1),
            ),
            _DurationPresetChip(
              label: l10n.twoMonths,
              onTap: () => _applyQuickDuration(draft, months: 2),
            ),
            _DurationPresetChip(
              label: l10n.threeMonths,
              onTap: () => _applyQuickDuration(draft, months: 3),
            ),
            _DurationPresetChip(
              label: l10n.ongoing,
              selected: draft.isOngoing,
              onTap: () => _applyQuickDuration(draft, ongoing: true),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(l10n.from),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => _pickDate(draft: draft, isStart: true),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.formatDate(draft.startDate),
                              style: Styles.text12BlackW700(context).copyWith(
                                color: AppColors.textHeading(context),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(l10n.to),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => _pickDate(draft: draft, isStart: false),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              draft.isOngoing || draft.endDate == null
                                  ? l10n.ongoing
                                  : l10n.formatDate(draft.endDate!),
                              style: Styles.text12BlackW700(context).copyWith(
                                color: draft.isOngoing
                                    ? primary
                                    : AppColors.textHeading(context),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );

    if (!showPhaseHeader) return content;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primary.withValues(alpha: 0.45),
        ),
      ),
      child: content,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Styles.text12BlackW700(context).copyWith(height: 1.0),
    );
  }
}

class _DurationPresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DurationPresetChip({
    required this.label,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? primary : AppColors.border(context),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: getResponsiveFontSize(context, fontSize: 11),
            fontWeight: FontWeight.w600,
            color: selected
                ? AppColors.whiteColor
                : AppColors.textHeading(context),
          ),
        ),
      ),
    );
  }
}
