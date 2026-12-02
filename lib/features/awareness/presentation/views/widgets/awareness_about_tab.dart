import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/view_models/awareness_view_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessAboutTab extends StatelessWidget {
  const AwarenessAboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = AwarenessViewModel.instance;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // What is Lupus Card (with Share to Friend button)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: isDark
                    ? const [Color(0xFF231D4B), Color(0xFF181C39)]
                    : const [Color(0xFFFFFFFF), Color(0xFFF5F0FF)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: primary.withValues(alpha: isDark ? 0.3 : 0.16),
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? Colors.black : primary)
                      .withValues(alpha: isDark ? 0.24 : 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.favorite_rounded, color: primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.whatIsLupusTitle,
                        style: Styles.text16BlackW700(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.whatIsLupusSummary,
                  style: Styles.text13GrayW400(context).copyWith(
                    color: AppColors.textPrimary(context).withValues(alpha: 0.9),
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.sourceLabel('Lupus Foundation & NIH'),
                        style: Styles.text10GrayW500(context),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => AwarenessShareHelper.copyAndOfferSend(
                        context,
                        '${l10n.whatIsLupusTitle}\n${l10n.whatIsLupusSummary}',
                      ),
                      icon: const Icon(Icons.share_outlined, size: 15),
                      label: Text(l10n.sendToFriendBtn),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        textStyle: Styles.text11PrimaryW600(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Types of Lupus
          Text(
            l10n.lupusTypesTitle,
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 10),
          ...vm.lupusTypes.map((type) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: type.accentColor.withValues(alpha: isDark ? 0.3 : 0.18),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: type.accentColor.withValues(
                        alpha: isDark ? 0.22 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(type.icon, color: type.accentColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type.title(isAr),
                          style: Styles.text14BlackW700(context),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          type.desc(isAr),
                          style: Styles.text12GrayW400(context).copyWith(
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 14),

          // Common Symptoms (Interactive Grid -> Symptom Details View)
          Text(
            l10n.commonSymptomsTitle,
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 640 ? 3 : 2;
              return GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: vm.symptoms.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 148,
                ),
                itemBuilder: (context, index) {
                  final s = vm.symptoms[index];
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pushNamed(
                        Routes.awarenessSymptomDetails,
                        arguments: s.id,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      child: Ink(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: s.accentColor.withValues(
                              alpha: isDark ? 0.3 : 0.18,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (isDark ? Colors.black : s.accentColor)
                                  .withValues(alpha: isDark ? 0.2 : 0.07),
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
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: s.accentColor.withValues(
                                      alpha: isDark ? 0.22 : 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    s.icon,
                                    color: s.accentColor,
                                    size: 21,
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 13,
                                  color: s.accentColor,
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              s.title(isAr),
                              style: Styles.text12BlackW700(context),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              s.shortDesc(isAr),
                              style: Styles.text10GrayW500(context).copyWith(
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),

          const SizedBox(height: 20),

          // Causes & Flare Triggers
          Text(
            l10n.causesAndTriggersTitle,
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 10),
          ...vm.triggers.map((t) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.subtleBorder(context)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: t.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(t.icon, color: t.accentColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.title(isAr),
                          style: Styles.text12BlackW700(context),
                        ),
                        Text(
                          t.desc(isAr),
                          style: Styles.text11GrayW500(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 8),
          const AwarenessDisclaimerBanner(),
        ],
      ),
    );
  }
}
