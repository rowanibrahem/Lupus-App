import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class AddTherapySessionView extends StatefulWidget {
  const AddTherapySessionView({super.key});

  @override
  State<AddTherapySessionView> createState() => _AddTherapySessionViewState();
}

class _AddTherapySessionViewState extends State<AddTherapySessionView> {
  final _formKey = GlobalKey<FormState>();
  final _typeController = TextEditingController();
  final _therapistController = TextEditingController();
  final _descController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 21, minute: 0);
  int _durationMinutes = 45;

  @override
  void dispose() {
    _typeController.dispose();
    _therapistController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    final schedule =
        '${l10n.formatDate(_selectedDate)} • ${l10n.formatTime(_selectedTime)} (${l10n.minutesLabel(_durationMinutes)})';

    context.read<PsychologicalSupportCubit>().addGroupTherapySession(
          title: _typeController.text.trim(),
          hostName: _therapistController.text.trim(),
          description: _descController.text.trim().isEmpty
              ? l10n.lupusCommunityDesc
              : _descController.text.trim(),
          scheduleLabel: schedule,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.sessionAddedSnack),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;
    const durations = [30, 45, 60];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: l10n.addTherapySessionTitle),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.sessionTypeLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _typeController,
                    validator: l10n.requiredValidator,
                    decoration: InputDecoration(
                      hintText: l10n.sessionTypeHint,
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(l10n.therapistNameLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _therapistController,
                    validator: l10n.requiredValidator,
                    decoration: InputDecoration(
                      hintText: l10n.therapistNameHint,
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(l10n.sessionDescLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.sessionDescHint,
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Text(l10n.dateAndTimeLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _PickerTile(
                          icon: Icons.calendar_month_rounded,
                          text: l10n.formatDate(_selectedDate),
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PickerTile(
                          icon: Icons.access_time_rounded,
                          text: l10n.formatTime(_selectedTime),
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  Text(l10n.sessionDurationLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: durations.map((mins) {
                      final selected = _durationMinutes == mins;
                      return ChoiceChip(
                        label: Text(l10n.minutesLabel(mins)),
                        selected: selected,
                        selectedColor: primary,
                        backgroundColor: AppColors.lavenderCard(context),
                        labelStyle: Styles.text12W500(context).copyWith(
                          color: selected
                              ? Colors.white
                              : AppColors.textPrimary(context),
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide.none,
                        onSelected: (_) =>
                            setState(() => _durationMinutes = mins),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        l10n.addSessionBtn,
                        style: Styles.text13WhiteW600(context).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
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
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.softSurface(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Row(
          children: [
            Icon(icon, color: primary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Styles.text12BlackW700(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
