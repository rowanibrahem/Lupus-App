import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/shared_widgets/theme_toggle_button.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/view_models/symptom_tracker_view_model.dart';

class SymptomDoctorReportView extends StatefulWidget {
  const SymptomDoctorReportView({super.key});

  @override
  State<SymptomDoctorReportView> createState() =>
      _SymptomDoctorReportViewState();
}

class _SymptomDoctorReportViewState extends State<SymptomDoctorReportView> {
  int _selectedDays = 30;

  Future<void> _copyReport(BuildContext context) async {
    final l10n = context.l10n;
    final text = SymptomTrackerViewModel.instance.buildDoctorReportText(
      days: _selectedDays,
      l10n: l10n,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.reportCopiedSnack),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final viewModel = SymptomTrackerViewModel.instance;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.doctorReportTitle,
        actions: const [
          ThemeToggleButton(),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final summary = viewModel.computeSummary(
              days: _selectedDays,
              l10n: l10n,
            );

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
                        8,
                        horizontalPad,
                        32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.doctorReportSubtitle,
                            style: Styles.text12GrayW400(context)
                                .copyWith(height: 1.5),
                          ),
                          const SizedBox(height: 14),

                          // Period selector chips
                          Row(
                            children: [
                              _PeriodChip(
                                label: l10n.last7Days,
                                selected: _selectedDays == 7,
                                onTap: () => setState(() => _selectedDays = 7),
                              ),
                              const SizedBox(width: 8),
                              _PeriodChip(
                                label: l10n.last30Days,
                                selected: _selectedDays == 30,
                                onTap: () => setState(() => _selectedDays = 30),
                              ),
                              const SizedBox(width: 8),
                              _PeriodChip(
                                label: l10n.last90Days,
                                selected: _selectedDays == 90,
                                onTap: () => setState(() => _selectedDays = 90),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          if (summary.totalLogs == 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: AppColors.lavenderCard(context),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.analytics_outlined,
                                    size: 36,
                                    color: primary,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    l10n.noDataForPeriod,
                                    style: Styles.text14BlackW700(context),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            // Trend + KPI Grid
                            _TrendSummaryBanner(summary: summary),
                            const SizedBox(height: 14),
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: isTablet ? 4 : 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: isTablet ? 1.55 : 1.75,
                              children: [
                                _ReportMetricCard(
                                  label: l10n.avgSeverityLabel,
                                  value: l10n.severityOutOfFive(
                                    summary.averageSeverity.toStringAsFixed(1),
                                  ),
                                  icon: Icons.speed_rounded,
                                  accent: primary,
                                ),
                                _ReportMetricCard(
                                  label: l10n.flareDaysLabel,
                                  value: '${summary.flareDaysCount}',
                                  icon: Icons.local_fire_department_rounded,
                                  accent: AppColors.errorColor,
                                ),
                                _ReportMetricCard(
                                  label: l10n.medAdherenceRateLabel,
                                  value: '${summary.adherencePercentage}%',
                                  icon: Icons.medication_rounded,
                                  accent: AppColors.successText(context),
                                ),
                                _ReportMetricCard(
                                  label: l10n.totalLogsLabel,
                                  value: '${summary.totalLogs}',
                                  icon: Icons.fact_check_rounded,
                                  accent: const Color(0xFF0891B2),
                                ),
                              ],
                            ),

                            // Symptom frequency bars
                            if (summary.topSymptoms.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              Text(
                                l10n.mostFrequentSymptoms,
                                style: Styles.text16BlackW700(context),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.surface(context),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.subtleBorder(context),
                                  ),
                                ),
                                child: Column(
                                  children:
                                      summary.topSymptoms.take(6).map((entry) {
                                    final maxCount =
                                        summary.topSymptoms.first.value;
                                    final ratio = maxCount == 0
                                        ? 0.0
                                        : entry.value / maxCount;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                entry.key,
                                                style: Styles.text12BlackW700(
                                                  context,
                                                ),
                                              ),
                                              Text(
                                                l10n.timesCountLabel(
                                                  entry.value,
                                                ),
                                                style: Styles.text11PrimaryW600(
                                                  context,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: LinearProgressIndicator(
                                              value: ratio,
                                              minHeight: 8,
                                              backgroundColor:
                                                  AppColors.lavenderCard(
                                                context,
                                              ),
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],

                            // Common triggers
                            if (summary.topTriggers.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              Text(
                                l10n.commonTriggersTitle,
                                style: Styles.text16BlackW700(context),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: summary.topTriggers.map((entry) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.lavenderCard(context),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.subtleBorder(context),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          entry.key.icon,
                                          size: 16,
                                          color: primary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${entry.key.label(l10n)} (${entry.value})',
                                          style:
                                              Styles.text12BlackW700(context),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],

                            // Chronological log
                            const SizedBox(height: 20),
                            Text(
                              l10n.allRecordedLogs,
                              style: Styles.text16BlackW700(context),
                            ),
                            const SizedBox(height: 10),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: summary.logs.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final log = summary.logs[index];
                                final sevColor = SymptomSeverityStyle.color(
                                  log.severity,
                                  context,
                                );
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface(context),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.subtleBorder(context),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${l10n.formatDate(log.dateTime)} • ${l10n.formatTime(log.timeOfDay)}',
                                            style:
                                                Styles.text11GrayW500(context),
                                          ),
                                          Text(
                                            '${log.severity}/5 • ${SymptomSeverityStyle.label(log.severity, l10n)}',
                                            style: TextStyle(
                                              fontSize: getResponsiveFontSize(
                                                context,
                                                fontSize: 11,
                                              ),
                                              fontWeight: FontWeight.w700,
                                              color: sevColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        log.allSymptomLabels(l10n).join(' • '),
                                        style: Styles.text12BlackW700(context),
                                      ),
                                      if (log.notes != null &&
                                          log.notes!.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          log.notes!,
                                          style: Styles.text12GrayW400(context),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: () => _copyReport(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.copy_rounded, size: 20),
                                label: Text(
                                  l10n.copyReportBtn,
                                  style: Styles.text16WhiteW700(context),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? primary : AppColors.lavenderCard(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? primary : AppColors.subtleBorder(context),
            ),
          ),
          child: Text(
            label,
            style: Styles.text12W500(context).copyWith(
              color: selected ? Colors.white : AppColors.textPrimary(context),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrendSummaryBanner extends StatelessWidget {
  final SymptomPeriodSummary summary;

  const _TrendSummaryBanner({required this.summary});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, desc, icon, bg, fg) = switch (summary.trend) {
      SymptomTrendDirection.improving => (
          l10n.trendImproving,
          l10n.trendImprovingDesc,
          Icons.trending_down_rounded,
          AppColors.successBg(context),
          AppColors.successText(context),
        ),
      SymptomTrendDirection.worsening => (
          l10n.trendWorsening,
          l10n.trendWorseningDesc,
          Icons.trending_up_rounded,
          AppColors.errorBg(context),
          AppColors.errorColor,
        ),
      SymptomTrendDirection.stable => (
          l10n.trendStable,
          l10n.trendStableDesc,
          Icons.trending_flat_rounded,
          AppColors.warningBg(context),
          AppColors.warningText(context),
        ),
      SymptomTrendDirection.notEnoughData => (
          l10n.trendNotEnoughData,
          l10n.trendNotEnoughDataDesc,
          Icons.auto_graph_rounded,
          AppColors.lavenderCard(context),
          AppColors.primary(context),
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.healthTrendTitle}: $label',
                  style: Styles.text14BlackW700(context).copyWith(color: fg),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: Styles.text12GrayW400(context).copyWith(
                    color: AppColors.textPrimary(context),
                    height: 1.45,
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

class _ReportMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _ReportMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.subtleBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Styles.text11GrayW500(context),
                ),
              ),
            ],
          ),
          Text(
            value,
            style: Styles.textStyle18(context).copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
