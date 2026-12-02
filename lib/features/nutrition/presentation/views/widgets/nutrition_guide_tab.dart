import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';
import 'package:lupus_app/features/nutrition/presentation/view_models/nutrition_view_model.dart';

class NutritionGuideTab extends StatefulWidget {
  const NutritionGuideTab({super.key});

  @override
  State<NutritionGuideTab> createState() => _NutritionGuideTabState();
}

class _NutritionGuideTabState extends State<NutritionGuideTab> {
  bool _showAllowed = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final items = NutritionViewModel.instance.foodGuideItems
        .where((i) => i.isAllowed == _showAllowed)
        .toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showAllowed = true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: _showAllowed
                          ? AppColors.successColor
                          : AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.allowedLifestyleTab,
                      style: Styles.text12W500(context).copyWith(
                        color: _showAllowed
                            ? Colors.white
                            : AppColors.textPrimary(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showAllowed = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: !_showAllowed
                          ? AppColors.errorColor
                          : AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.avoidLifestyleTab,
                      style: Styles.text12W500(context).copyWith(
                        color: !_showAllowed
                            ? Colors.white
                            : AppColors.textPrimary(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...items.map((item) {
            final accent = item.isAllowed
                ? AppColors.successColor
                : AppColors.errorColor;
            final bg = item.isAllowed
                ? AppColors.successBg(context)
                : AppColors.errorBg(context);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: accent.withValues(alpha: isDark ? 0.35 : 0.22),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item.icon, color: accent, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title(isAr),
                          style: Styles.text14BlackW700(context),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.reason(isAr),
                          style: Styles.text12GrayW400(context)
                              .copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 6),
          const AwarenessDisclaimerBanner(),
        ],
      ),
    );
  }
}
