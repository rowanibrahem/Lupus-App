import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/family_portal/presentation/manager/family_portal_cubit.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';

class FamilyDashboardView extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const FamilyDashboardView({super.key, this.onNavigateTab});

  @override
  State<FamilyDashboardView> createState() => _FamilyDashboardViewState();
}

class _FamilyDashboardViewState extends State<FamilyDashboardView> {
  @override
  void initState() {
    super.initState();
    MedicationViewModel.instance.loadFromStorage();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    final quickMessages = [
      l10n.tr('فكّرتك بميعاد الدواء 💜', 'Gentle reminder for your dose 💜'),
      l10n.tr('إحنا معاك دايماً 🌸', 'We are always here for you 🌸'),
      l10n.tr('ارتاح شوية النهاردة ومتجهدش نفسك 🤍',
          'Take some rest today 🤍'),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      body: BlocBuilder<FamilyPortalCubit, FamilyPortalState>(
        builder: (context, familyState) {
          return AnimatedBuilder(
            animation: Listenable.merge([
              MedicationViewModel.instance,
              MedicalTestViewModel.instance,
            ]),
            builder: (context, _) {
              final todayDoses =
                  MedicationViewModel.instance.dosesForDate(DateTime.now());
              final takenCount = todayDoses
                  .where((d) => d.status == DoseStatus.taken)
                  .length;
              final overdueCount = todayDoses
                  .where((d) =>
                      d.status == DoseStatus.overdue ||
                      d.status == DoseStatus.missed)
                  .length;
              final adherencePercent = todayDoses.isEmpty
                  ? 100
                  : ((takenCount / todayDoses.length) * 100).round();
              final upcomingTests =
                  MedicalTestViewModel.instance.upcomingReminders.length;

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        MediaQuery.paddingOf(context).top + 16,
                        20,
                        24,
                      ),
                      decoration: Styles.primaryGradientDecoration,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                child: const Icon(
                                  Icons.family_restroom_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.tr(
                                        'أهلاً ${familyState.caregiverName}',
                                        'Welcome, ${familyState.caregiverName}',
                                      ),
                                      style: Styles.text16WhiteW700(context),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n.tr(
                                        'صلة القرابة: ${familyState.kinship} • متابعة ${familyState.linkedPatientName}',
                                        '${familyState.kinship} • Caring for ${familyState.linkedPatientName}',
                                      ),
                                      style: Styles.text12WhiteW400(context),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  overdueCount == 0
                                      ? Icons.verified_rounded
                                      : Icons.notifications_active_rounded,
                                  color: overdueCount == 0
                                      ? Colors.greenAccent
                                      : Colors.amberAccent,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    overdueCount == 0
                                        ? l10n.tr(
                                            'حالة اليوم مطمئنة — لا توجد جرعات متأخرة',
                                            'Looking good today — no overdue doses',
                                          )
                                        : l10n.tr(
                                            'يوجد $overdueCount جرعة متأخرة اليوم — يمكنك إرسال تذكير لطيف',
                                            '$overdueCount overdue dose(s) today — send a gentle reminder',
                                          ),
                                    style:
                                        Styles.text12WhiteW400(context).copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // 3 Live Patient Stats
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStatCard(
                                icon: Icons.check_circle_outline,
                                value: '$adherencePercent%',
                                label: l10n.tr('التزام اليوم', 'Adherence'),
                                color: AppColors.successColor,
                                onTap: () => widget.onNavigateTab?.call(1),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniStatCard(
                                icon: Icons.medication_outlined,
                                value: '$takenCount/${todayDoses.length}',
                                label: l10n.tr('جرعات اليوم', 'Today Doses'),
                                color: primary,
                                onTap: () => widget.onNavigateTab?.call(1),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniStatCard(
                                icon: Icons.science_outlined,
                                value: '$upcomingTests',
                                label: l10n.tr('تحاليل قادمة', 'Tests'),
                                color: AppColors.cyan,
                                onTap: () => widget.onNavigateTab?.call(1),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Quick Gentle Support / Encouragement Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(18),
                            border: isDark
                                ? Border.all(color: AppColors.indigoDark)
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.favorite_rounded, color: primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.tr(
                                      'أرسل رسالة تشجيع أو تذكير لطيف',
                                      'Send a Gentle Reminder or Support',
                                    ),
                                    style: Styles.text14BlackW700(context),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: quickMessages.map((msg) {
                                  return ActionChip(
                                    backgroundColor: AppColors.surface(context),
                                    label: Text(
                                      msg,
                                      style: Styles.text11PrimaryW600(context),
                                    ),
                                    onPressed: () {
                                      context
                                          .read<FamilyPortalCubit>()
                                          .sendEncouragementMessage(msg);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.tr(
                                              'تم إرسال رسالتك إلى ${familyState.linkedPatientName} 💜',
                                              'Message sent to ${familyState.linkedPatientName} 💜',
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Essential Services for Family (including Awareness!)
                        Text(
                          l10n.tr('خدمات سريعة لمساعدة المريض',
                              'Quick Services to Help Your Loved One'),
                          style: Styles.text16BlackW700(context),
                        ),
                        const SizedBox(height: 10),
                        _ServiceActionTile(
                          icon: Icons.menu_book_rounded,
                          color: primary,
                          title: l10n.tr('وعي — افهم الذئبة الحمراء',
                              'Awareness — Understand Lupus'),
                          subtitle: l10n.tr(
                            'اقرأ عن المرض والأعراض والأدوية لتدعم قريبك بوعي',
                            'Read about lupus, symptoms & treatments to support wisely',
                          ),
                          onTap: () => Navigator.of(context)
                              .pushNamed(Routes.awareness),
                        ),
                        const SizedBox(height: 10),
                        _ServiceActionTile(
                          icon: Icons.local_pharmacy_outlined,
                          color: AppColors.cyan,
                          title: l10n.tr('الصيدليات القريبة وتوافر الأدوية',
                              'Nearby Pharmacies & Medicine Stock'),
                          subtitle: l10n.tr(
                            'ابحث عن الدواء واحجزه أو أرسل الروشتة للصيدلية',
                            'Search medications, reserve or send prescriptions',
                          ),
                          onTap: () => Navigator.of(context)
                              .pushNamed(Routes.pharmacies),
                        ),
                        const SizedBox(height: 10),
                        _ServiceActionTile(
                          icon: Icons.medical_services_outlined,
                          color: AppColors.successColor,
                          title: l10n.tr(
                              'حجز طبيب متخصص', 'Book a Specialist Doctor'),
                          subtitle: l10n.tr(
                            'احجز موعد عيادة أو أونلاين لمتابعة الحالة',
                            'Book a clinic or online consultation',
                          ),
                          onTap: () =>
                              Navigator.of(context).pushNamed(Routes.doctors),
                        ),
                      ]),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _MiniStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: Styles.text16BlackW700(context).copyWith(color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Styles.text10BlackW500(context),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ServiceActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Styles.text11GrayW500(context)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
