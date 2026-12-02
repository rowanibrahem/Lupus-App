import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/view_models/awareness_view_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessSymptomDetailsView extends StatelessWidget {
  final String symptomId;

  const AwarenessSymptomDetailsView({
    super.key,
    required this.symptomId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final symptom = AwarenessViewModel.instance.getSymptomById(symptomId);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: symptom?.title(isAr) ?? l10n.awarenessSymptomDetailsTitle,
        actions: symptom == null
            ? null
            : [
                IconButton(
                  onPressed: () => AwarenessShareHelper.copyAndOfferSend(
                    context,
                    '${symptom.title(isAr)}\n${symptom.details(isAr)}\n(${symptom.sourceName})',
                  ),
                  icon: Icon(
                    Icons.share_outlined,
                    color: AppColors.textPrimary(context),
                  ),
                ),
              ],
      ),
      body: symptom == null
          ? Center(child: Text(l10n.noArticlesFound))
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? const [Color(0xFF0E1E32), Color(0xFF131936)]
                      : const [Color(0xFFFDFBFF), Color(0xFFF4EEFF)],
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Accent Header Banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: AlignmentDirectional.topStart,
                              end: AlignmentDirectional.bottomEnd,
                              colors: [
                                symptom.accentColor
                                    .withValues(alpha: isDark ? 0.35 : 0.16),
                                symptom.accentColor
                                    .withValues(alpha: isDark ? 0.15 : 0.06),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: symptom.accentColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: symptom.accentColor
                                      .withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  symptom.icon,
                                  color: symptom.accentColor,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                symptom.title(isAr),
                                style: Styles.text16BlackW700(context),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                symptom.details(isAr),
                                style: Styles.text13GrayW400(context).copyWith(
                                  color: AppColors.textPrimary(context)
                                      .withValues(alpha: 0.9),
                                  height: 1.65,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Causes & Related Factors
                        _BulletSectionCard(
                          title: l10n.symptomCausesTitle,
                          icon: Icons.bolt_rounded,
                          accent: symptom.accentColor,
                          items: symptom.causes(isAr),
                        ),

                        const SizedBox(height: 14),

                        // Precautions & Daily Care
                        _BulletSectionCard(
                          title: l10n.symptomPrecautionsTitle,
                          icon: Icons.shield_outlined,
                          accent: AppColors.successColor,
                          items: symptom.precautions(isAr),
                        ),

                        const SizedBox(height: 14),

                        // When to See a Doctor Alert Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: AppColors.errorBg(context),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color:
                                  AppColors.errorColor.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.medical_information_outlined,
                                color: AppColors.errorColor,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.whenToSeeDoctorTitle,
                                      style: Styles.text14BlackW700(context)
                                          .copyWith(
                                        color: AppColors.errorColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      symptom.whenToSeeDoctor(isAr),
                                      style: Styles.text12GrayW400(context)
                                          .copyWith(
                                        color: AppColors.textPrimary(context),
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Source Citation
                        Text(
                          l10n.sourceLabel(symptom.sourceName),
                          style: Styles.text11GrayW500(context),
                        ),
                        const SizedBox(height: 12),
                        const AwarenessDisclaimerBanner(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _BulletSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final List<String> items;

  const _BulletSectionCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.subtleBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Styles.text14BlackW700(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: Styles.text13GrayW400(context).copyWith(
                        color: AppColors.textPrimary(context)
                            .withValues(alpha: 0.9),
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
