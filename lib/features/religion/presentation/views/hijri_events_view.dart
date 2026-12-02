import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';
import 'package:lupus_app/features/religion/data/models/religion_models.dart';
import 'package:lupus_app/features/religion/data/services/hijri_calendar_helper.dart';
import 'package:lupus_app/features/religion/presentation/view_models/religion_view_model.dart';

class HijriEventsView extends StatefulWidget {
  const HijriEventsView({super.key});

  @override
  State<HijriEventsView> createState() => _HijriEventsViewState();
}

class _HijriEventsViewState extends State<HijriEventsView> {
  late int _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = ReligionViewModel.instance.todayHijri.month;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = ReligionViewModel.instance;
    final todayHijri = vm.todayHijri;
    final todayEvent = vm.todayHighlightedEvent;
    final todayBenefit = vm.todayBenefit;
    final monthEvents = vm.eventsForMonth(_selectedMonth);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: l10n.hijriEventsTitle),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Deep Royal Hijri Date Banner (Inspired by Screenshot 5)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [Color(0xFF0E2346), Color(0xFF1E3A6D)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0E2346).withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Color(0xFFFDE68A),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              todayHijri.formatted(isAr),
                              style: Styles.text16WhiteW700(context),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.hijriBannerSub,
                              style: Styles.text12WhiteW400(context).copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Today's Highlighted Event
                Text(
                  l10n.todayHijriEventsTitle,
                  style: Styles.text16BlackW700(context),
                ),
                const SizedBox(height: 10),
                _HijriEventCard(event: todayEvent, isFeatured: true),

                const SizedBox(height: 16),

                // Daily Faith Benefit Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderCard(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dailyReligiousBenefitTitle,
                        style: Styles.text14BlackW700(context)
                            .copyWith(color: primary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isAr ? todayBenefit.ar : todayBenefit.en,
                        style: Styles.text13GrayW400(context).copyWith(
                          color: AppColors.textPrimary(context),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Browse All 12 Hijri Months
                Text(
                  l10n.thisMonthEventsTitle,
                  style: Styles.text16BlackW700(context),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 12,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final monthNum = index + 1;
                      final selected = _selectedMonth == monthNum;
                      final monthName = isAr
                          ? HijriDate.monthsAr[index]
                          : HijriDate.monthsEn[index];
                      return ChoiceChip(
                        label: Text(
                          monthName,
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedMonth = monthNum),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                ...monthEvents.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HijriEventCard(event: e, isFeatured: false),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HijriEventCard extends StatelessWidget {
  final HijriEventModel event;
  final bool isFeatured;

  const _HijriEventCard({
    required this.event,
    required this.isFeatured,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final monthName = isAr
        ? HijriDate.monthsAr[event.hijriMonth - 1]
        : HijriDate.monthsEn[event.hijriMonth - 1];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.subtleBorder(context),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningBg(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isFeatured) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.warningColor,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      isFeatured
                          ? l10n.hijriEventsTitle
                          : '${event.hijriDay} $monthName',
                      style: Styles.text10BlackW600(context).copyWith(
                        color: AppColors.warningText(context),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.softSurface(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  event.yearLabel(isAr),
                  style: Styles.text10BlackW600(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            event.title(isAr),
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 8),
          Text(
            event.desc(isAr),
            style: Styles.text13GrayW400(context).copyWith(
              color: AppColors.textPrimary(context).withValues(alpha: 0.88),
              height: 1.65,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.hijriNoteFooter,
                  style: Styles.text10GrayW500(context),
                ),
              ),
              IconButton(
                onPressed: () => AwarenessShareHelper.copyAndOfferSend(
                  context,
                  '${event.title(isAr)} (${event.yearLabel(isAr)})\n${event.desc(isAr)}',
                ),
                icon: Icon(
                  Icons.share_outlined,
                  size: 18,
                  color: AppColors.primary(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
