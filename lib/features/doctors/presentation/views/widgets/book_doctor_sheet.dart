import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_appointment_model.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_model.dart';
import 'package:lupus_app/features/doctors/presentation/view_models/doctor_view_model.dart';

void showBookDoctorSheet(
  BuildContext context, {
  required DoctorModel doctor,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _BookDoctorSheet(doctor: doctor),
  );
}

class _BookDoctorSheet extends StatefulWidget {
  final DoctorModel doctor;

  const _BookDoctorSheet({required this.doctor});

  @override
  State<_BookDoctorSheet> createState() => _BookDoctorSheetState();
}

class _BookDoctorSheetState extends State<_BookDoctorSheet> {
  DoctorConsultationType _type = DoctorConsultationType.clinic;
  late DateTime _selectedDate;
  late String _selectedSlot;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
    _selectedSlot = widget.doctor.availableSlots.first;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final now = DateTime.now();
    final upcomingDays = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day).add(Duration(days: i + 1)),
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.bookWithDoctorTitle,
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.doctor.displayName(l10n.isArabic)} • ${l10n.priceEgp(widget.doctor.consultationFeeEgp)}',
              style: Styles.text12GrayW400(context),
            ),
            const SizedBox(height: 16),

            // Consultation Type
            Text(
              l10n.consultationTypeLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ChoiceTile(
                    icon: Icons.local_hospital_outlined,
                    label: l10n.clinicVisitBadge,
                    selected: _type == DoctorConsultationType.clinic,
                    onTap: () =>
                        setState(() => _type = DoctorConsultationType.clinic),
                  ),
                ),
                if (widget.doctor.supportsOnline) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ChoiceTile(
                      icon: Icons.videocam_outlined,
                      label: l10n.onlineAvailableBadge,
                      selected: _type == DoctorConsultationType.online,
                      onTap: () =>
                          setState(() => _type = DoctorConsultationType.online),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // Day Picker
            Text(
              l10n.chooseDayLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 62,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: upcomingDays.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final day = upcomingDays[index];
                  final selected = day == _selectedDate;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 64,
                      decoration: BoxDecoration(
                        color: selected
                            ? primary
                            : (isDark
                                ? AppColors.deepBlue
                                : AppColors.lavenderCard(context)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? primary
                              : AppColors.subtleBorder(context),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.weekdayShortLabel(day.weekday),
                            style: Styles.text10BlackW600(context).copyWith(
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.85)
                                  : AppColors.textSecondary(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.formatShortDate(day),
                            style: Styles.text12BlackW700(context).copyWith(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Slot Picker
            Text(
              l10n.chooseSlotLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.doctor.availableSlots.map((slot) {
                final selected = _selectedSlot == slot;
                return ChoiceChip(
                  label: Text(
                    slot,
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
                  backgroundColor: isDark
                      ? AppColors.deepBlue
                      : AppColors.lavenderCard(context),
                  side: BorderSide(
                    color: selected ? primary : AppColors.subtleBorder(context),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onSelected: (_) => setState(() => _selectedSlot = slot),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Notes
            Text(
              l10n.bookingNotesLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: l10n.bookingNotesHint,
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  DoctorViewModel.instance.bookAppointment(
                    doctor: widget.doctor,
                    type: _type,
                    date: _selectedDate,
                    timeSlot: _selectedSlot,
                    notes: _notesController.text,
                  );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.doctorBookingConfirmedSnack,
                          style: const TextStyle(color: Colors.white),
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                },
                child: Text(l10n.confirmBookingBtn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.14)
              : AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? primary : AppColors.subtleBorder(context),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? primary : AppColors.textSecondary(context),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Styles.text11PrimaryW600(context).copyWith(
                  color: selected ? primary : AppColors.textPrimary(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
