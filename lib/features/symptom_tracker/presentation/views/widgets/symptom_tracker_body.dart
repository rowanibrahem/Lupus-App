import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/view_models/symptom_tracker_view_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/widgets/symptom_calendar_card.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/widgets/symptom_log_card.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/widgets/symptom_severity_chart_card.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/widgets/symptom_trend_header_card.dart';

class SymptomTrackerBody extends StatefulWidget {
  const SymptomTrackerBody({super.key});

  @override
  State<SymptomTrackerBody> createState() => _SymptomTrackerBodyState();
}

class _SymptomTrackerBodyState extends State<SymptomTrackerBody> {
  int _selectedTab = 0; // 0: Overview, 1: Calendar

  Future<void> _confirmDelete(
    BuildContext context,
    SymptomLogModel log,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          l10n.deleteSymptomConfirmTitle,
          style: Styles.text16BlackW700(context),
        ),
        content: Text(
          l10n.deleteSymptomConfirmMsg,
          style: Styles.textStyle14(context),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancelBtn),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.deleteBtn),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      SymptomTrackerViewModel.instance.deleteLog(log.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.symptomDeletedSnack),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.secondaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
    }
  }

  void _openEditLog(BuildContext context, SymptomLogModel log) {
    Navigator.of(context).pushNamed(
      Routes.addSymptomLog,
      arguments: log,
    );
  }

  void _openAddLogForDate(BuildContext context, DateTime date) {
    Navigator.of(context).pushNamed(
      Routes.addSymptomLog,
      arguments: date,
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = SymptomTrackerViewModel.instance;
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isEmpty) {
          return const _EmptySymptomTrackerView();
        }

        final summaryDays =
            viewModel.chartRange == SymptomChartRange.week ? 7 : 30;
        final summary = viewModel.computeSummary(
          days: summaryDays,
          l10n: l10n,
        );

        final selectedDayLogs = viewModel.logsForDate(viewModel.selectedDate);
        final allLogs = viewModel.logs;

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
                    96,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Modern segmented switcher: Overview | Calendar
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.lavenderCard(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.subtleBorder(context),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SegmentButton(
                                label: l10n.overviewTab,
                                icon: Icons.insights_rounded,
                                selected: _selectedTab == 0,
                                onTap: () => setState(() => _selectedTab = 0),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _SegmentButton(
                                label: l10n.calendarTab,
                                icon: Icons.calendar_month_rounded,
                                selected: _selectedTab == 1,
                                onTap: () => setState(() => _selectedTab = 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_selectedTab == 0) ...[
                        // Overview Tab
                        SymptomTrendHeaderCard(
                          summary: summary,
                          onOpenDoctorReport: () => Navigator.of(context)
                              .pushNamed(Routes.symptomDoctorReport),
                        ),
                        const SizedBox(height: 16),
                        SymptomSeverityChartCard(viewModel: viewModel),

                        // Most frequent symptoms breakdown
                        if (summary.topSymptoms.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text(
                            l10n.mostFrequentSymptoms,
                            style: Styles.text14BlackW700(context),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: summary.topSymptoms.take(6).map((entry) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface(context),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: primary.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      entry.key,
                                      style: Styles.text12BlackW700(context),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: primary.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${entry.value}',
                                        style: Styles.text11PrimaryW600(context),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],

                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.recentLogsTitle,
                              style: Styles.text16BlackW700(context),
                            ),
                            Text(
                              '${allLogs.length}',
                              style: Styles.text12BlackW700(context).copyWith(
                                color: primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _LogsListSection(
                          logs: allLogs,
                          isTablet: isTablet,
                          onTap: (log) => _openEditLog(context, log),
                          onDelete: (log) => _confirmDelete(context, log),
                        ),
                      ] else ...[
                        // Calendar Tab
                        SymptomCalendarCard(viewModel: viewModel),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.logsForSelectedDay,
                              style: Styles.text16BlackW700(context),
                            ),
                            Text(
                              _formatSelectedDateTitle(
                                context,
                                viewModel.selectedDate,
                              ),
                              style: Styles.text12Gray(context).copyWith(
                                color: primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (selectedDayLogs.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 26,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softSurface(context),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.subtleBorder(context),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.event_note_rounded,
                                  color: primary,
                                  size: 32,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  l10n.noLogsForSelectedDay,
                                  style: Styles.text14BlackW700(context),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: () => _openAddLogForDate(
                                    context,
                                    viewModel.selectedDate,
                                  ),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: Text(l10n.logForThisDayBtn),
                                ),
                              ],
                            ),
                          )
                        else
                          _LogsListSection(
                            logs: selectedDayLogs,
                            isTablet: isTablet,
                            onTap: (log) => _openEditLog(context, log),
                            onDelete: (log) => _confirmDelete(context, log),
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
    );
  }

  String _formatSelectedDateTitle(BuildContext context, DateTime date) {
    final l10n = context.l10n;
    final today = normalizeSymptomDate(DateTime.now());
    if (date == today) return '${l10n.today} • ${l10n.formatShortDate(date)}';
    if (date == today.subtract(const Duration(days: 1))) {
      return '${l10n.yesterday} • ${l10n.formatShortDate(date)}';
    }
    return l10n.formatDate(date);
  }
}

class _LogsListSection extends StatelessWidget {
  final List<SymptomLogModel> logs;
  final bool isTablet;
  final ValueChanged<SymptomLogModel> onTap;
  final ValueChanged<SymptomLogModel> onDelete;

  const _LogsListSection({
    required this.logs,
    required this.isTablet,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (isTablet) {
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: logs.map((log) {
          return SizedBox(
            width: 355,
            child: SymptomLogCard(
              log: log,
              onTap: () => onTap(log),
              onDelete: () => onDelete(log),
            ),
          );
        }).toList(),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: logs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final log = logs[index];
        return SymptomLogCard(
          log: log,
          onTap: () => onTap(log),
          onDelete: () => onDelete(log),
        );
      },
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : AppColors.textSecondary(context),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Styles.text12BlackW700(context).copyWith(
                color:
                    selected ? Colors.white : AppColors.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySymptomTrackerView extends StatelessWidget {
  const _EmptySymptomTrackerView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 200,
                child: Image.asset(
                  AssetImages.medicalTest,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.symptomTrackerEmptyTitle,
                style: Styles.text16BlackW700(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.symptomTrackerEmptySubtitle,
                textAlign: TextAlign.center,
                style: Styles.textStyle14(context).copyWith(
                  color: AppColors.textSecondary(context),
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(Routes.addSymptomLog),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: AppColors.whiteColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 22),
                  label: Text(
                    l10n.logFirstSymptom,
                    style: Styles.text16WhiteW700(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
