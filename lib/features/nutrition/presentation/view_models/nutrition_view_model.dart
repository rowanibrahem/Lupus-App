import 'package:flutter/material.dart';
import 'package:lupus_app/features/nutrition/data/models/nutrition_models.dart';
import 'package:lupus_app/features/nutrition/data/services/nutrition_ai_service.dart';

class NutritionViewModel extends ChangeNotifier {
  NutritionViewModel._();

  static final NutritionViewModel instance = NutritionViewModel._();

  final Set<NutritionCondition> _selectedConditions = {};
  bool _isGenerating = false;
  AiNutritionPlanModel? _currentPlan;

  Set<NutritionCondition> get selectedConditions =>
      Set.unmodifiable(_selectedConditions);
  bool get isGenerating => _isGenerating;
  AiNutritionPlanModel? get currentPlan => _currentPlan;

  void toggleCondition(NutritionCondition cond) {
    if (_selectedConditions.contains(cond)) {
      _selectedConditions.remove(cond);
    } else {
      _selectedConditions.add(cond);
    }
    notifyListeners();
  }

  Future<void> generatePlan({
    required String userNotes,
    required bool isArabic,
  }) async {
    _isGenerating = true;
    notifyListeners();

    try {
      _currentPlan = await NutritionAiService.instance.generatePlan(
        conditions: _selectedConditions,
        userNotes: userNotes,
        isArabic: isArabic,
      );
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // ── Curated Allowed vs Avoid Food Guide ───────────────────────────────────
  final List<FoodGuideItemModel> foodGuideItems = const [
    FoodGuideItemModel(
      titleAr: 'الأسماك الدهنية وبذور الشيا والكتان',
      titleEn: 'Fatty Fish, Chia & Flaxseeds',
      reasonAr: 'غنية بأوميجا 3 التي تهدئ التهابات المفاصل وتحمي القلب.',
      reasonEn: 'Rich in Omega-3s that calm joint inflammation and protect heart health.',
      isAllowed: true,
      icon: Icons.set_meal_rounded,
    ),
    FoodGuideItemModel(
      titleAr: 'التوت والفواكه والخضروات الورقية',
      titleEn: 'Berries & Leafy Greens',
      reasonAr: 'مضادات أكسدة طبيعية تدعم الطاقة وتقاوم الإجهاد التأكسدي.',
      reasonEn: 'Natural antioxidants that support energy and combat oxidative stress.',
      isAllowed: true,
      icon: Icons.eco_rounded,
    ),
    FoodGuideItemModel(
      titleAr: 'الزبادي اليوناني والجبن القريش والسمسم',
      titleEn: 'Greek Yogurt, Cottage Cheese & Sesame',
      reasonAr: 'مصادر ممتازة للكالسيوم لحماية العظام خاصة مع تناول الكورتيزون.',
      reasonEn: 'Excellent calcium sources to protect bones, especially on steroids.',
      isAllowed: true,
      icon: Icons.egg_alt_rounded,
    ),
    FoodGuideItemModel(
      titleAr: 'زيت الزيتون البكر والأفوكادو والشوفان',
      titleEn: 'Extra-Virgin Olive Oil, Avocado & Oats',
      reasonAr: 'دهون صحية وألياف تحافظ على استقرار السكر وتقلل الالتهاب.',
      reasonEn: 'Healthy fats and fiber that stabilize blood sugar and reduce inflammation.',
      isAllowed: true,
      icon: Icons.spa_rounded,
    ),
    FoodGuideItemModel(
      titleAr: 'براعم البرسيم (Alfalfa)',
      titleEn: 'Alfalfa Sprouts',
      reasonAr: 'تحتوي على حمض L-canavanine الذي قد ينشّط الجهاز المناعي ويثير نوبات الذئبة.',
      reasonEn: 'Contains L-canavanine, which may stimulate the immune system and trigger flares.',
      isAllowed: false,
      icon: Icons.warning_amber_rounded,
    ),
    FoodGuideItemModel(
      titleAr: 'الإفراط في الملح والمخللات والوجبات السريعة',
      titleEn: 'Excess Salt, Pickles & Fast Food',
      reasonAr: 'تزيد احتباس السوائل وارتفاع الضغط وتجهد الكلى خصوصًا مع الكورتيزون.',
      reasonEn: 'Worsens fluid retention, blood pressure, and kidney strain on steroids.',
      isAllowed: false,
      icon: Icons.no_food_rounded,
    ),
    FoodGuideItemModel(
      titleAr: 'السكريات المكررة والمشروبات الغازية',
      titleEn: 'Refined Sugars & Sodas',
      reasonAr: 'تزيد الالتهابات وتسبب هبوط طاقة سريع وارتفاع السكر مع الكورتيزون.',
      reasonEn: 'Promotes inflammation, energy crashes, and steroid-induced blood sugar spikes.',
      isAllowed: false,
      icon: Icons.local_drink_outlined,
    ),
    FoodGuideItemModel(
      titleAr: 'الأعشاب المنشّطة للمناعة (مثل الإشيناسيا) والإفراط في الثوم النيء',
      titleEn: 'Immune-Boosting Herbs (Echinacea) & Excess Raw Garlic',
      reasonAr: 'قد تحفّز نشاط المناعة الزائد؛ استخدمي الثوم بكميات طبخ عادية معتدلة فقط.',
      reasonEn: 'May overstimulate immune activity; keep garlic to normal light cooking amounts.',
      isAllowed: false,
      icon: Icons.block_rounded,
    ),
  ];

  // ── Curated Healthy Lupus-Friendly Dessert Recipes ────────────────────────
  final List<HealthyDessertModel> healthyDesserts = const [
    HealthyDessertModel(
      id: 'des_brownie',
      titleAr: 'براونيز البطاطا والكاكاو الخام',
      titleEn: 'Sweet Potato & Raw Cacao Brownies',
      subtitleAr: 'طعم شوكولاتة غني بدون سكر أبيض ولا دقيق مكرر',
      subtitleEn: 'Rich fudgy chocolate taste with zero refined sugar or white flour',
      prepMinutes: 25,
      caloriesLabelAr: '120 سعرة / قطعة',
      caloriesLabelEn: '120 kcal / piece',
      suitableTagsAr: ['مضاد للالتهاب', 'مناسب للذئبة', 'بدون دقيق أبيض'],
      suitableTagsEn: ['Anti-inflammatory', 'Lupus Friendly', 'Flourless'],
      ingredientsAr: [
        '1 كوب بطاطا حلوة مسلوقة ومهروسة ناعم',
        '3 ملاعق كبيرة كاكاو خام غير محلّى',
        '3 ملاعق كبيرة زبدة فول سوداني طبيعية (بدون سكر)',
        '2 ملعقة عسل نحل أو دبس تمر (أو ستيفيا لمرضى السكر)',
        'نصف ملعقة فانيليا + رشة بيكنج بودر',
      ],
      ingredientsEn: [
        '1 cup mashed cooked sweet potato',
        '3 tbsp unsweetened raw cacao powder',
        '3 tbsp natural unsweetened peanut butter',
        '2 tbsp honey or date syrup (or stevia for diabetes)',
        '1/2 tsp vanilla + pinch of baking powder',
      ],
      stepsAr: [
        'اخلطي البطاطا المهروسة مع زبدة الفول السوداني والمحلّي حتى يصبح الخليط ناعمًا.',
        'أضيفي الكاكاو الخام والفانيليا والبيكنج بودر وقلّبي جيدًا.',
        'افردي الخليط في صينية صغيرة مبطنة بورق زبدة.',
        'اخبزيها على 180°م لمدة 18–20 دقيقة ثم اتركيها تبرد قبل التقطيع.',
      ],
      stepsEn: [
        'Mix mashed sweet potato, peanut butter, and sweetener until smooth.',
        'Fold in raw cacao, vanilla, and baking powder.',
        'Spread evenly into a small parchment-lined baking pan.',
        'Bake at 180°C for 18–20 minutes and let cool before slicing.',
      ],
      benefitAr:
          'البطاطا غنية بمضادات الأكسدة والألياف، والكاكاو الخام يرفع المزاج ويشبع رغبة الشوكولاتة بدون رفع مفاجئ للسكر.',
      benefitEn:
          'Sweet potato provides gentle fiber and antioxidants, while raw cacao satisfies chocolate cravings without sugar crashes.',
      icon: Icons.cake_rounded,
      accentColor: Color(0xFF7C3AED),
    ),
    HealthyDessertModel(
      id: 'des_icecream',
      titleAr: 'آيس كريم الموز والتوت الطبيعي',
      titleEn: 'Frozen Banana & Berry Nice-Cream',
      subtitleAr: 'منعش جدًا في 5 دقائق بدون سكر ولا كريمة دسمة',
      subtitleEn: 'Refreshing 5-minute treat with no added sugar or heavy cream',
      prepMinutes: 5,
      caloriesLabelAr: '95 سعرة / بولة',
      caloriesLabelEn: '95 kcal / scoop',
      suitableTagsAr: ['مضاد أكسدة قوي', 'بدون لاكتوز', 'سريع 5 دقائق'],
      suitableTagsEn: ['Antioxidant Rich', 'Lactose-Free', '5-Min Quick'],
      ingredientsAr: [
        '2 حبة موز مقطعة ومجمدة في الفريزر',
        'نصف كوب توت أو فراولة مجمدة',
        'ملعقتان حليب لوز أو زبادي يوناني',
        'رشة فانيليا وبذور شيا للتزيين',
      ],
      ingredientsEn: [
        '2 frozen sliced bananas',
        '1/2 cup frozen berries or strawberries',
        '2 tbsp almond milk or Greek yogurt',
        'Splash of vanilla & chia seeds to top',
      ],
      stepsAr: [
        'ضعي الموز والتوت المجمد في الخلاط أو الكبة مع ملعقتي الحليب.',
        'اضربي حتى يتحول لقوام آيس كريم ناعم وكريمي.',
        'قدّميه فورًا مع رشة بذور شيا أو لوز مجروش.',
      ],
      stepsEn: [
        'Blend frozen banana, berries, and milk until smooth and creamy.',
        'Scoop into a bowl and top with chia seeds or crushed almonds.',
      ],
      benefitAr:
          'التوت من أقوى مضادات الالتهاب الطبيعية، ويمنحك حلاوة طبيعية لطيفة بدون حرمان.',
      benefitEn:
          'Berries are top anti-inflammatory superfruits giving natural sweetness without refined sugar.',
      icon: Icons.icecream_rounded,
      accentColor: Color(0xFFDB2777),
    ),
    HealthyDessertModel(
      id: 'des_cheesecake',
      titleAr: 'تشيز كيك الزبادي اليوناني والشوفان',
      titleEn: 'Greek Yogurt & Oat Berry Cheesecake',
      subtitleAr: 'غني بالكالسيوم ومثالي مع الكورتيزون لحماية العظام',
      subtitleEn: 'High-calcium creamy treat ideal for bone support on steroids',
      prepMinutes: 10,
      caloriesLabelAr: '145 سعرة / كوب',
      caloriesLabelEn: '145 kcal / cup',
      suitableTagsAr: ['مناسب مع الكورتيزون', 'كالسيوم عالي', 'بدون فرن'],
      suitableTagsEn: ['Steroid Friendly', 'High Calcium', 'No-Bake'],
      ingredientsAr: [
        'كوب زبادي يوناني طبيعي',
        '3 ملاعق شوفان محمّص خفيف مع رشة قرفة',
        'ملعقة صغيرة عسل أو ستيفيا',
        'توت أو شرائح فراولة طازجة على الوجه',
      ],
      ingredientsEn: [
        '1 cup plain Greek yogurt',
        '3 tbsp lightly toasted oats with cinnamon',
        '1 tsp honey or stevia',
        'Fresh berries or sliced strawberries on top',
      ],
      stepsAr: [
        'ضعي الشوفان بالقرفة في قاع الكوب كقاعدة مقرمشة.',
        'اخلطي الزبادي اليوناني مع المحلّي وأضيفيه فوق الشوفان.',
        'زيّني الوجه بالتوت وادخليه الثلاجة 15 دقيقة ليتماسك.',
      ],
      stepsEn: [
        'Layer cinnamon toasted oats at the bottom of a glass.',
        'Mix Greek yogurt with sweetener and spoon over the oats.',
        'Top with fresh berries and chill 15 minutes before enjoying.',
      ],
      benefitAr:
          'يجمع بين الكالسيوم والبروتين لدعم العظام والشبع الطويل، خصوصًا مع زيادة الشهية الناتجة عن الكورتيزون.',
      benefitEn:
          'Combines bone-supporting calcium with satiating protein to curb steroid-related cravings.',
      icon: Icons.breakfast_dining_rounded,
      accentColor: Color(0xFF0891B2),
    ),
    HealthyDessertModel(
      id: 'des_mahalabia',
      titleAr: 'مهلبية الشوفان والقرفة بدون سكر',
      titleEn: 'Sugar-Free Cinnamon Oat Pudding',
      subtitleAr: 'دافئة ومريحة للمعدة ومناسبة لمرضى السكر والذئبة',
      subtitleEn: 'Warm, soothing, and gentle for both lupus and blood sugar',
      prepMinutes: 12,
      caloriesLabelAr: '110 سعرة / طبق',
      caloriesLabelEn: '110 kcal / bowl',
      suitableTagsAr: ['مناسب للسكر', 'مريح للمعدة', 'ألياف عالية'],
      suitableTagsEn: ['Diabetes Friendly', 'Gentle Digestion', 'High Fiber'],
      ingredientsAr: [
        'كوب حليب (أو حليب لوز)',
        '3 ملاعق كبيرة شوفان مطحون ناعم',
        'نصف ملعقة صغيرة قرفة + فانيليا',
        'ستيفيا للتحلية حسب الرغبة + رشة جوز هند',
      ],
      ingredientsEn: [
        '1 cup milk (or almond milk)',
        '3 tbsp finely ground oats',
        '1/2 tsp cinnamon + vanilla',
        'Stevia to taste + pinch of coconut flakes',
      ],
      stepsAr: [
        'اخلطي الحليب والشوفان المطحون على البارد أولًا.',
        'ارفعي الخليط على نار هادئة مع التقليب المستمر حتى يثقل القوام.',
        'أضيفي القرفة والفانيليا وستيفيا، وصبيه في أطباق التقديم.',
      ],
      stepsEn: [
        'Whisk milk and ground oats together before heating.',
        'Simmer over low heat while stirring until creamy and thick.',
        'Stir in cinnamon, vanilla, and stevia, then serve warm or chilled.',
      ],
      benefitAr:
          'القرفة والشوفان يساعدان في استقرار سكر الدم ويمنحانك إحساسًا بالشبع والدفء بدون سكر مضاف.',
      benefitEn:
          'Cinnamon and oats help keep blood sugar steady while offering warm comfort with zero added sugar.',
      icon: Icons.rice_bowl_rounded,
      accentColor: Color(0xFF16A34A),
    ),
    HealthyDessertModel(
      id: 'des_energy_balls',
      titleAr: 'كرات الطاقة بالتمر وبذور الشيا',
      titleEn: 'Date, Oat & Chia Energy Bites',
      subtitleAr: 'سناك طاقة فوري أيام الإجهاد غني بأوميجا 3',
      subtitleEn: 'Instant fatigue-fighting bites packed with Omega-3s',
      prepMinutes: 10,
      caloriesLabelAr: '85 سعرة / كرة',
      caloriesLabelEn: '85 kcal / bite',
      suitableTagsAr: ['مضاد للإجهاد', 'غني بأوميجا 3', 'بدون فرن'],
      suitableTagsEn: ['Energy Boost', 'Omega-3 Rich', 'No-Bake'],
      ingredientsAr: [
        '8 تمرات طرية منزوعة النوى',
        'نصف كوب شوفان ناعم',
        'ملعقة كبيرة بذور شيا + ملعقة كاكاو خام',
        'ملعقة زبدة لوز أو فول سوداني',
      ],
      ingredientsEn: [
        '8 soft pitted dates',
        '1/2 cup rolled oats',
        '1 tbsp chia seeds + 1 tbsp raw cacao',
        '1 tbsp almond or peanut butter',
      ],
      stepsAr: [
        'افرمي التمر مع الشوفان وزبدة المكسرات والكاكاو في الكبة.',
        'أضيفي بذور الشيا وشكّلي الخليط لكرات صغيرة.',
        'احفظيها في الثلاجة لتناول كرة أو اثنتين وقت الإجهاد.',
      ],
      stepsEn: [
        'Pulse dates, oats, nut butter, and cacao in a food processor.',
        'Mix in chia seeds and roll into bite-sized balls.',
        'Chill in the fridge for a ready healthy snack anytime.',
      ],
      benefitAr:
          'مصدر طبيعي للبوتاسيوم والألياف وأوميجا 3 يمدك بطاقة هادئة ومستمرة في أيام التعب.',
      benefitEn:
          'Natural fiber and Omega-3s deliver steady, gentle energy on low-energy days.',
      icon: Icons.bolt_rounded,
      accentColor: Color(0xFFD97706),
    ),
  ];
}
