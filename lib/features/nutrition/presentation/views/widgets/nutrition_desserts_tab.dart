import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/nutrition/presentation/view_models/nutrition_view_model.dart';

class NutritionDessertsTab extends StatelessWidget {
  const NutritionDessertsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final desserts = NutritionViewModel.instance.healthyDesserts;

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: desserts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final recipe = desserts[index];
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).pushNamed(
              Routes.healthyDessertDetails,
              arguments: recipe,
            ),
            borderRadius: BorderRadius.circular(22),
            child: Ink(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: recipe.accentColor.withValues(
                    alpha: isDark ? 0.35 : 0.2,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : recipe.accentColor)
                        .withValues(alpha: isDark ? 0.22 : 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: recipe.accentColor.withValues(
                            alpha: isDark ? 0.22 : 0.14,
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          recipe.icon,
                          color: recipe.accentColor,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recipe.title(isAr),
                              style: Styles.text14BlackW700(context),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              recipe.subtitle(isAr),
                              style: Styles.text12GrayW400(context),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: recipe.accentColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softSurface(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '⏱ ${l10n.prepMinutesLabel(recipe.prepMinutes)} • ${recipe.calories(isAr)}',
                          style: Styles.text10BlackW600(context),
                        ),
                      ),
                      ...recipe.suitableTags(isAr).map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: recipe.accentColor.withValues(
                                  alpha: isDark ? 0.22 : 0.1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                tag,
                                style: Styles.text10BlackW600(context).copyWith(
                                  color: recipe.accentColor,
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
