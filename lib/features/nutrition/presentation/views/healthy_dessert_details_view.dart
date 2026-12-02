import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';
import 'package:lupus_app/features/nutrition/data/models/nutrition_models.dart';

class HealthyDessertDetailsView extends StatelessWidget {
  final HealthyDessertModel recipe;

  const HealthyDessertDetailsView({
    super.key,
    required this.recipe,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.recipeDetailsTitle,
        actions: [
          IconButton(
            onPressed: () {
              final text =
                  '🍰 ${recipe.title(isAr)}\n\n${l10n.ingredientsTitle}:\n${recipe.ingredients(isAr).map((e) => '• $e').join('\n')}\n\n${l10n.stepsTitle}:\n${recipe.steps(isAr).asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}';
              AwarenessShareHelper.copyAndOfferSend(context, text);
            },
            icon: Icon(
              Icons.share_outlined,
              color: AppColors.textPrimary(context),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [
                        recipe.accentColor
                            .withValues(alpha: isDark ? 0.35 : 0.16),
                        recipe.accentColor
                            .withValues(alpha: isDark ? 0.12 : 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: recipe.accentColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(recipe.icon, color: recipe.accentColor, size: 36),
                      const SizedBox(height: 10),
                      Text(
                        recipe.title(isAr),
                        style: Styles.text16BlackW700(context),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recipe.subtitle(isAr),
                        style: Styles.text12GrayW400(context),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '⏱ ${l10n.prepMinutesLabel(recipe.prepMinutes)}  •  ${recipe.calories(isAr)}',
                        style: Styles.text11PrimaryW600(context)
                            .copyWith(color: recipe.accentColor),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Ingredients
                Container(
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
                      Text(
                        l10n.ingredientsTitle,
                        style: Styles.text14BlackW700(context),
                      ),
                      const SizedBox(height: 10),
                      ...recipe.ingredients(isAr).map(
                            (ing) => Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 16,
                                    color: recipe.accentColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      ing,
                                      style: Styles.text13GrayW400(context)
                                          .copyWith(
                                        color: AppColors.textPrimary(context),
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Steps
                Container(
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
                      Text(
                        l10n.stepsTitle,
                        style: Styles.text14BlackW700(context),
                      ),
                      const SizedBox(height: 10),
                      ...recipe.steps(isAr).asMap().entries.map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: recipe.accentColor,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${entry.key + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      entry.value,
                                      style: Styles.text13GrayW400(context)
                                          .copyWith(
                                        color: AppColors.textPrimary(context),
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
                ),

                const SizedBox(height: 14),

                // Lupus Benefit
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderCard(context),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.whyGoodForLupusTitle,
                        style: Styles.text14BlackW700(context),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        recipe.benefit(isAr),
                        style: Styles.text12GrayW400(context).copyWith(
                          color: AppColors.textPrimary(context),
                          height: 1.55,
                        ),
                      ),
                    ],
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
