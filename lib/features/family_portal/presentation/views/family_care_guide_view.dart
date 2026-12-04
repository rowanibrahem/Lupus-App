import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/views/awareness_view.dart';

class FamilyCareGuideView extends StatelessWidget {
  const FamilyCareGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    final awarenessTopics = [
      (
        icon: Icons.info_outline_rounded,
        label: l10n.tr('عن الذئبة', 'About Lupus'),
        tab: 0,
      ),
      (
        icon: Icons.favorite_outline_rounded,
        label: l10n.tr('التشخيص والتعايش', 'Living with Lupus'),
        tab: 1,
      ),
      (
        icon: Icons.medication_outlined,
        label: l10n.tr('الأدوية', 'Medications'),
        tab: 2,
      ),
      (
        icon: Icons.article_outlined,
        label: l10n.tr('مقالات', 'Articles'),
        tab: 3,
      ),
      (
        icon: Icons.fact_check_outlined,
        label: l10n.tr('خرافات وحقائق', 'Myths & Facts'),
        tab: 4,
      ),
      (
        icon: Icons.auto_awesome_outlined,
        label: l10n.tr('رسائل دعم', 'Messages'),
        tab: 5,
      ),
    ];

    final emergencySigns = [
      l10n.tr(
        'ارتفاع حرارة مستمر غير مبرر فوق 38.5°',
        'Persistent unexplained fever above 38.5°C',
      ),
      l10n.tr(
        'ألم في الصدر أو ضيق تنفس مفاجئ',
        'Chest pain or sudden shortness of breath',
      ),
      l10n.tr(
        'تورم مفاجئ في القدمين أو الوجه أو تغير لون البول',
        'Sudden swelling in feet/face or dark urine',
      ),
      l10n.tr(
        'صداع شديد غير معتاد أو تشوش في الرؤية',
        'Severe unusual headache or blurred vision',
      ),
    ];

    final sayTips = [
      l10n.tr('أنا جنبك ومقدر تعبك، ارتاح وأنا هساعدك.',
          'I am here with you — rest and let me help.'),
      l10n.tr('تعالى نرتب مواعيد الدواء والكشف سوا.',
          "Let's organize your meds and visits together."),
      l10n.tr('إرهاقك حقيقي ومش كسل، خُد وقتك.',
          'Your fatigue is real, not laziness — take your time.'),
    ];

    final avoidTips = [
      l10n.tr('تجنب قول: "إنت شكلك كويس ومفيكش حاجة!"',
          'Avoid saying: "You look fine, nothing is wrong!"'),
      l10n.tr('لا تضغط عليه في الخروج وقت الشمس القوية.',
          'Do not pressure them to go out in harsh sunlight.'),
      l10n.tr('لا توقف أي دواء من غير استشارة الطبيب.',
          'Never stop any medication without consulting the doctor.'),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('وعي ودليل رعاية المريض', 'Awareness & Care Guide')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          // Full Awareness Section Card (Same as Patient's وعي!)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lavenderCard(context),
              borderRadius: BorderRadius.circular(18),
              border: isDark
                  ? Border.all(color: AppColors.indigoDark)
                  : Border.all(color: primary.withValues(alpha: 0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.menu_book_rounded, color: primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tr('قسم وعي — افهم الذئبة الحمراء',
                                'Awareness — Understand Lupus'),
                            style: Styles.text14BlackW700(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.tr(
                              'نفس محتوى الوعي الطبي الكامل عشان تفهم المرض وتعرف تدعم ابنك أو قريبك صح',
                              'Full medical awareness content so you understand lupus and support wisely',
                            ),
                            style: Styles.text11GrayW500(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: awarenessTopics.map((topic) {
                    return ActionChip(
                      avatar: Icon(topic.icon, size: 16, color: primary),
                      backgroundColor: AppColors.surface(context),
                      label: Text(
                        topic.label,
                        style: Styles.text11PrimaryW600(context),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AwarenessView(initialTabIndex: topic.tab),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(Routes.awareness),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(l10n.tr(
                        'فتح قسم وعي بالكامل', 'Open Full Awareness Section')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Flare-up Emergency Guide
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.errorBg(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.errorColor.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emergency_outlined,
                        color: AppColors.errorColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.tr('علامات تستدعي التواصل مع الطبيب فوراً',
                            'When to Contact the Doctor Immediately'),
                        style: Styles.text14BlackW700(context).copyWith(
                          color: AppColors.errorColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...emergencySigns.map(
                  (sign) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ',
                            style: TextStyle(
                              color: AppColors.errorColor,
                              fontWeight: FontWeight.w700,
                            )),
                        Expanded(
                          child: Text(sign, style: Styles.text12W500(context)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(Routes.doctors),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.errorColor,
                        ),
                        icon: const Icon(Icons.medical_services_outlined,
                            size: 16),
                        label: Text(l10n.tr('الأطباء', 'Doctors'),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(Routes.pharmacies),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.errorColor,
                          side: const BorderSide(color: AppColors.errorColor),
                        ),
                        icon: const Icon(Icons.local_pharmacy_outlined,
                            size: 16),
                        label: Text(l10n.tr('الصيدليات', 'Pharmacies'),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Emotional Support Tips (Say vs Avoid)
          Text(
            l10n.tr('كيف تدعم قريبك نفسياً؟', 'How to Support Emotionally'),
            style: Styles.text16BlackW700(context),
          ),
          const SizedBox(height: 10),
          _TipBox(
            title: l10n.tr('كلمات تفرق معاه للأفضل 💜', 'Helpful Words 💜'),
            tips: sayTips,
            accentColor: AppColors.successColor,
            bgColor: AppColors.successBg(context),
          ),
          const SizedBox(height: 10),
          _TipBox(
            title: l10n.tr('حاجات يُفضّل تجنبها', 'Things to Avoid'),
            tips: avoidTips,
            accentColor: AppColors.warningColor,
            bgColor: AppColors.warningBg(context),
          ),
        ],
      ),
    );
  }
}

class _TipBox extends StatelessWidget {
  final String title;
  final List<String> tips;
  final Color accentColor;
  final Color bgColor;

  const _TipBox({
    required this.title,
    required this.tips,
    required this.accentColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Styles.text14BlackW700(context).copyWith(color: accentColor),
          ),
          const SizedBox(height: 8),
          ...tips.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text('• $t', style: Styles.text12W500(context)),
            ),
          ),
        ],
      ),
    );
  }
}
