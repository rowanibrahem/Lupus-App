import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/view_models/symptom_tracker_view_model.dart';

class SymptomSeverityChartCard extends StatelessWidget {
  final SymptomTrackerViewModel viewModel;

  const SymptomSeverityChartCard({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final isWeek = viewModel.chartRange == SymptomChartRange.week;

    final List<_ChartPoint> points;
    if (isWeek) {
      final weekDays = viewModel.currentWeekDays;
      points = weekDays.map((day) {
        return _ChartPoint(
          date: day,
          label: l10n.weekdayShortLabel(day.weekday),
          value: viewModel.avgSeverityForDate(day),
        );
      }).toList();
    } else {
      // Group last 30 days into 6 five-day buckets for clean visual trend
      final today = normalizeSymptomDate(DateTime.now());
      points = List.generate(6, (bucketIndex) {
        final bucketEnd = today.subtract(Duration(days: (5 - bucketIndex) * 5));
        final bucketStart = bucketEnd.subtract(const Duration(days: 4));
        double sum = 0;
        int count = 0;
        for (int d = 0; d < 5; d++) {
          final day = bucketStart.add(Duration(days: d));
          final avg = viewModel.avgSeverityForDate(day);
          if (avg != null) {
            sum += avg;
            count++;
          }
        }
        return _ChartPoint(
          date: bucketEnd,
          label: l10n.formatShortDate(bucketEnd),
          value: count == 0 ? null : sum / count,
        );
      });
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.indigoDark
              : primary.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.weeklyChartTitle,
                  style: Styles.text14BlackW700(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _RangeToggleChip(
                      label: l10n.weeklyRange,
                      selected: isWeek,
                      onTap: () =>
                          viewModel.setChartRange(SymptomChartRange.week),
                    ),
                    _RangeToggleChip(
                      label: l10n.monthlyRange,
                      selected: !isWeek,
                      onTap: () =>
                          viewModel.setChartRange(SymptomChartRange.month),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 175,
            child: Row(
              children: [
                // Y-Axis Labels (5 down to 0)
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) {
                    final val = 5 - i;
                    return Text(
                      '$val',
                      style: Styles.text10GrayW500(context),
                    );
                  }),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomPaint(
                    size: const Size(double.infinity, 175),
                    painter: _SeverityAreaChartPainter(
                      points: points,
                      lineColor: primary,
                      gridColor: AppColors.subtleBorder(context),
                      surfaceColor: AppColors.surface(context),
                      dotColorResolver: (val) =>
                          SymptomSeverityStyle.color(val.round(), context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // X-Axis Labels
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: points.map((p) {
                final isSelectedDay =
                    isWeek && p.date == viewModel.selectedDate;
                return InkWell(
                  onTap: isWeek ? () => viewModel.selectDate(p.date) : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isSelectedDay
                          ? primary.withValues(alpha: 0.14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      p.label,
                      style: Styles.text10GrayW500(context).copyWith(
                        color: isSelectedDay
                            ? primary
                            : AppColors.textSecondary(context),
                        fontWeight:
                            isSelectedDay ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangeToggleChip({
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
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: getResponsiveFontSize(context, fontSize: 11),
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary(context),
          ),
        ),
      ),
    );
  }
}

class _ChartPoint {
  final DateTime date;
  final String label;
  final double? value;

  const _ChartPoint({
    required this.date,
    required this.label,
    required this.value,
  });
}

class _SeverityAreaChartPainter extends CustomPainter {
  final List<_ChartPoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color surfaceColor;
  final Color Function(double value) dotColorResolver;

  const _SeverityAreaChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.surfaceColor,
    required this.dotColorResolver,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const topPad = 8.0;
    const bottomPad = 8.0;
    final chartHeight = size.height - topPad - bottomPad;
    final chartWidth = size.width;

    // Draw 6 horizontal dashed gridlines (levels 0..5)
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (int i = 0; i <= 5; i++) {
      final y = topPad + (chartHeight / 5) * i;
      double startX = 0;
      while (startX < chartWidth) {
        canvas.drawLine(
          Offset(startX, y),
          Offset((startX + 4).clamp(0, chartWidth), y),
          gridPaint,
        );
        startX += 8;
      }
    }

    if (points.isEmpty) return;

    final stepX =
        points.length > 1 ? chartWidth / (points.length - 1) : chartWidth / 2;

    // Build offsets for points (unlogged days sit at 0 for smooth baseline, dots only drawn for logged days)
    final allOffsets = <Offset>[];
    final loggedEntries = <(Offset, double)>[];

    for (int i = 0; i < points.length; i++) {
      final x = points.length > 1 ? i * stepX : chartWidth / 2;
      final val = points[i].value ?? 0.0;
      final normalized = (val / 5.0).clamp(0.0, 1.0);
      final y = topPad + chartHeight * (1 - normalized);
      final offset = Offset(x, y);
      allOffsets.add(offset);
      if (points[i].value != null) {
        loggedEntries.add((offset, points[i].value!));
      }
    }

    if (loggedEntries.isEmpty) return;

    // Build smooth cubic Bezier path
    final linePath = Path()..moveTo(allOffsets.first.dx, allOffsets.first.dy);
    for (int i = 0; i < allOffsets.length - 1; i++) {
      final p0 = allOffsets[i];
      final p1 = allOffsets[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    // Fill area under curve
    final fillPath = Path.from(linePath)
      ..lineTo(allOffsets.last.dx, topPad + chartHeight)
      ..lineTo(allOffsets.first.dx, topPad + chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.28),
          lineColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, topPad, chartWidth, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    // Draw line
    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, strokePaint);

    // Draw color-coded dots for logged days
    for (final (offset, value) in loggedEntries) {
      final dotColor = dotColorResolver(value);
      canvas.drawCircle(
        offset,
        6,
        Paint()..color = surfaceColor,
      );
      canvas.drawCircle(
        offset,
        4.3,
        Paint()..color = dotColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SeverityAreaChartPainter oldDelegate) => true;
}
