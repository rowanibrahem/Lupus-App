import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/family_portal/presentation/manager/family_portal_cubit.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';

class FamilyTrackingView extends StatefulWidget {
  const FamilyTrackingView({super.key});

  @override
  State<FamilyTrackingView> createState() => _FamilyTrackingViewState();
}

class _FamilyTrackingViewState extends State<FamilyTrackingView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    MedicationViewModel.instance.loadFromStorage();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('متابعة حالة المريض', 'Patient Tracking')),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primary,
          unselectedLabelColor: AppColors.textSecondary(context),
          indicatorColor: primary,
          tabs: [
            Tab(text: l10n.tr('أدوية اليوم', "Today's Meds")),
            Tab(text: l10n.tr('التحاليل والتنبيهات', 'Tests & Alerts')),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          MedicationViewModel.instance,
          MedicalTestViewModel.instance,
        ]),
        builder: (context, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildMedicationsTab(context),
              _buildTestsTab(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMedicationsTab(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final doses = MedicationViewModel.instance.dosesForDate(DateTime.now());

    if (doses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.tr(
              'لا توجد جرعات مسجلة لليوم — ستظهر هنا أدوية المريض ومواعيدها تلقائياً.',
              'No doses scheduled today — patient medications appear here automatically.',
            ),
            textAlign: TextAlign.center,
            style: Styles.text12Gray(context),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      itemCount: doses.length,
      itemBuilder: (context, index) {
        final dose = doses[index];
        final isTaken = dose.status == DoseStatus.taken;
        final isOverdue =
            dose.status == DoseStatus.overdue || dose.status == DoseStatus.missed;

        Color badgeBg = primary.withValues(alpha: 0.12);
        Color badgeFg = primary;
        String statusText = l10n.tr('موعد قادم', 'Upcoming');
        if (isTaken) {
          badgeBg = AppColors.successBg(context);
          badgeFg = AppColors.successText(context);
          statusText = l10n.tr('تم أخذها', 'Taken');
        } else if (isOverdue) {
          badgeBg = AppColors.errorBg(context);
          badgeFg = AppColors.errorColor;
          statusText = l10n.tr('متأخرة', 'Overdue');
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.medication_rounded, color: badgeFg, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dose.medication.name,
                          style: Styles.text14BlackW700(context),
                        ),
                        Text(
                          '${dose.phase.summaryLine} • ${l10n.formatTime(dose.time)}',
                          style: Styles.text11GrayW500(context),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeFg,
                      ),
                    ),
                  ),
                ],
              ),
              if (isOverdue) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context
                          .read<FamilyPortalCubit>()
                          .sendEncouragementMessage(
                            l10n.tr(
                              'تذكير لطيف بميعاد دواء ${dose.medication.name} 💜',
                              'Gentle reminder for ${dose.medication.name} 💜',
                            ),
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.tr('تم إرسال تذكير لطيف للمريض',
                                'Gentle reminder sent to patient'),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_active_outlined,
                        size: 16),
                    label: Text(
                      l10n.tr('إرسال تذكير لطيف', 'Send Gentle Reminder'),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTestsTab(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final tests = MedicalTestViewModel.instance.allTests;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      children: [
        Text(
          l10n.tr('التحاليل الطبية المسجلة (${tests.length})',
              'Medical Tests (${tests.length})'),
          style: Styles.text16BlackW700(context),
        ),
        const SizedBox(height: 10),
        if (tests.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lavenderCard(context),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                l10n.tr(
                  'لا توجد تحاليل مسجلة حالياً — أي تحليل يضيفه المريض سيظهر هنا للمتابعة.',
                  'No tests recorded yet — tests added by the patient appear here.',
                ),
                textAlign: TextAlign.center,
                style: Styles.text12Gray(context),
              ),
            ),
          )
        else
          ...tests.map(
            (test) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? AppColors.indigoDark
                      : AppColors.lightGrayColor,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.science_outlined, color: primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          test.testName,
                          style: Styles.text14BlackW700(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.formatDate(test.date)}${test.location != null && test.location!.isNotEmpty ? ' • ${test.location}' : ''}',
                          style: Styles.text11GrayW500(context),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: test.isCompleted
                          ? AppColors.successBg(context)
                          : primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      test.isCompleted
                          ? l10n.tr('مكتمل', 'Done')
                          : l10n.tr('مجدول', 'Scheduled'),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: test.isCompleted
                            ? AppColors.successText(context)
                            : primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
