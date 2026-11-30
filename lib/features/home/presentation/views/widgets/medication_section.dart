import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';
import 'medication_card.dart';

class MedicationsSection extends StatelessWidget {
  const MedicationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final medVm = MedicationViewModel.instance;
    final testVm = MedicalTestViewModel.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([medVm, testVm]),
      builder: (context, _) {
        final cards = <Widget>[];

        // Live medications if user has added any
        for (final med in medVm.medications.take(2)) {
          final phase = med.currentOrLatestPhase;
          final doseSummary = l10n.formatPhaseSummary(
            phase.quantityCount,
            phase.quantityUnit,
            phase.dosage,
          );
          final timeStr = phase.doseTimes.isNotEmpty
              ? l10n.formatTime(phase.doseTimes.first)
              : '';
          cards.add(
            MedicationCard(
              name: med.name,
              sub: med.scientificName ?? '',
              dose: doseSummary,
              time: timeStr,
              svgIcon: AssetIcons.medicine,
              accentColor: AppColors.primary(context),
              onTap: () => Navigator.of(context).pushNamed(
                Routes.myMedicationDetails,
                arguments: med.id,
              ),
            ),
          );
        }

        // Live upcoming tests if user has added any
        final upcomingTests = testVm.allTests
            .where((t) => t.isScheduledTest && !t.isCompleted)
            .take(2);
        for (final test in upcomingTests) {
          final timeStr = test.time != null
              ? l10n.formatTime(test.time!)
              : l10n.formatShortDate(test.date);
          cards.add(
            MedicationCard(
              name: test.testName,
              sub: test.location ??
                  (test.doctorName != null
                      ? l10n.doctorPrefix(test.doctorName!)
                      : l10n.formatDate(test.date)),
              dose: test.time != null ? l10n.formatDate(test.date) : '',
              time: timeStr,
              svgIcon: AssetIcons.tahalil,
              accentColor: const Color(0xFF0891B2),
              onTap: () => Navigator.of(context).pushNamed(
                Routes.medicalTestDetails,
                arguments: test.id,
              ),
            ),
          );
        }

        // Fallback localized sample cards when user hasn't added items yet
        if (cards.isEmpty) {
          cards.addAll([
            MedicationCard(
              name: l10n.sampleMedName,
              sub: l10n.sampleMedSub,
              dose: l10n.sampleMedDose,
              time: l10n.sampleMedTime,
              svgIcon: AssetIcons.medicine,
              accentColor: AppColors.primary(context),
              onTap: () =>
                  Navigator.of(context).pushNamed(Routes.myMedications),
            ),
            MedicationCard(
              name: l10n.sampleTestName,
              sub: l10n.sampleTestSub,
              dose: '',
              time: l10n.sampleTestTime,
              svgIcon: AssetIcons.tahalil,
              accentColor: const Color(0xFF0891B2),
              onTap: () =>
                  Navigator.of(context).pushNamed(Routes.medicalTest),
            ),
          ]);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.dosesAndAppointmentsTitle,
                  style: Styles.text16BlackW700(context),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(Routes.myMedications),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.viewAll,
                    style: Styles.text11PrimaryW600(context).copyWith(
                      color: AppColors.primary(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...List.generate(cards.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == cards.length - 1 ? 0 : 10,
                ),
                child: cards[index],
              );
            }),
          ],
        );
      },
    );
  }
}
