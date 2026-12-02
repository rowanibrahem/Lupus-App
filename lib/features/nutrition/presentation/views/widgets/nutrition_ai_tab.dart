import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';
import 'package:lupus_app/features/nutrition/data/models/nutrition_models.dart';
import 'package:lupus_app/features/nutrition/presentation/view_models/nutrition_view_model.dart';

class NutritionAiTab extends StatefulWidget {
  const NutritionAiTab({super.key});

  @override
  State<NutritionAiTab> createState() => _NutritionAiTabState();
}

class _NutritionAiTabState extends State<NutritionAiTab> {
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _condLabel(AppLocalizations l10n, NutritionCondition cond) {
    switch (cond) {
      case NutritionCondition.steroids:
        return l10n.condSteroids;
      case NutritionCondition.hypertension:
        return l10n.condHypertension;
      case NutritionCondition.diabetes:
        return l10n.condDiabetes;
      case NutritionCondition.kidney:
        return l10n.condKidney;
      case NutritionCondition.anemia:
        return l10n.condAnemia;
      case NutritionCondition.lactoseFree:
        return l10n.condLactoseFree;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = NutritionViewModel.instance;

    final quickPrompts = [
      l10n.quickPromptSweets,
      l10n.quickPromptSteroids,
      l10n.quickPromptEnergy,
    ];

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final plan = vm.currentPlan;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Condition Chips Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.subtleBorder(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.selectConditionsTitle,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: NutritionCondition.values.map((cond) {
                        final selected = vm.selectedConditions.contains(cond);
                        return FilterChip(
                          label: Text(
                            _condLabel(l10n, cond),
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
                          selectedColor: const Color(0xFF059669),
                          backgroundColor: isDark
                              ? AppColors.navyBlue
                              : AppColors.lavenderCard(context),
                          side: BorderSide(
                            color: selected
                                ? const Color(0xFF059669)
                                : AppColors.subtleBorder(context),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onSelected: (_) => vm.toggleCondition(cond),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.nutritionInputLabel,
                      style: Styles.text12BlackW700(context),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: Styles.textStyle14(context).copyWith(
                        color: AppColors.textPrimary(context),
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.nutritionInputHint,
                        filled: true,
                        fillColor: isDark
                            ? AppColors.navyBlue
                            : AppColors.lavenderCard(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: quickPrompts.map((p) {
                        return ActionChip(
                          label: Text(
                            p,
                            style: Styles.text10BlackW600(context)
                                .copyWith(color: primary),
                          ),
                          backgroundColor:
                              primary.withValues(alpha: isDark ? 0.2 : 0.09),
                          side: BorderSide(
                            color: primary.withValues(alpha: 0.25),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          onPressed: () {
                            _notesController.text = p;
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: vm.isGenerating
                            ? null
                            : () => vm.generatePlan(
                                  userNotes: _notesController.text,
                                  isArabic: l10n.isArabic,
                                ),
                        icon: vm.isGenerating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.auto_awesome_rounded, size: 19),
                        label: Text(
                          vm.isGenerating
                              ? l10n.generatingPlanLabel
                              : l10n.generatePlanBtn,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Generated Plan Output
              if (plan != null) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: isDark
                          ? const [Color(0xFF14352A), Color(0xFF181C39)]
                          : const [Color(0xFFECFDF5), Color(0xFFF5F0FF)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFF059669).withValues(alpha: 0.35),
                    ),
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
                              color: const Color(0xFF059669),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              plan.generatedByAi
                                  ? l10n.aiPoweredBadge
                                  : l10n.smartGuideBadge,
                              style: Styles.text10BlackW600(context)
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                AwarenessShareHelper.copyAndOfferSend(
                              context,
                              plan.toShareableText(),
                            ),
                            icon: Icon(
                              Icons.share_outlined,
                              color: primary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        plan.summary,
                        style: Styles.text13GrayW400(context).copyWith(
                          color: AppColors.textPrimary(context),
                          fontWeight: FontWeight.w600,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                _PlanBulletsCard(
                  title: l10n.allowedFoodsTitle,
                  accent: AppColors.successColor,
                  items: plan.allowedFoods,
                ),
                const SizedBox(height: 12),
                _PlanBulletsCard(
                  title: l10n.avoidFoodsTitle,
                  accent: AppColors.errorColor,
                  items: plan.avoidFoods,
                ),
                const SizedBox(height: 12),

                // Daily Meals Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.subtleBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dailyMealsTitle,
                        style: Styles.text14BlackW700(context),
                      ),
                      const SizedBox(height: 10),
                      ...plan.dailyMeals.map(
                        (m) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.mealTitle,
                                style: Styles.text12BlackW700(context)
                                    .copyWith(color: primary),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                m.mealDesc,
                                style: Styles.text12GrayW400(context).copyWith(
                                  color: AppColors.textPrimary(context)
                                      .withValues(alpha: 0.9),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                _PlanBulletsCard(
                  title: l10n.sweetSwapsTitle,
                  accent: const Color(0xFFDB2777),
                  items: plan.healthySweetSwaps,
                ),

                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.warningColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.nutritionNoteTitle,
                        style: Styles.text12BlackW700(context).copyWith(
                          color: AppColors.warningText(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.medicalNote,
                        style: Styles.text12GrayW400(context).copyWith(
                          color: AppColors.warningText(context),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 14),
              const AwarenessDisclaimerBanner(),
            ],
          ),
        );
      },
    );
  }
}

class _PlanBulletsCard extends StatelessWidget {
  final String title;
  final Color accent;
  final List<String> items;

  const _PlanBulletsCard({
    required this.title,
    required this.accent,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.35 : 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Styles.text14BlackW700(context)),
          const SizedBox(height: 10),
          ...items.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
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
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      text,
                      style: Styles.text12GrayW400(context).copyWith(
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
