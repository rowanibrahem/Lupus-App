import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';

class SymptomTrendHeaderCard extends StatelessWidget {
  final SymptomPeriodSummary summary;
  final VoidCallback onOpenDoctorReport;

  const SymptomTrendHeaderCard({
    super.key,
    required this.summary,
    required this.onOpenDoctorReport,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);

    final (trendLabel, trendDesc, trendIcon, badgeBg, badgeFg) =
        switch (summary.trend) {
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
          Colors.white.withValues(alpha: 0.18),
          Colors.white,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? const [Color(0xFF4C1D95), Color(0xFF2B265A)]
              : const [Color(0xFF6518C8), Color(0xFF9067E8)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary(context).withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.healthTrendTitle,
                      style: Styles.text12WhiteW400(context).copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(trendIcon, size: 16, color: badgeFg),
                          const SizedBox(width: 6),
                          Text(
                            trendLabel,
                            style: TextStyle(
                              fontSize:
                                  getResponsiveFontSize(context, fontSize: 12),
                              fontWeight: FontWeight.w700,
                              color: badgeFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onOpenDoctorReport,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.assignment_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.doctorReportTitle,
                        style: Styles.text13WhiteW600(context).copyWith(
                          fontSize:
                              getResponsiveFontSize(context, fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            trendDesc,
            style: Styles.text12WhiteW400(context).copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeaderStatPill(
                  label: l10n.avgSeverityLabel,
                  value: summary.totalLogs == 0
                      ? '--'
                      : '${summary.averageSeverity.toStringAsFixed(1)}/5',
                  icon: Icons.speed_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeaderStatPill(
                  label: l10n.flareDaysLabel,
                  value: '${summary.flareDaysCount}',
                  icon: Icons.local_fire_department_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeaderStatPill(
                  label: l10n.medAdherenceRateLabel,
                  value: summary.totalLogs == 0
                      ? '--'
                      : '${summary.adherencePercentage}%',
                  icon: Icons.medication_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStatPill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _HeaderStatPill({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.85)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: getResponsiveFontSize(context, fontSize: 10),
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Styles.text16WhiteW700(context).copyWith(
              fontSize: getResponsiveFontSize(context, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
