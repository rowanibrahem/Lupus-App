import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/view_models/awareness_view_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessDiagnosisLivingTab extends StatefulWidget {
  const AwarenessDiagnosisLivingTab({super.key});

  @override
  State<AwarenessDiagnosisLivingTab> createState() =>
      _AwarenessDiagnosisLivingTabState();
}

class _AwarenessDiagnosisLivingTabState
    extends State<AwarenessDiagnosisLivingTab> {
  bool _showRecommended = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = AwarenessViewModel.instance;

    final filteredRules = vm.lifestyleRules
        .where((r) => r.isRecommended == _showRecommended)
        .toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 0. Visual Daily Living Guidelines Cards (soft themed corner artwork)
          Text(
            l10n.livingOverviewCardsTitle,
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 10),
          _LivingArtworkCard(
            title: isAr ? 'نمط الحياة' : 'Healthy Lifestyle',
            bullets: isAr
                ? const [
                    'نامي كويس ونامي بدري — قلة النوم بتزود الالتهاب.',
                    'اختاري أكل صحي فيه خضار، فواكه، وأسماك غنية بالأوميجا 3.',
                    'ابعدي عن الأكل المالح والمصنّع بقدر الإمكان.',
                  ]
                : const [
                    'Sleep early & get 7–9 hours — poor sleep increases inflammation.',
                    'Choose vegetables, fruits, and omega-3 rich fish.',
                    'Limit salty and heavily processed foods.',
                  ],
            watermarkIcon: Icons.park_rounded,
            watermarkColor: const Color(0xFF16A34A),
            alignment: AlignmentDirectional.bottomEnd,
          ),
          const SizedBox(height: 12),
          _LivingArtworkCard(
            title: isAr ? 'الصحة النفسية' : 'Mental Well-being',
            bullets: isAr
                ? const [
                    'التوتر بيأثر على المناعة، خدي وقت ترتاحي وتتنفسي.',
                    'جرّبي التأمل أو تمارين التنفس الهادئ يوميًا.',
                    'اتكلمي مع شخص تثقي فيه أو استشارة نفسية وقت الحاجة.',
                    'افتكري دايمًا إن المرض مش بيحددك… إنتي أقوى منه 💜',
                  ]
                : const [
                    'Stress affects immunity — pause, rest, and breathe.',
                    'Try gentle meditation or slow breathing exercises.',
                    'Talk to someone you trust or seek support when needed.',
                    'Remember: lupus does not define you — you are stronger 💜',
                  ],
            watermarkIcon: Icons.auto_awesome_rounded,
            watermarkColor: const Color(0xFF8B5CF6),
            alignment: AlignmentDirectional.topEnd,
          ),
          const SizedBox(height: 12),
          _LivingArtworkCard(
            title: isAr ? 'التعامل مع الشمس' : 'Sun Protection',
            bullets: isAr
                ? const [
                    'التعرض المباشر للشمس ممكن يسبب التهابات أو طفح جلدي.',
                    'استخدمي واقي شمس بدرجة حماية عالية (+SPF 50).',
                    'البسي قبعة ونظارة شمس عند الخروج.',
                    'اختاري أماكن مظللة في أوقات الذروة (10 ص – 4 م).',
                  ]
                : const [
                    'Direct sunlight can trigger rashes or flares.',
                    'Wear broad-spectrum SPF 50+ sunscreen daily.',
                    'Use a wide-brimmed hat and sunglasses outdoors.',
                    'Stay in shade during peak sun hours (10 AM – 4 PM).',
                  ],
            watermarkIcon: Icons.wb_sunny_rounded,
            watermarkColor: const Color(0xFFF59E0B),
            alignment: AlignmentDirectional.topEnd,
          ),
          const SizedBox(height: 12),
          _LivingArtworkCard(
            title: isAr ? 'الأدوية والمتابعة' : 'Medications & Follow-up',
            bullets: isAr
                ? const [
                    'خدي أدويتك بانتظام حتى لو حسيتي بتحسن.',
                    'تابعي مع الطبيب والتحاليل بشكل دوري.',
                    'سجّلي أعراضك اليومية علشان تعرفي التغيرات بدري.',
                  ]
                : const [
                    'Take medications consistently even when feeling well.',
                    'Keep up with routine rheumatologist visits and labs.',
                    'Log daily symptoms to spot flare patterns early.',
                  ],
            watermarkIcon: Icons.volunteer_activism_rounded,
            watermarkColor: const Color(0xFF7C3AED),
            alignment: AlignmentDirectional.bottomEnd,
          ),

          const SizedBox(height: 20),

          // 1. Lifestyle Do's & Don'ts
          Text(
            l10n.lifestyleTitle,
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _LifestyleSwitchChip(
                  label: l10n.allowedLifestyleTab,
                  selected: _showRecommended,
                  activeColor: AppColors.successColor,
                  onTap: () => setState(() => _showRecommended = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _LifestyleSwitchChip(
                  label: l10n.avoidLifestyleTab,
                  selected: !_showRecommended,
                  activeColor: AppColors.errorColor,
                  onTap: () => setState(() => _showRecommended = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...filteredRules.map((rule) {
            final accent = rule.isRecommended
                ? AppColors.successColor
                : AppColors.errorColor;
            final bg = rule.isRecommended
                ? AppColors.successBg(context)
                : AppColors.errorBg(context);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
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
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(rule.icon, color: accent, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rule.title(isAr),
                          style: Styles.text14BlackW700(context),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          rule.desc(isAr),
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

          const SizedBox(height: 16),

          // 2. Diagnosis & Lab Tests Guide
          Text(
            l10n.diagnosisMethodsTitle,
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 10),
          ...vm.diagnosticTests.map((test) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.subtleBorder(context)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      test.name,
                      style: Styles.text10BlackW600(context).copyWith(
                        color: primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          test.title(isAr),
                          style: Styles.text12BlackW700(context),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          test.desc(isAr),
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

          const SizedBox(height: 16),

          // 3. Common Meds Guide
          Text(
            l10n.commonMedsGuideTitle,
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 10),
          ...vm.commonMeds.map((med) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: med.accentColor.withValues(alpha: isDark ? 0.3 : 0.2),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: med.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.medication_rounded,
                      color: med.accentColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          med.name(isAr),
                          style: Styles.text14BlackW700(context),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          med.role(isAr),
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

          const SizedBox(height: 16),

          // 4. Pregnancy & Family Life Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: isDark
                    ? const [Color(0xFF3A1A36), Color(0xFF231D4B)]
                    : const [Color(0xFFFDF2F8), Color(0xFFF3E8FF)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFDB2777).withValues(alpha: 0.28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.family_restroom_rounded,
                      color: Color(0xFFDB2777),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.pregnancyFamilyTitle,
                        style: Styles.text14BlackW700(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.pregnancyFamilyBody,
                  style: Styles.text12GrayW400(context).copyWith(
                    color: AppColors.textPrimary(context).withValues(alpha: 0.9),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.sourceLabel('NHS & American College of Rheumatology'),
                  style: Styles.text10GrayW500(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          const AwarenessDisclaimerBanner(),
        ],
      ),
    );
  }
}

class _LifestyleSwitchChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _LifestyleSwitchChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? activeColor
              : AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? activeColor : AppColors.subtleBorder(context),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Styles.text12W500(context).copyWith(
            color: selected ? Colors.white : AppColors.textPrimary(context),
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _LivingArtworkCard extends StatelessWidget {
  final String title;
  final List<String> bullets;
  final IconData watermarkIcon;
  final Color watermarkColor;
  final AlignmentGeometry alignment;

  const _LivingArtworkCard({
    required this.title,
    required this.bullets,
    required this.watermarkIcon,
    required this.watermarkColor,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.deepBlue : const Color(0xFFF8F4FF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: watermarkColor.withValues(alpha: isDark ? 0.3 : 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : watermarkColor)
                .withValues(alpha: isDark ? 0.22 : 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Stack(
          children: [
            // Soft radial glow + gentle low-opacity watermark so text stays crisp
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: alignment,
                  child: Transform.translate(
                    offset: const Offset(0, 8),
                    child: Container(
                      width: 118,
                      height: 118,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            watermarkColor.withValues(
                              alpha: isDark ? 0.22 : 0.16,
                            ),
                            watermarkColor.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        watermarkIcon,
                        size: 64,
                        color: watermarkColor.withValues(
                          alpha: isDark ? 0.18 : 0.15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: watermarkColor.withValues(
                            alpha: isDark ? 0.22 : 0.14,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          watermarkIcon,
                          size: 18,
                          color: watermarkColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: Styles.text14BlackW700(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...bullets.map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(top: 8),
                            decoration: BoxDecoration(
                              color: watermarkColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              b,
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
            ),
          ],
        ),
      ),
    );
  }
}
