import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:lupus_app/features/nutrition/data/models/nutrition_models.dart';

class NutritionAiService {
  NutritionAiService._();

  static final NutritionAiService instance = NutritionAiService._();

  static const String _defaultKey = String.fromEnvironment('GEMINI_API_KEY');

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 22),
    ),
  );

  Future<AiNutritionPlanModel> generatePlan({
    required Set<NutritionCondition> conditions,
    required String userNotes,
    required bool isArabic,
  }) async {
    try {
      final aiPlan = await _callGemini(
        conditions: conditions,
        userNotes: userNotes,
        isArabic: isArabic,
      );
      if (aiPlan != null) return aiPlan;
    } catch (_) {
      // Gracefully fall back to the built-in medical nutrition engine
    }

    return _buildSmartLocalPlan(
      conditions: conditions,
      userNotes: userNotes,
      isArabic: isArabic,
    );
  }

  Future<AiNutritionPlanModel?> _callGemini({
    required Set<NutritionCondition> conditions,
    required String userNotes,
    required bool isArabic,
  }) async {
    if (_defaultKey.trim().isEmpty) return null;

    final condText = conditions.isEmpty
        ? 'Lupus (SLE) only'
        : 'Lupus (SLE) + ${conditions.map((c) => c.name).join(', ')}';

    final langInstruction = isArabic
        ? 'Respond strictly in warm, natural Egyptian/Modern Arabic.'
        : 'Respond strictly in warm, clear English.';

    final prompt = '''
You are a compassionate clinical nutritionist specializing in Systemic Lupus Erythematosus (SLE).
Patient profile: $condText
Patient preferences / notes: "${userNotes.trim().isEmpty ? 'No extra notes' : userNotes.trim()}"

$langInstruction
Create a practical, anti-inflammatory, non-restrictive nutrition plan so the patient never feels deprived.
Return ONLY valid JSON (no markdown fences) with this exact structure:
{
  "summary": "2 warm encouraging sentences tailored to her profile",
  "allowedFoods": ["item 1", "item 2", "item 3", "item 4", "item 5"],
  "avoidFoods": ["item 1", "item 2", "item 3", "item 4"],
  "dailyMeals": [
    {"mealTitle": "Breakfast", "mealDesc": "..."},
    {"mealTitle": "Lunch", "mealDesc": "..."},
    {"mealTitle": "Dinner", "mealDesc": "..."},
    {"mealTitle": "Healthy Snack", "mealDesc": "..."}
  ],
  "healthySweetSwaps": ["swap 1", "swap 2", "swap 3"],
  "medicalNote": "1 concise safety tip relevant to her conditions and lupus"
}
''';

    final endpoints = [
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$_defaultKey',
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_defaultKey',
    ];

    for (final url in endpoints) {
      try {
        final response = await _dio.post<Map<String, dynamic>>(
          url,
          data: {
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                ],
              },
            ],
            'generationConfig': {
              'temperature': 0.6,
              'responseMimeType': 'application/json',
            },
          },
        );

        final data = response.data;
        final candidates = data?['candidates'];
        if (candidates is! List || candidates.isEmpty) continue;
        final parts = candidates.first['content']?['parts'];
        if (parts is! List || parts.isEmpty) continue;
        final rawText = parts.first['text'] as String?;
        if (rawText == null || rawText.trim().isEmpty) continue;

        final cleaned = rawText
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
        final decoded = jsonDecode(cleaned);
        if (decoded is! Map<String, dynamic>) continue;

        final mealsRaw = (decoded['dailyMeals'] as List?) ?? const [];
        final meals = mealsRaw
            .whereType<Map<String, dynamic>>()
            .map(
              (m) => MealSuggestion(
                mealTitle: (m['mealTitle'] ?? '').toString(),
                mealDesc: (m['mealDesc'] ?? '').toString(),
              ),
            )
            .where((m) => m.mealTitle.isNotEmpty && m.mealDesc.isNotEmpty)
            .toList();

        return AiNutritionPlanModel(
          summary: (decoded['summary'] ?? '').toString(),
          allowedFoods: ((decoded['allowedFoods'] as List?) ?? const [])
              .map((e) => e.toString())
              .toList(),
          avoidFoods: ((decoded['avoidFoods'] as List?) ?? const [])
              .map((e) => e.toString())
              .toList(),
          dailyMeals: meals,
          healthySweetSwaps:
              ((decoded['healthySweetSwaps'] as List?) ?? const [])
                  .map((e) => e.toString())
                  .toList(),
          medicalNote: (decoded['medicalNote'] ?? '').toString(),
          generatedByAi: true,
          createdAt: DateTime.now(),
        );
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  /// Smart evidence-based local rule engine (always works offline too!).
  AiNutritionPlanModel _buildSmartLocalPlan({
    required Set<NutritionCondition> conditions,
    required String userNotes,
    required bool isArabic,
  }) {
    final hasSteroids = conditions.contains(NutritionCondition.steroids);
    final hasBp = conditions.contains(NutritionCondition.hypertension);
    final hasDiabetes = conditions.contains(NutritionCondition.diabetes);
    final hasKidney = conditions.contains(NutritionCondition.kidney);
    final hasAnemia = conditions.contains(NutritionCondition.anemia);
    final lactoseFree = conditions.contains(NutritionCondition.lactoseFree);
    final notesLower = userNotes.toLowerCase();
    final lovesChocolate =
        notesLower.contains('شوكولات') || notesLower.contains('choc');

    if (isArabic) {
      final allowed = <String>[
        'الأسماك الغنية بأوميجا 3 (سلمون، ماكريل، سردين) وبذور الشيا والكتان لتقليل الالتهاب.',
        'الخضروات الورقية والفواكه الملونة (توت، تفاح، جوافة، جزر) كمضادات أكسدة طبيعية.',
        'زيت الزيتون البكر والأفوكادو والمكسرات النيئة غير المملحة.',
        if (!lactoseFree)
          'الزبادي اليوناني والجبن القريش لدعم العظام بالكالسيوم (خصوصًا مع الكورتيزون).'
        else
          'بدائل الكالسيوم الخالية من اللاكتوز (حليب اللوز المدعّم، السمسم، البروكلي).',
        if (hasAnemia)
          'مصادر الحديد مع فيتامين C (السبانخ، العدس، الكبدة المشوية مع عصرة ليمون).',
      ];

      final avoid = <String>[
        'براعم البرسيم (Alfalfa) والأعشاب المنشّطة للمناعة مثل الإشيناسيا.',
        'الأطعمة المصنّعة والمقليات واللحوم المصنّعة (لانشون، سوسيس) لأنها تزيد الالتهاب.',
        if (hasSteroids || hasBp || hasKidney)
          'الملح الزائد والمخللات والوجبات السريعة لتجنب احتباس السوائل وارتفاع الضغط.',
        if (hasDiabetes || hasSteroids)
          'السكر الأبيض والعصائر المحلّاة والمخبوزات بالدقيق الأبيض لمنع تقلبات السكر.',
        if (hasKidney)
          'الإفراط في البروتين الحيواني والمشروبات الغازية الداكنة (راجعي طبيب الكلى للبوتاسيوم).',
      ];

      final meals = [
        MealSuggestion(
          mealTitle: 'الفطار ☀️',
          mealDesc: hasDiabetes
              ? 'بيضتان مسلوقتان + جبن قريش بزيت الزيتون + خيار وطماطم + نصف رغيف بلدي أو شوفان.'
              : 'شوفان مطبوخ مع ${lactoseFree ? 'حليب اللوز' : 'الحليب'} + ملعقة بذور شيا + شرائح تفاح وقرفة.',
        ),
        MealSuggestion(
          mealTitle: 'الغداء 🍽️',
          mealDesc: hasKidney
              ? 'صدر دجاج مشوي بقطعة متوسطة + خضار سوتيه قليل الملح (كوسة وجزر) + 5 ملاعق أرز بسمتي.'
              : 'سمك مشوي (أو دجاج مشوي بالأعشاب) + سلطة خضراء بزيت الزيتون + أرز بني أو بطاطا مشوية.',
        ),
        MealSuggestion(
          mealTitle: 'سناك لطيف 🌿',
          mealDesc: lovesChocolate
              ? 'مكعبان شوكولاتة داكنة 70% + حفنة لوز نيء أو كوب كاكاو خام دافئ بدون سكر.'
              : 'حفنة مكسرات نيئة غير مملحة + ثمرة فاكهة (توت أو كمثرى).',
        ),
        MealSuggestion(
          mealTitle: 'العشاء 🌙',
          mealDesc: lactoseFree
              ? 'شوربة عدس خفيفة أو سلطة تونة بزيت الزيتون والليمون مع شريحة توست أسمر.'
              : 'كوب زبادي يوناني + ملعقة بذور كتان مطحونة + خيار ونعناع.',
        ),
      ];

      final swaps = <String>[
        if (lovesChocolate)
          'بدل الشوكولاتة بالسكر: براونيز البطاطا والكاكاو الخام أو شوكولاتة داكنة 70%.'
        else
          'بدل الحلويات الشرقية: كرات الشوفان بالتمر وبذور الشيا (حبة إلى حبتين).',
        hasDiabetes
            ? 'بدل الآيس كريم العادي: مهلبية الشوفان والقرفة المحلّاة بستيفيا أو آيس كريم التوت والزبادي.'
            : 'بدل الآيس كريم العادي: آيس كريم الموز والتوت المجمّد في الخلاط بدون سكر مضاف.',
        'بدل الكيك الجاهز: تشيز كيك الزبادي اليوناني والشوفان (مليان كالسيوم ومشبع).',
      ];

      return AiNutritionPlanModel(
        summary:
            'صممنا لكِ نظامًا مضادًا للالتهاب ولطيفًا على جسمك يناسب الذئبة${conditions.isNotEmpty ? ' وحالاتك المصاحبة' : ''}، يوازن طاقتك ويحافظ على استمتاعك بالأكل بدون حرمان 💜',
        allowedFoods: allowed,
        avoidFoods: avoid,
        dailyMeals: meals,
        healthySweetSwaps: swaps,
        medicalNote: hasSteroids
            ? 'مع الكورتيزون: اهتمي بالكالسيوم وفيتامين د وتقليل الملح، واشربي 8 أكواب ماء يوميًا.'
            : 'التوازن والاستمرارية أهم من المثالية؛ استشيري طبيبك دائمًا قبل أي تغيير جذري في نظامك.',
        generatedByAi: false,
        createdAt: DateTime.now(),
      );
    }

    // English Smart Fallback
    return AiNutritionPlanModel(
      summary:
          'Here is a gentle, anti-inflammatory nutrition plan tailored for lupus${conditions.isNotEmpty ? ' and your selected conditions' : ''}, designed to boost energy without feeling deprived 💜',
      allowedFoods: [
        'Omega-3 rich fish (salmon, sardines), chia seeds, and flaxseeds to calm inflammation.',
        'Colorful fruits & leafy greens (berries, apples, spinach) for antioxidants.',
        'Extra-virgin olive oil, avocado, and unsalted raw nuts.',
        if (!lactoseFree)
          'Greek yogurt & cottage cheese for bone-protecting calcium.'
        else
          'Fortified almond milk, sesame, and broccoli for lactose-free calcium.',
      ],
      avoidFoods: [
        'Alfalfa sprouts and immune-stimulating herbs like echinacea.',
        'Ultra-processed foods, fried snacks, and processed meats.',
        if (hasSteroids || hasBp || hasKidney)
          'Excess salt, pickles, and fast food to prevent fluid retention & high BP.',
        if (hasDiabetes || hasSteroids)
          'Refined white sugar, sugary drinks, and white-flour pastries.',
      ],
      dailyMeals: [
        MealSuggestion(
          mealTitle: 'Breakfast ☀️',
          mealDesc: hasDiabetes
              ? '2 boiled eggs + cucumber & tomato + whole-grain toast with olive oil.'
              : 'Warm oats with ${lactoseFree ? 'almond milk' : 'milk'}, chia seeds, apple slices & cinnamon.',
        ),
        const MealSuggestion(
          mealTitle: 'Lunch 🍽️',
          mealDesc:
              'Grilled salmon or herb chicken + olive-oil green salad + steamed veggies & brown rice.',
        ),
        MealSuggestion(
          mealTitle: 'Healthy Snack 🌿',
          mealDesc: lovesChocolate
              ? '2 squares of 70% dark chocolate + a small handful of raw almonds.'
              : 'Unsalted raw nuts + fresh berries or pear.',
        ),
        MealSuggestion(
          mealTitle: 'Dinner 🌙',
          mealDesc: lactoseFree
              ? 'Light lentil soup or olive-oil tuna salad with whole-grain crackers.'
              : 'Greek yogurt bowl with ground flaxseeds, cucumber & mint.',
        ),
      ],
      healthySweetSwaps: [
        'Swap sugary brownies for Sweet Potato & Raw Cacao Brownies.',
        'Swap regular ice cream for Blended Frozen Banana & Berry Nice-Cream.',
        'Swap bakery cheesecake for Greek Yogurt & Oat Berry Parfait.',
      ],
      medicalNote: hasSteroids
          ? 'While on steroids, prioritize Calcium + Vitamin D, keep sodium low, and stay well hydrated.'
          : 'Consistency beats perfection — always review major diet changes with your rheumatologist.',
      generatedByAi: false,
      createdAt: DateTime.now(),
    );
  }
}
