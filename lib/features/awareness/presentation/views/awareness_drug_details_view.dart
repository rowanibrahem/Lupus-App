import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/data/models/drug_info_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessDrugDetailsView extends StatelessWidget {
  final DrugInfoModel drug;

  const AwarenessDrugDetailsView({
    super.key,
    required this.drug,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.drugDetailsTitle,
        actions: [
          IconButton(
            onPressed: () => AwarenessShareHelper.copyAndOfferSend(
              context,
              '${drug.name(isAr)} (${drug.scientificName})\n\n${drug.role(isAr)}\n(${drug.sourceName})',
            ),
            icon: Icon(
              Icons.share_outlined,
              color: AppColors.textPrimary(context),
            ),
          ),
        ],
      ),
      body: Container(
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
                  // Header Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [
                          drug.accentColor
                              .withValues(alpha: isDark ? 0.36 : 0.16),
                          drug.accentColor
                              .withValues(alpha: isDark ? 0.14 : 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: drug.accentColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: drug.accentColor.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                drug.isFromOpenFda
                                    ? Icons.public_rounded
                                    : Icons.medication_rounded,
                                color: drug.accentColor,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    drug.name(isAr),
                                    style: Styles.text16BlackW700(context),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    drug.scientificName,
                                    style: Styles.text12GrayW400(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.drugRoleTitle,
                          style: Styles.text12BlackW700(context).copyWith(
                            color: drug.accentColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          drug.role(isAr),
                          style: Styles.text13GrayW400(context).copyWith(
                            color: AppColors.textPrimary(context)
                                .withValues(alpha: 0.92),
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Precautions & Warnings Card
                  _DrugBulletsCard(
                    title: l10n.drugPrecautionsTitle,
                    icon: Icons.warning_amber_rounded,
                    accent: AppColors.warningColor,
                    items: drug.precautions(isAr),
                  ),

                  const SizedBox(height: 14),

                  // Possible Side Effects Card
                  _DrugBulletsCard(
                    title: l10n.drugSideEffectsTitle,
                    icon: Icons.health_and_safety_outlined,
                    accent: AppColors.errorColor,
                    items: drug.sideEffects(isAr),
                  ),

                  const SizedBox(height: 14),

                  // How to Take Card
                  _DrugTextCard(
                    title: l10n.drugHowToTakeTitle,
                    icon: Icons.schedule_rounded,
                    accent: AppColors.primary(context),
                    body: drug.howToTake(isAr),
                  ),

                  const SizedBox(height: 14),

                  // Pregnancy & Breastfeeding Card
                  _DrugTextCard(
                    title: l10n.drugPregnancyTitle,
                    icon: Icons.family_restroom_rounded,
                    accent: const Color(0xFFDB2777),
                    body: drug.pregnancyInfo(isAr),
                  ),

                  const SizedBox(height: 14),

                  Text(
                    l10n.sourceLabel(drug.sourceName),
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

class _DrugBulletsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final List<String> items;

  const _DrugBulletsCard({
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
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.32 : 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: Styles.text14BlackW700(context)),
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

class _DrugTextCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final String body;

  const _DrugTextCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.body,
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
                child: Text(title, style: Styles.text14BlackW700(context)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: Styles.text13GrayW400(context).copyWith(
              color: AppColors.textPrimary(context).withValues(alpha: 0.9),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
