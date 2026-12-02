import 'package:flutter/material.dart';
import 'package:lupus_app/features/awareness/data/models/awareness_models.dart';
import 'package:lupus_app/features/awareness/data/models/drug_info_model.dart';
import 'package:lupus_app/features/awareness/data/services/open_fda_drug_service.dart';

class AwarenessViewModel extends ChangeNotifier {
  AwarenessViewModel._();

  static final AwarenessViewModel instance = AwarenessViewModel._();

  final Set<String> _bookmarkedArticleIds = {};
  final Set<String> _revealedMythIds = {};
  String _articleSearchQuery = '';
  bool _showSavedOnly = false;

  String get articleSearchQuery => _articleSearchQuery;
  bool get showSavedOnly => _showSavedOnly;

  bool isBookmarked(String articleId) =>
      _bookmarkedArticleIds.contains(articleId);

  bool isMythRevealed(String mythId) => _revealedMythIds.contains(mythId);

  void toggleBookmark(String articleId) {
    if (_bookmarkedArticleIds.contains(articleId)) {
      _bookmarkedArticleIds.remove(articleId);
    } else {
      _bookmarkedArticleIds.add(articleId);
    }
    notifyListeners();
  }

  void toggleMythRevealed(String mythId) {
    if (_revealedMythIds.contains(mythId)) {
      _revealedMythIds.remove(mythId);
    } else {
      _revealedMythIds.add(mythId);
    }
    notifyListeners();
  }

  void setArticleSearchQuery(String query) {
    if (_articleSearchQuery == query) return;
    _articleSearchQuery = query;
    notifyListeners();
  }

  void setShowSavedOnly(bool value) {
    if (_showSavedOnly == value) return;
    _showSavedOnly = value;
    notifyListeners();
  }

  AwarenessSymptomModel? getSymptomById(String id) {
    for (final s in symptoms) {
      if (s.id == id) return s;
    }
    return null;
  }

  AwarenessArticleModel? getArticleById(String id) {
    for (final a in articles) {
      if (a.id == id) return a;
    }
    return null;
  }

  List<AwarenessArticleModel> get filteredArticles {
    final q = _articleSearchQuery.trim().toLowerCase();
    return articles.where((a) {
      if (_showSavedOnly && !_bookmarkedArticleIds.contains(a.id)) {
        return false;
      }
      if (q.isEmpty) return true;
      return a.titleAr.toLowerCase().contains(q) ||
          a.titleEn.toLowerCase().contains(q) ||
          a.summaryAr.toLowerCase().contains(q) ||
          a.summaryEn.toLowerCase().contains(q) ||
          a.categoryAr.toLowerCase().contains(q) ||
          a.categoryEn.toLowerCase().contains(q);
    }).toList();
  }

  // ── 1. Types of Lupus ─────────────────────────────────────────────────────
  final List<LupusTypeModel> lupusTypes = const [
    LupusTypeModel(
      id: 'sle',
      titleAr: 'الذئبة الحمراء الجهازية (SLE)',
      titleEn: 'Systemic Lupus Erythematosus (SLE)',
      descAr:
          'النوع الأكثر شيوعًا؛ قد يؤثر على المفاصل والجلد وأحيانًا أعضاء داخلية مثل الكلى، وتختلف شدته من شخص لآخر.',
      descEn:
          'The most common form; can affect joints, skin, and sometimes internal organs like the kidneys, varying widely from person to person.',
      icon: Icons.favorite_rounded,
      accentColor: Color(0xFF7C3AED),
    ),
    LupusTypeModel(
      id: 'cutaneous',
      titleAr: 'الذئبة الجلدية (Cutaneous)',
      titleEn: 'Cutaneous Lupus',
      descAr:
          'تؤثر بشكل أساسي على الجلد مسببة طفحًا أو حساسية واضحة تجاه أشعة الشمس، وتستجيب جيدًا للوقاية والعلاجات الموضعية.',
      descEn:
          'Primarily affects the skin, causing rashes or marked sun sensitivity; responds well to UV protection and targeted care.',
      icon: Icons.wb_sunny_rounded,
      accentColor: Color(0xFFD97706),
    ),
    LupusTypeModel(
      id: 'drug_induced',
      titleAr: 'الذئبة الدوائية (Drug-Induced)',
      titleEn: 'Drug-Induced Lupus',
      descAr:
          'حالة مؤقتة تشبه أعراض الذئبة بسبب بعض الأدوية، وعادةً ما تتحسن وتختفي بعد إيقاف الدواء المسبب تحت إشراف الطبيب.',
      descEn:
          'A temporary lupus-like reaction triggered by certain medications; typically resolves after stopping the medication under medical supervision.',
      icon: Icons.medication_rounded,
      accentColor: Color(0xFF0891B2),
    ),
    LupusTypeModel(
      id: 'neonatal',
      titleAr: 'الذئبة الوليدية (Neonatal)',
      titleEn: 'Neonatal Lupus',
      descAr:
          'حالة نادرة ومؤقتة قد تظهر لدى بعض المواليد بسبب انتقال أجسام مضادة من الأم، وتختفي غالبًا خلال أشهر قليلة.',
      descEn:
          'A rare, temporary condition in newborns caused by maternal antibodies; usually fades within a few months.',
      icon: Icons.child_care_rounded,
      accentColor: Color(0xFFDB2777),
    ),
  ];

  // ── 2. Common Symptoms (with dedicated detail screen content) ─────────────
  final List<AwarenessSymptomModel> symptoms = const [
    AwarenessSymptomModel(
      id: 'fatigue',
      titleAr: 'الإجهاد الشديد',
      titleEn: 'Severe Fatigue',
      shortDescAr: 'تعب مستمر لا يزول بسهولة حتى بعد النوم.',
      shortDescEn: 'Persistent tiredness that lingers even after rest.',
      detailsAr:
          'يُعد الإجهاد من أكثر الأعراض شيوعًا لدى مرضى الذئبة، وهو ليس مجرد إرهاق عادي بل إجهاد عميق ناتج عن نشاط الجهاز المناعي أو الالتهاب أو اضطراب النوم أو فقر الدم.',
      detailsEn:
          'Fatigue is one of the most common lupus symptoms. Unlike ordinary tiredness, it stems from immune activity, inflammation, poor sleep, or anemia.',
      causesAr: [
        'نشاط الالتهاب المناعي في الجسم.',
        'قلة النوم العميق أو الألم الليلي بالمفاصل.',
        'نقص فيتامين د أو الأنيميا المصاحبة.',
        'الضغط النفسي وبذل مجهود متواصل دون فترات راحة.',
      ],
      causesEn: [
        'Underlying immune inflammation.',
        'Interrupted sleep or nighttime joint discomfort.',
        'Vitamin D deficiency or anemia.',
        'Emotional stress and overexertion without pacing.',
      ],
      precautionsAr: [
        'قسّمي مهامك اليومية ووزّعي طاقتك بفترات راحة قصيرة (Pacing).',
        'حافظي على مواعيد نوم ثابتة وابتعدي عن الشاشات قبل النوم.',
        'مارسي مشيًا خفيفًا أو تمارين تمدد لطيفة في الأيام المستقرة.',
        'افحصي صورة الدم وفيتامين د والغدة الدرقية دوريًا مع طبيبك.',
      ],
      precautionsEn: [
        'Pace your daily tasks with short, scheduled rest breaks.',
        'Keep a consistent sleep routine away from screens.',
        'Try gentle walking or light stretching on stable days.',
        'Check CBC, Vitamin D, and thyroid levels regularly with your doctor.',
      ],
      whenToSeeDoctorAr:
          'إذا ازداد الإجهاد فجأة بشكل يمنعك من أنشطتك البسيطة أو صاحبه ضيق تنفس أو شحوب شديد.',
      whenToSeeDoctorEn:
          'If fatigue worsens suddenly, interferes with basic tasks, or is accompanied by shortness of breath or paleness.',
      sourceName: 'Lupus Foundation of America & NIH/NIAMS',
      icon: Icons.battery_2_bar_rounded,
      accentColor: Color(0xFF7C3AED),
    ),
    AwarenessSymptomModel(
      id: 'joint_pain',
      titleAr: 'آلام وتورم المفاصل',
      titleEn: 'Joint Pain & Swelling',
      shortDescAr: 'تيبّس صباحي أو ألم في مفاصل اليدين والركبتين.',
      shortDescEn: 'Morning stiffness or aching in hands, wrists, and knees.',
      detailsAr:
          'يصيب التهاب المفاصل نسبة كبيرة من مرضى الذئبة، ويكون غالبًا في مفاصل الأصابع والرسغين والركبتين، ويزداد تيبّسه صباحًا ثم يخف تدريجيًا مع الحركة اللطيفة.',
      detailsEn:
          'Joint inflammation affects most people with lupus, commonly involving fingers, wrists, and knees, often with morning stiffness that eases with gentle movement.',
      causesAr: [
        'التهاب الغشاء المحيط بالمفصل نتيجة نشاط المناعة.',
        'التعرض لتيارات باردة أو إجهاد بدني مفاجئ.',
        'عدم الانتظام في تناول أدوية التحكم في المرض.',
      ],
      causesEn: [
        'Immune-mediated inflammation of the joint lining.',
        'Cold drafts or sudden physical strain.',
        'Skipping maintenance lupus medications.',
      ],
      precautionsAr: [
        'استخدمي كمادات دافئة لتخفيف التيبّس الصباحي أو باردة عند التورم.',
        'تجنّبي حمل الأوزان الثقيلة على مفاصل اليدين.',
        'حافظي على تمارين حركة خفيفة غير مجهدة مثل السباحة أو التمدد.',
        'لا تتناولي مسكنات قوية دون مراجعة الطبيب لحماية الكلى والمعدة.',
      ],
      precautionsEn: [
        'Use warm compresses for morning stiffness or cool packs for swelling.',
        'Avoid lifting heavy loads that strain finger and wrist joints.',
        'Practice low-impact mobility exercises like stretching or swimming.',
        'Avoid unprescribed strong NSAIDs to protect your kidneys and stomach.',
      ],
      whenToSeeDoctorAr:
          'عند استمرار التورم والاحمرار لعدة أيام أو ارتفاع حرارة المفصل مع صعوبة الحركة.',
      whenToSeeDoctorEn:
          'If swelling and redness persist for several days or a joint feels hot and hard to move.',
      sourceName: 'Mayo Clinic & American College of Rheumatology',
      icon: Icons.accessibility_new_rounded,
      accentColor: Color(0xFFE11D48),
    ),
    AwarenessSymptomModel(
      id: 'butterfly_rash',
      titleAr: 'طفح الفراشة وحساسية الشمس',
      titleEn: 'Butterfly Rash & Photosensitivity',
      shortDescAr: 'احمرار على الخدين والأنف يزداد مع الشمس.',
      shortDescEn: 'Redness across cheeks and nose triggered by UV light.',
      detailsAr:
          'طفح الفراشة هو احمرار يمتد عبر الخدين وجسر الأنف، وقد يظهر أو يزداد بعد التعرض لأشعة الشمس أو حتى بعض المصابيح القوية بسبب حساسية الجلد للأشعة فوق البنفسجية.',
      detailsEn:
          'The malar (butterfly) rash spreads across the cheeks and nose bridge and can be triggered or worsened by sunlight or strong UV-emitting indoor lights.',
      causesAr: [
        'التعرض المباشر لأشعة الشمس (UVA و UVB).',
        'عدم استخدام واقي شمس طبي بدرجة حماية عالية.',
        'استخدام مستحضرات عناية معطّرة أو مهيّجة للبشرة.',
      ],
      causesEn: [
        'Direct exposure to UVA/UVB sunlight.',
        'Skipping broad-spectrum high-SPF sunscreen.',
        'Using harsh, fragranced skincare products.',
      ],
      precautionsAr: [
        'ضعي واقي شمس واسع الطيف SPF 50+ يوميًا قبل الخروج بـ 20 دقيقة وجدديه كل ساعتين.',
        'تجنّبي الشمس المباشرة بين 10 صباحًا و4 عصرًا وارتدي قبعة ونظارة شمسية.',
        'استخدمي مرطبًا طبيًا لطيفًا خاليًا من العطور.',
      ],
      precautionsEn: [
        'Apply broad-spectrum SPF 50+ sunscreen daily 20 minutes before going out and reapply every 2 hours.',
        'Avoid peak sun (10 AM–4 PM) and wear protective hats and clothing.',
        'Use gentle, fragrance-free moisturizers.',
      ],
      whenToSeeDoctorAr:
          'إذا انتشر الطفح بسرعة أو صاحبه تقرحات أو حكة شديدة أو نوبة عامة في الجسم.',
      whenToSeeDoctorEn:
          'If the rash spreads rapidly, blisters, itches severely, or comes with systemic flare symptoms.',
      sourceName: 'Lupus Foundation of America & NHS',
      icon: Icons.wb_sunny_outlined,
      accentColor: Color(0xFFD97706),
    ),
    AwarenessSymptomModel(
      id: 'fever',
      titleAr: 'الحمى غير المفسرة',
      titleEn: 'Unexplained Low-Grade Fever',
      shortDescAr: 'ارتفاع طفيف متكرر في الحرارة بدون عدوى واضحة.',
      shortDescEn: 'Recurring mild fever without an obvious infection.',
      detailsAr:
          'قد تكون الحرارة المنخفضة المتكررة (أقل من 38.5°م) إشارة مبكرة لبداية نوبة التهاب في الذئبة، لكن من الضروري دائمًا استبعاد وجود عدوى فعلية.',
      detailsEn:
          'A recurring low-grade fever can be an early warning sign of a lupus flare, though ruling out an actual infection is always essential.',
      causesAr: [
        'بداية نوبة التهاب مناعي (Flare).',
        'عدوى بكتيرية أو فيروسية خاصة مع مثبطات المناعة.',
      ],
      causesEn: [
        'Early onset of an immune flare.',
        'Bacterial or viral infection, especially while taking immunosuppressants.',
      ],
      precautionsAr: [
        'سجّلي درجة الحرارة ووقتها في «تسجيل الأعراض» بالتطبيق.',
        'اشربي سوائل كافية وخذي قسطًا من الراحة.',
        'تجنبي المضادات الحيوية أو خافضات الحرارة العشوائية دون استشارة الطبيب.',
      ],
      precautionsEn: [
        'Log your temperature and timing in the app Symptom Tracker.',
        'Stay hydrated and rest.',
        'Avoid self-prescribing antibiotics or strong fever reducers without medical advice.',
      ],
      whenToSeeDoctorAr:
          'فورًا إذا تجاوزت الحرارة 38.5°م أو استمرت أكثر من يومين أو صاحبتها رعشة.',
      whenToSeeDoctorEn:
          'Promptly if fever exceeds 38.5°C, lasts over 2 days, or comes with chills.',
      sourceName: 'CDC & Mayo Clinic',
      icon: Icons.thermostat_rounded,
      accentColor: Color(0xFFDC2626),
    ),
    AwarenessSymptomModel(
      id: 'hair_mouth',
      titleAr: 'تساقط الشعر وقرح الفم',
      titleEn: 'Hair Thinning & Mouth Ulcers',
      shortDescAr: 'تساقط مؤقت للشعر أو تقرحات صغيرة غير مؤلمة بالفم.',
      shortDescEn: 'Temporary hair thinning or small painless oral ulcers.',
      detailsAr:
          'أثناء فترات نشاط الذئبة قد يزداد تساقط الشعر بشكل مؤقت أو تظهر قرح صغيرة داخل الفم أو الأنف، وغالبًا ما ينمو الشعر مجددًا مع استقرار الحالة.',
      detailsEn:
          'During active lupus periods, temporary hair shedding or small mouth/nose ulcers may appear. Hair usually regrows once inflammation is controlled.',
      causesAr: [
        'نشاط الالتهاب الجهازي أو الجلدي.',
        'نقص الحديد أو الزنك أو الفيتامينات.',
        'التوتر الشديد أو بعض الأدوية.',
      ],
      causesEn: [
        'Active systemic or cutaneous inflammation.',
        'Iron, zinc, or vitamin deficiencies.',
        'High stress or certain medication side effects.',
      ],
      precautionsAr: [
        'استخدمي شامبو لطيفًا وتجنّبي الصبغات القاسية والحرارة العالية للشعر.',
        'اهتمي بنظافة الفم بفرشاة ناعمة وغسول ملطّف خالٍ من الكحول.',
        'أبلغي طبيبك ليقيّم نشاط المرض ومستوى الفيتامينات.',
      ],
      precautionsEn: [
        'Use gentle shampoos and avoid harsh dyes or high-heat styling.',
        'Use a soft toothbrush and alcohol-free soothing mouthwash.',
        'Inform your doctor to evaluate disease activity and nutrient levels.',
      ],
      whenToSeeDoctorAr:
          'عند ظهور فراغات واضحة بفروة الرأس أو قرح مؤلمة تعيق الأكل.',
      whenToSeeDoctorEn:
          'If patchy scalp loss appears or ulcers become painful and affect eating.',
      sourceName: 'Lupus UK & NHS',
      icon: Icons.spa_rounded,
      accentColor: Color(0xFF0891B2),
    ),
    AwarenessSymptomModel(
      id: 'raynauds',
      titleAr: 'تغير لون الأصابع (رينود)',
      titleEn: "Raynaud's Phenomenon",
      shortDescAr: 'برودة أو شحوب/ازرقاق أطراف الأصابع مع البرد.',
      shortDescEn: 'Cold, pale, or bluish fingertips triggered by cold or stress.',
      detailsAr:
          'يحدث تقلص مؤقت في الأوعية الدموية الصغيرة بأطراف أصابع اليدين أو القدمين عند التعرض للبرد أو التوتر، مما يغيّر لونها للأبيض أو الأزرق ثم الأحمر مع التدفئة.',
      detailsEn:
          'Small blood vessels in fingers or toes temporarily narrow in response to cold or stress, turning them pale or bluish before warming back to red.',
      causesAr: [
        'التعرض المفاجئ للبرد أو التكييف القوي.',
        'القلق والتوتر العصبي.',
        'التدخين أو التعرض للتدخين السلبي (يضيق الأوعية الدموية).',
      ],
      causesEn: [
        'Sudden cold weather or strong air conditioning.',
        'Emotional stress or anxiety.',
        'Smoking or secondhand smoke (narrows blood vessels).',
      ],
      precautionsAr: [
        'حافظي على تدفئة يديكِ وقدميكِ بارتداء قفازات وجوارب دافئة.',
        'تجنّبي لمس الأشياء المجمدة مباشرة واستخدمي ماءً فاترًا.',
        'ابتعدي تمامًا عن التدخين وقللي الكافيين الزائد.',
      ],
      precautionsEn: [
        'Keep hands and feet warm with gloves and cozy socks.',
        'Avoid touching frozen items directly; warm hands gently with lukewarm water.',
        'Avoid smoking completely and limit excess caffeine.',
      ],
      whenToSeeDoctorAr:
          'إذا ظهرت قرح صغيرة بأطراف الأصابع أو استمر تغير اللون لفترة طويلة.',
      whenToSeeDoctorEn:
          'If sores develop on fingertips or color changes last a long time.',
      sourceName: 'NIH/NIAMS & Mayo Clinic',
      icon: Icons.ac_unit_rounded,
      accentColor: Color(0xFF4F46E5),
    ),
  ];

  // ── 3. Causes & Flare Triggers ────────────────────────────────────────────
  final List<LupusTriggerModel> triggers = const [
    LupusTriggerModel(
      titleAr: 'أشعة الشمس (UV)',
      titleEn: 'Sunlight (UV Rays)',
      descAr: 'أقوى محفّز خارجي للنوبات والطفح الجلدي.',
      descEn: 'The strongest external trigger for skin rashes and flares.',
      icon: Icons.wb_sunny_rounded,
      accentColor: Color(0xFFD97706),
    ),
    LupusTriggerModel(
      titleAr: 'التوتر والإرهاق',
      titleEn: 'Stress & Exhaustion',
      descAr: 'الضغط النفسي المستمر وقلة النوم قد ينشّطان النوبات.',
      descEn: 'Chronic emotional stress and poor sleep can trigger flares.',
      icon: Icons.psychology_alt_rounded,
      accentColor: Color(0xFF7C3AED),
    ),
    LupusTriggerModel(
      titleAr: 'العدوى والالتهابات',
      titleEn: 'Infections',
      descAr: 'نزلات البرد أو أي عدوى تستثير الجهاز المناعي.',
      descEn: 'Colds or infections can stimulate immune overactivity.',
      icon: Icons.coronavirus_outlined,
      accentColor: Color(0xFFE11D48),
    ),
    LupusTriggerModel(
      titleAr: 'عدم الانتظام في الدواء',
      titleEn: 'Skipping Medications',
      descAr: 'إيقاف العلاج فجأة يؤدي لعودة نشاط المرض.',
      descEn: 'Stopping prescribed treatment abruptly can cause flares.',
      icon: Icons.medication_liquid_rounded,
      accentColor: Color(0xFF0891B2),
    ),
  ];

  // ── 4. Diagnosis Tests & Common Meds Guide ────────────────────────────────
  final List<DiagnosticTestInfoModel> diagnosticTests = const [
    DiagnosticTestInfoModel(
      name: 'ANA',
      titleAr: 'تحليل الأجسام المضادة للنواة (ANA)',
      titleEn: 'Antinuclear Antibody (ANA) Test',
      descAr:
          'الفحص المبدئي الأشهر؛ نتيجته الإيجابية تشير لنشاط مناعي وتستدعي تحاليل أدق للتأكيد.',
      descEn:
          'The primary screening test; a positive result indicates immune activity and guides more specific tests.',
    ),
    DiagnosticTestInfoModel(
      name: 'Anti-dsDNA',
      titleAr: 'أجسام مضادة متخصصة للذئبة (Anti-dsDNA / Anti-Sm)',
      titleEn: 'Lupus-Specific Antibodies (Anti-dsDNA / Anti-Sm)',
      descAr:
          'تحاليل أكثر دقة تساعد في تأكيد التشخيص ومتابعة نشاط الذئبة خصوصًا مع الكلى.',
      descEn:
          'Highly specific tests that help confirm lupus and monitor disease activity, especially kidney involvement.',
    ),
    DiagnosticTestInfoModel(
      name: 'C3 / C4',
      titleAr: 'تحاليل المتممات المناعية (C3 & C4)',
      titleEn: 'Complement Levels (C3 & C4)',
      descAr:
          'انخفاضها قد يدل على وجود نشاط حالي في الذئبة ويساعد الطبيب في ضبط الجرعات.',
      descEn:
          'Lower levels can signal active inflammation and help your doctor fine-tune treatment.',
    ),
    DiagnosticTestInfoModel(
      name: 'CBC & Urine',
      titleAr: 'صورة الدم الكاملة وتحليل البول ووظائف الكلى',
      titleEn: 'CBC, Urinalysis & Kidney Panel',
      descAr:
          'تحاليل دورية أساسية للاطمئنان على كرات الدم وسلامة الكلى والكشف المبكر عن أي زلال.',
      descEn:
          'Essential routine labs to monitor blood counts and kidney health and detect proteinuria early.',
    ),
  ];

  final List<CommonMedInfoModel> commonMeds = const [
    CommonMedInfoModel(
      nameAr: 'هيدروكسي كلوروكوين (بلاكونيل)',
      nameEn: 'Hydroxychloroquine (Plaquenil)',
      roleAr:
          'حجر الأساس لمرضى الذئبة؛ يقلل النوبات ويحمي الأعضاء والمفاصل والجلد على المدى الطويل.',
      roleEn:
          'The cornerstone lupus medication; reduces flares and protects organs, joints, and skin long-term.',
      accentColor: Color(0xFF7C3AED),
    ),
    CommonMedInfoModel(
      nameAr: 'الكورتيزون (بريدنيزولون)',
      nameEn: 'Corticosteroids (Prednisolone)',
      roleAr:
          'يهدئ الالتهاب سريعًا أثناء النوبات، ويُخفض تدريجيًا تحت إشراف الطبيب فقط دون إيقاف مفاجئ.',
      roleEn:
          'Quickly calms inflammation during flares; must always be tapered gradually under doctor supervision.',
      accentColor: Color(0xFF0891B2),
    ),
    CommonMedInfoModel(
      nameAr: 'مثبطات المناعة (إميوران / سيلسيبت / ميثوتريكسات)',
      nameEn: 'Immunosuppressants (Azathioprine / MMF / MTX)',
      roleAr:
          'تساعد في تهدئة المناعة في الحالات المتوسطة أو الشديدة وتقليل الحاجة لجرعات عالية من الكورتيزون.',
      roleEn:
          'Help calm an overactive immune system in moderate-to-severe cases and reduce steroid reliance.',
      accentColor: Color(0xFF059669),
    ),
  ];

  // ── 5. Lifestyle Do's & Don'ts ────────────────────────────────────────────
  final List<LifestyleRuleModel> lifestyleRules = const [
    LifestyleRuleModel(
      titleAr: 'واقي الشمس يوميًا SPF 50+',
      titleEn: 'Daily SPF 50+ Sunscreen',
      descAr: 'حتى في الأيام الغائمة، مع تجديده كل ساعتين عند الخروج.',
      descEn: 'Even on cloudy days, reapplying every 2 hours outdoors.',
      isRecommended: true,
      icon: Icons.wb_sunny_outlined,
    ),
    LifestyleRuleModel(
      titleAr: 'نوم كافٍ وتقسيم المجهود',
      titleEn: 'Quality Sleep & Pacing',
      descAr: '7–9 ساعات نوم ليلًا مع فترات راحة قصيرة خلال اليوم.',
      descEn: '7–9 hours nightly plus short rest breaks throughout the day.',
      isRecommended: true,
      icon: Icons.bedtime_outlined,
    ),
    LifestyleRuleModel(
      titleAr: 'الالتزام بالأدوية والتحاليل الدورية',
      titleEn: 'Consistent Meds & Routine Labs',
      descAr: 'المتابعة المنتظمة تمنع النوبات قبل حدوثها.',
      descEn: 'Regular follow-ups prevent flares before they escalate.',
      isRecommended: true,
      icon: Icons.verified_outlined,
    ),
    LifestyleRuleModel(
      titleAr: 'نشاط بدني لطيف وغذاء متوازن',
      titleEn: 'Gentle Movement & Balanced Diet',
      descAr: 'مشي خفيف، خضروات، أسماك غنية بأوميجا 3، وشرب ماء كافٍ.',
      descEn: 'Light walking, vegetables, omega-3 fish, and good hydration.',
      isRecommended: true,
      icon: Icons.directions_walk_rounded,
    ),
    LifestyleRuleModel(
      titleAr: 'إيقاف الأدوية فجأة عند التحسن',
      titleEn: 'Stopping Medications Abruptly',
      descAr: 'التوقف المفاجئ عن الكورتيزون أو البلاكونيل قد يسبب نوبة قوية.',
      descEn: 'Stopping steroids or Plaquenil suddenly can trigger severe flares.',
      isRecommended: false,
      icon: Icons.do_not_disturb_alt_rounded,
    ),
    LifestyleRuleModel(
      titleAr: 'التعرض المباشر لشمس الظهيرة',
      titleEn: 'Direct Midday Sun Exposure',
      descAr: 'الأشعة فوق البنفسجية من 10 ص إلى 4 م تزيد التهاب الجلد والمفاصل.',
      descEn: 'Peak UV (10 AM–4 PM) can trigger skin and systemic flares.',
      isRecommended: false,
      icon: Icons.wb_twilight_rounded,
    ),
    LifestyleRuleModel(
      titleAr: 'التدخين أو التدخين السلبي',
      titleEn: 'Smoking or Secondhand Smoke',
      descAr: 'يزيد التهاب الأوعية الدموية ويقلل فعالية بعض أدوية الذئبة.',
      descEn: 'Worsens blood vessel inflammation and reduces medication efficacy.',
      isRecommended: false,
      icon: Icons.smoke_free_rounded,
    ),
    LifestyleRuleModel(
      titleAr: 'الأعشاب المنشّطة للمناعة أو المسكنات العشوائية',
      titleEn: 'Immune-Boosting Herbs or Random NSAIDs',
      descAr: 'تجنّبي الإشيناسيا والبرسيم (Alfalfa) والمسكنات القوية بدون طبيب.',
      descEn: 'Avoid alfalfa sprouts, echinacea, and unprescribed strong NSAIDs.',
      isRecommended: false,
      icon: Icons.warning_amber_rounded,
    ),
  ];

  // ── 6. Curated Evidence-Based Articles ────────────────────────────────────
  final List<AwarenessArticleModel> articles = const [
    AwarenessArticleModel(
      id: 'art_basics',
      titleAr: 'دليلك المبسط لفهم الذئبة الحمراء',
      titleEn: 'A Simple Guide to Understanding Lupus',
      summaryAr:
          'كيف يعمل الجهاز المناعي في الذئبة، وما الفرق بين فترات النشاط وفترات الخمول؟',
      summaryEn:
          'How the immune system behaves in lupus, and the difference between flares and remission.',
      paragraphsAr: [
        'الذئبة الحمراء هي حالة مناعية مزمنة تجعل الجهاز المناعي ينشط أكثر من اللازم ويهاجم أنسجة الجسم السليمة، مما يسبب التهابًا قد يظهر في المفاصل أو الجلد أو أحيانًا الكلى.',
        'يمر مرض الذئبة عادةً بفترات تُسمى "النوبات" (Flares) تزداد فيها الأعراض، وفترات أخرى تُسمى "الخمول" (Remission) تكون فيها الأعراض خفيفة جدًا أو مختفية تمامًا.',
        'الخبر المطمئن أن التطور الطبي الحالي جعل معظم المرضى يعيشون حياة طبيعية ومستقرة عند الالتزام بالخطة العلاجية والمتابعة الدورية مع طبيب الروماتيزم.',
      ],
      paragraphsEn: [
        'Lupus is a chronic autoimmune condition in which the immune system becomes overactive and targets healthy tissues, causing inflammation in joints, skin, or occasionally internal organs.',
        'Lupus typically moves between periods of increased symptoms called "flares" and calm periods called "remission," when symptoms are mild or absent.',
        'With modern rheumatology care and consistent follow-up, most people living with lupus achieve long periods of stability and lead full lives.',
      ],
      takeawaysAr: [
        'الذئبة ليست مرضًا معديًا ولا تنتقل باللمس أو التعامل اليومي.',
        'الهدف من العلاج هو إطالة فترات الخمول ومنع النوبات.',
        'كل مريض ذئبة له تجربة فريدة وخطة علاج مخصصة له.',
      ],
      takeawaysEn: [
        'Lupus is not contagious and cannot spread from person to person.',
        'Treatment focuses on extending remission and preventing flares.',
        'Every person with lupus has a unique journey and tailored care plan.',
      ],
      categoryAr: 'أساسيات الذئبة',
      categoryEn: 'Lupus Basics',
      readMinutes: 3,
      sourceName: 'Lupus Foundation of America',
      sourceUrl: 'https://www.lupus.org',
      icon: Icons.auto_stories_rounded,
      accentColor: Color(0xFF7C3AED),
    ),
    AwarenessArticleModel(
      id: 'art_flares',
      titleAr: 'كيف تتعرفين على النوبة (Flare) مبكرًا وتتعاملين معها؟',
      titleEn: 'Recognizing & Managing a Lupus Flare Early',
      summaryAr:
          'العلامات المبكرة للنوبة والخطوات الذكية لتخفيفها سريعًا قبل أن تشتد.',
      summaryEn:
          'Early warning signs of a flare and smart steps to calm it before it escalates.',
      paragraphsAr: [
        'النوبة (Flare) هي زيادة مؤقتة في نشاط الذئبة، وغالبًا ما تسبقها علامات تحذيرية مثل إجهاد مفاجئ غير معتاد، ارتفاع بسيط في الحرارة، زيادة ألم المفاصل، أو ظهور طفح جلدي جديد.',
        'أفضل طريقة لاكتشاف النوبة مبكرًا هي تدوين أعراضك اليومية بانتظام (عبر ميزة تسجيل الأعراض في التطبيق) لمعرفة المحفّزات التي تتكرر قبل كل نوبة.',
        'عند ملاحظة بداية نوبة: خفّفي مجهودك فورًا، تجنّبي الشمس والتوتر، التزمي بأدويتك، وتواصلي مع طبيبك مبكرًا بدل الانتظار حتى تشتد الأعراض.',
      ],
      paragraphsEn: [
        'A flare is a temporary rise in lupus activity, often preceded by warning signs like unusual fatigue, a mild fever, aching joints, or a new skin rash.',
        'Tracking daily symptoms regularly helps you spot personal patterns and triggers before a flare fully develops.',
        'At the first sign of a flare, scale back your schedule, avoid sun and stress, keep taking prescribed medications, and check in early with your doctor.',
      ],
      takeawaysAr: [
        'سجّلي أعراضك اليومية لتكتشفي محفزاتك الشخصية.',
        'الراحة المبكرة والتواصل السريع مع الطبيب يختصران مدة النوبة.',
        'لا تعدّلي جرعة الكورتيزون بنفسك دون الرجوع للطبيب.',
      ],
      takeawaysEn: [
        'Log daily symptoms to recognize your personal triggers.',
        'Early rest and timely doctor check-ins shorten flares.',
        'Never adjust steroid doses on your own without medical guidance.',
      ],
      categoryAr: 'النوبات والمحفزات',
      categoryEn: 'Flares & Triggers',
      readMinutes: 4,
      sourceName: 'NIH / NIAMS',
      sourceUrl: 'https://www.niams.nih.gov/health-topics/lupus',
      icon: Icons.bolt_rounded,
      accentColor: Color(0xFFE11D48),
    ),
    AwarenessArticleModel(
      id: 'art_sun',
      titleAr: 'دليل الحماية من الشمس والعناية اليومية لبشرة مريضة الذئبة',
      titleEn: 'Sun Protection & Daily Skincare Guide for Lupus',
      summaryAr:
          'لماذا تسبب الشمس نوبات للذئبة؟ وكيف تختارين واقي الشمس والملابس المناسبة؟',
      summaryEn:
          'Why UV light triggers lupus flares and how to choose the right sunscreen and habits.',
      paragraphsAr: [
        'الأشعة فوق البنفسجية (UVA و UVB) قد تحفّز خلايا الجلد لدى مرضى الذئبة لإطلاق إشارات التهاب، مما يسبب طفحًا جلديًا أو حتى نشاطًا عامًا في المفاصل والإجهاد.',
        'اختاري واقي شمس واسع الطيف (Broad-Spectrum) بدرجة حماية SPF 50+ يحتوي على أكسيد الزنك أو ثاني أكسيد التيتانيوم، وضعيه يوميًا حتى في الشتاء أو عند الجلوس قرب النوافذ.',
        'ارتداء ملابس قطنية بأكمام طويلة، قبعة واسعة الحافة، ونظارة شمسية يمنحك حماية مضاعفة مع حرية الاستمتاع بيومك بأمان.',
      ],
      paragraphsEn: [
        'UVA and UVB rays can stimulate skin cells in lupus patients to release inflammatory signals, triggering skin rashes or even systemic joint and fatigue flares.',
        'Choose a broad-spectrum SPF 50+ sunscreen (mineral formulas with zinc oxide or titanium dioxide are great) and apply it daily—even in winter or near windows.',
        'Pair sunscreen with breathable long-sleeved clothing, a wide-brimmed hat, and UV-blocking sunglasses for comfortable everyday protection.',
      ],
      takeawaysAr: [
        'جددي واقي الشمس كل ساعتين عند التواجد بالخارج.',
        'تجنبي الشمس المباشرة من 10 صباحًا حتى 4 عصرًا.',
        'عوضي فيتامين د بالمكملات تحت إشراف الطبيب بدل التعرض للشمس.',
      ],
      takeawaysEn: [
        'Reapply sunscreen every 2 hours when outdoors.',
        'Limit direct sun between 10 AM and 4 PM.',
        'Maintain Vitamin D through supplements rather than sun exposure.',
      ],
      categoryAr: 'الحماية من الشمس',
      categoryEn: 'Sun Protection',
      readMinutes: 3,
      sourceName: 'Mayo Clinic & CDC',
      sourceUrl: 'https://www.mayoclinic.org',
      icon: Icons.wb_sunny_rounded,
      accentColor: Color(0xFFD97706),
    ),
    AwarenessArticleModel(
      id: 'art_pregnancy',
      titleAr: 'الحمل والأمومة بأمان مع الذئبة الحمراء',
      titleEn: 'Safe Pregnancy & Motherhood with Lupus',
      summaryAr:
          'خطوات التخطيط المسبق للحمل ومتى يكون الوقت الأنسب والأكثر أمانًا.',
      summaryEn:
          'Pre-pregnancy planning steps and how to achieve a safe, healthy pregnancy.',
      paragraphsAr: [
        'مع الرعاية الطبية الحديثة، تتمكن أغلب السيدات المصابات بالذئبة الحمراء من الحمل والإنجاب بأمان تام، بشرط التخطيط المسبق مع طبيب الروماتيزم وطبيب النساء.',
        'يُفضّل أن يكون المرض في حالة خمول واستقرار لمدة لا تقل عن 6 أشهر قبل حدوث الحمل، مع مراجعة جميع الأدوية واستبدال أي دواء غير آمن للحمل ببدائل آمنة مثل الهيدروكسي كلوروكوين الذي يُنصح عادةً بالاستمرار عليه.',
        'المتابعة الدورية بالتحاليل والسونار خلال أشهر الحمل تضمن الاطمئنان المستمر على صحة الأم والجنين.',
      ],
      paragraphsEn: [
        'With modern medical care, most women with lupus can have safe, successful pregnancies when planned ahead with both a rheumatologist and an obstetrician.',
        'Doctors recommend that lupus remain quiet (in remission) for at least 6 months before conception, adjusting any pregnancy-unsafe meds while typically continuing Hydroxychloroquine.',
        'Regular checkups and lab monitoring throughout pregnancy keep both mother and baby healthy and supported.',
      ],
      takeawaysAr: [
        'خطّطي للحمل مسبقًا بعد استقرار الحالة لمدة 6 أشهر.',
        'لا توقفي البلاكونيل أثناء الحمل دون استشارة طبيبك.',
        'التنسيق بين طبيب الروماتيزم وطبيب النساء هو سر الأمان.',
      ],
      takeawaysEn: [
        'Plan pregnancy after at least 6 months of stable remission.',
        'Do not stop Hydroxychloroquine during pregnancy without doctor advice.',
        'Coordinated rheumatology and OB-GYN care ensures safety.',
      ],
      categoryAr: 'الحمل والأسرة',
      categoryEn: 'Pregnancy & Family',
      readMinutes: 4,
      sourceName: 'NHS & American College of Rheumatology',
      sourceUrl: 'https://www.nhs.uk/conditions/lupus/',
      icon: Icons.family_restroom_rounded,
      accentColor: Color(0xFFDB2777),
    ),
  ];

  // ── 7. Interactive Myths vs Facts ─────────────────────────────────────────
  final List<MythFactModel> mythsAndFacts = const [
    MythFactModel(
      id: 'mf_1',
      mythAr: 'الذئبة الحمراء مرض معدي ينتقل بالاختلاط.',
      mythEn: 'Lupus is contagious and spreads through contact.',
      factAr:
          'خطأ تمامًا! الذئبة مرض مناعي ذاتي غير معدي على الإطلاق، ولا يمكن أن ينتقل من شخص لآخر بأي شكل.',
      factEn:
          'Completely false! Lupus is an autoimmune condition and cannot spread from person to person in any way.',
      sourceName: 'Lupus Foundation of America',
    ),
    MythFactModel(
      id: 'mf_2',
      mythAr: 'مريضة الذئبة لا تستطيع الزواج أو الإنجاب.',
      mythEn: 'Women with lupus cannot marry or have children.',
      factAr:
          'حقيقة مطمئنة: معظم مريضات الذئبة يتزوجن وينجبن أطفالًا أصحاء بأمان عند التخطيط المسبق مع الطبيب خلال فترة استقرار المرض.',
      factEn:
          'Reassuring fact: Most women with lupus marry and have healthy babies safely with pre-pregnancy planning during remission.',
      sourceName: 'NHS & ACR',
    ),
    MythFactModel(
      id: 'mf_3',
      mythAr: 'بمجرد تحسّن الأعراض يمكن إيقاف الأدوية فورًا.',
      mythEn: 'Once symptoms improve, you can stop medications right away.',
      factAr:
          'التحسّن يعني أن الدواء يؤدي دوره بنجاح! إيقاف العلاج فجأة دون خطة الطبيب قد يسبب انتكاسة ونوبة قوية.',
      factEn:
          'Feeling better means your medication is working! Stopping abruptly without medical guidance can trigger a serious flare.',
      sourceName: 'Mayo Clinic',
    ),
    MythFactModel(
      id: 'mf_4',
      mythAr: 'الذئبة مجرد حساسية أو طفح جلدي بسيط.',
      mythEn: 'Lupus is just a mild skin rash or allergy.',
      factAr:
          'الذئبة الجهازية حالة مناعية قد تؤثر على الطاقة والمفاصل وأعضاء داخلية؛ وحتى لو بدا المظهر الخارجي طبيعيًا، قد يشعر المريض بإجهاد حقيقي يحتاج لتفهّم ودعم.',
      factEn:
          'Systemic lupus can affect energy, joints, and internal organs; even when someone looks fine outside, invisible fatigue is very real.',
      sourceName: 'NIH / NIAMS',
    ),
    MythFactModel(
      id: 'mf_5',
      mythAr: 'ممارسة أي رياضة ممنوعة تمامًا على مريض الذئبة.',
      mythEn: 'All exercise is strictly forbidden for lupus patients.',
      factAr:
          'الرياضة الخفيفة المنتظمة (كالمشي والتمدد والسباحة) في الأيام المستقرة تقوّي المفاصل وتحسّن المزاج وتقلل الإجهاد، مع تجنب الإرهاق الشديد.',
      factEn:
          'Gentle, low-impact exercise (walking, stretching, swimming) on stable days strengthens joints, boosts mood, and eases fatigue.',
      sourceName: 'CDC & Lupus UK',
    ),
    MythFactModel(
      id: 'mf_6',
      mythAr: 'الجلوس في الشمس ضروري لمريضة الذئبة للحصول على فيتامين د.',
      mythEn: 'Sunbathing is good for lupus patients to get Vitamin D.',
      factAr:
          'أشعة الشمس المباشرة من أقوى محفّزات نوبات الذئبة! الأفضل حماية الجلد بواقي الشمس وتعويض فيتامين د بالمكملات تحت إشراف الطبيب.',
      factEn:
          'Direct UV sunlight is a major flare trigger! Protect your skin with SPF 50+ and get Vitamin D safely through supplements.',
      sourceName: 'Lupus Foundation of America',
    ),
  ];

  // ── 8. Shareable Messages to Family & Friends ─────────────────────────────
  late final List<ShareableLupusMessageModel> _shareableMessages = [
    ..._seedShareableMessages,
  ];

  List<ShareableLupusMessageModel> get shareableMessages =>
      List.unmodifiable(_shareableMessages);

  void addPositiveMessage({
    required String tag,
    required String text,
    required List<Color> lightGradient,
    required List<Color> darkGradient,
    required IconData icon,
  }) {
    final msg = ShareableLupusMessageModel(
      id: 'user_msg_${DateTime.now().millisecondsSinceEpoch}',
      tagAr: tag.trim(),
      tagEn: tag.trim(),
      textAr: text.trim(),
      textEn: text.trim(),
      lightGradient: lightGradient,
      darkGradient: darkGradient,
      icon: icon,
    );
    _shareableMessages.insert(0, msg);
    notifyListeners();
  }

  static const List<ShareableLupusMessageModel> _seedShareableMessages = [
    ShareableLupusMessageModel(
      id: 'msg_1',
      tagAr: 'لأهلي وأحبابي ❤️',
      tagEn: 'For My Family ❤️',
      textAr:
          'لما بتطمنوا عليا كل يوم، ده بالنسبالي أكبر دعم.\nمحبتكم هي الدوا اللي مش بيتباع ❤️',
      textEn:
          'Checking in on me every day means the world to me.\nYour love is the medicine money can never buy ❤️',
      lightGradient: [Color(0xFFFCE7F3), Color(0xFFF3E8FF)],
      darkGradient: [Color(0xFF3B1938), Color(0xFF231D4B)],
      icon: Icons.favorite_rounded,
    ),
    ShareableLupusMessageModel(
      id: 'msg_2',
      tagAr: 'عن التعب غير المرئي 💜',
      tagEn: 'About Invisible Fatigue 💜',
      textAr:
          'مش كل تعب باين على وشّي.\nفي أيام ببقى كويسة، وفي أيام جسمي بيحارب نفسه.\nوجودك جنبي مش بس بيهوّن… ده بيقوّيني 💜',
      textEn:
          "Not every pain shows on my face.\nSome days I feel great, and some days my body is fighting itself.\nHaving you beside me doesn't just comfort me… it makes me stronger 💜",
      lightGradient: [Color(0xFFEDE9FE), Color(0xFFE0E7FF)],
      darkGradient: [Color(0xFF271E54), Color(0xFF181C39)],
      icon: Icons.auto_awesome_rounded,
    ),
    ShareableLupusMessageModel(
      id: 'msg_3',
      tagAr: 'لصحابي المقربين 🤍',
      tagEn: 'For Close Friends 🤍',
      textAr:
          'لو اعتذرت عن خروجة فجأة، ده مش عشان مش عايزة أشوفكم… ده بس عشان طاقتي خلصت النهاردة ومحتاجة أرتاح عشان أرجعلكم تاني 🤍',
      textEn:
          "If I cancel plans last minute, it's never because I don't want to see you—it just means my energy ran out today and I need rest to bounce back 🤍",
      lightGradient: [Color(0xFFE0F2FE), Color(0xFFEDE9FE)],
      darkGradient: [Color(0xFF132D46), Color(0xFF231D4B)],
      icon: Icons.people_alt_rounded,
    ),
    ShareableLupusMessageModel(
      id: 'msg_4',
      tagAr: 'توضيح بسيط عن الذئبة 🌸',
      tagEn: 'A Gentle Note About Lupus 🌸',
      textAr:
          'الذئبة الحمراء مش معدية ومش ضعف مني؛ هي بس رحلة بتحتاج صبر، راحة في وقتها، وشوية حنية وتفهّم من الناس اللي بحبهم 🌸',
      textEn:
          "Lupus isn't contagious and it isn't weakness—it's simply a journey that asks for patience, timely rest, and kindness from the people I love 🌸",
      lightGradient: [Color(0xFFFEF3C7), Color(0xFFFCE7F3)],
      darkGradient: [Color(0xFF3A2A1A), Color(0xFF2D1938)],
      icon: Icons.spa_rounded,
    ),
    ShareableLupusMessageModel(
      id: 'msg_5',
      tagAr: 'شكر وامتنان ✨',
      tagEn: 'Gratitude & Thanks ✨',
      textAr:
          'شكرًا إنك بتسمعني من غير ما تحكم، وإنك بتفكرني أرتاح وآخد دوايا في ميعاده… وجودك في حياتي نعمة كبيرة ✨',
      textEn:
          'Thank you for listening without judgment and reminding me to rest and take my meds on time… having you in my life is a true blessing ✨',
      lightGradient: [Color(0xFFDCFCE7), Color(0xFFE0F2FE)],
      darkGradient: [Color(0xFF14352A), Color(0xFF152940)],
      icon: Icons.volunteer_activism_rounded,
    ),
  ];

  // ── 9. Curated Lupus Drugs Guide + Live OpenFDA Search ────────────────────
  String _drugSearchQuery = '';
  bool _isSearchingFda = false;
  bool _fdaHasError = false;
  bool _hasRunFdaSearch = false;
  List<DrugInfoModel> _fdaResults = const [];

  String get drugSearchQuery => _drugSearchQuery;
  bool get isSearchingFda => _isSearchingFda;
  bool get fdaHasError => _fdaHasError;
  bool get hasRunFdaSearch => _hasRunFdaSearch;
  List<DrugInfoModel> get fdaResults => List.unmodifiable(_fdaResults);

  void setDrugSearchQuery(String query) {
    if (_drugSearchQuery == query) return;
    _drugSearchQuery = query;
    if (query.trim().isEmpty) {
      _fdaResults = const [];
      _fdaHasError = false;
      _hasRunFdaSearch = false;
    }
    notifyListeners();
  }

  List<DrugInfoModel> get filteredLocalDrugs {
    return lupusDrugs.where((d) => d.matchesQuery(_drugSearchQuery)).toList();
  }

  Future<void> searchOpenFda([String? overrideQuery]) async {
    final q = (overrideQuery ?? _drugSearchQuery).trim();
    if (q.isEmpty) return;

    _isSearchingFda = true;
    _fdaHasError = false;
    _hasRunFdaSearch = true;
    notifyListeners();

    try {
      final results = await OpenFdaDrugService.instance.searchDrugs(q);
      _fdaResults = results;
    } catch (_) {
      _fdaResults = const [];
      _fdaHasError = true;
    } finally {
      _isSearchingFda = false;
      notifyListeners();
    }
  }

  final List<DrugInfoModel> lupusDrugs = const [
    DrugInfoModel(
      id: 'drug_hcq',
      nameAr: 'هيدروكسي كلوروكوين (بلاكونيل / هيدروكوين)',
      nameEn: 'Hydroxychloroquine (Plaquenil)',
      scientificName: 'Hydroxychloroquine Sulfate',
      categoryAr: 'معدّل للمناعة (أساسي)',
      categoryEn: 'Antimalarial / Core Immunomodulator',
      roleAr:
          'حجر الأساس لعلاج الذئبة الحمراء؛ يقلل تكرار النوبات، يخفف آلام المفاصل والطفح الجلدي، ويحمي الأعضاء على المدى الطويل.',
      roleEn:
          'The cornerstone lupus treatment; reduces flare frequency, eases joint pain and rashes, and offers long-term organ protection.',
      precautionsAr: [
        'فحص قاع العين (شبكية العين) عند طبيب العيون دوريًا كل سنة بعد أول 5 سنوات من الاستخدام.',
        'لا توقفي الدواء فجأة حتى مع تحسن الأعراض — فوائده وقائية ومستمرة.',
        'أبلغي طبيبك فورًا عند ملاحظة أي تشوش أو تغيّر في الرؤية.',
      ],
      precautionsEn: [
        'Schedule regular eye/retinal exams (yearly after 5 years of use, or sooner if advised).',
        'Never stop abruptly even when feeling well—its protective benefit is ongoing.',
        'Report any blurred vision or visual changes to your doctor promptly.',
      ],
      sideEffectsAr: [
        'اضطراب خفيف بالمعدة أو غثيان في البداية (يقل عند تناوله مع الأكل).',
        'تغميق طفيف بالجلد أحيانًا مع الشمس.',
      ],
      sideEffectsEn: [
        'Mild stomach upset or nausea initially (eased by taking with food).',
        'Occasional mild skin darkening with sun exposure.',
      ],
      howToTakeAr: 'يُفضّل تناوله مع وجبة أو كوب لبن لتقليل اضطراب المعدة.',
      howToTakeEn: 'Best taken with food or milk to minimize stomach upset.',
      pregnancyInfoAr:
          'يُعد آمنًا بشكل عام أثناء الحمل والرضاعة، وغالبًا ما ينصح الأطباء بالاستمرار عليه لمنع نوبات الذئبة.',
      pregnancyInfoEn:
          'Generally considered safe during pregnancy and breastfeeding; rheumatologists usually recommend continuing it.',
      safetyLevel: DrugSafetyLevel.coreLupus,
      sourceName: 'Lupus Foundation of America & ACR',
      accentColor: Color(0xFF7C3AED),
    ),
    DrugInfoModel(
      id: 'drug_prednisolone',
      nameAr: 'بريدنيزولون (هوستاكورتين / سولوبريد)',
      nameEn: 'Prednisolone (Hostacortin / Solupred)',
      scientificName: 'Prednisolone / Corticosteroid',
      categoryAr: 'كورتيزون مضاد للالتهاب',
      categoryEn: 'Corticosteroid',
      roleAr:
          'يعمل بسرعة كبيرة على تهدئة الالتهابات الحادة والسيطرة على نوبات الذئبة في المفاصل أو الكلى أو الجلد.',
      roleEn:
          'Works rapidly to calm acute inflammation and control lupus flares affecting joints, skin, or kidneys.',
      precautionsAr: [
        'ممنوع تمامًا إيقاف الكورتيزون فجأة! يجب تقليل الجرعة تدريجيًا (Tapering) حسب جدول الطبيب.',
        'قلّلي الملح والسكريات في أكلك لتجنب احتباس السوائل وارتفاع الضغط أو السكر.',
        'احرصي على الكالسيوم وفيتامين د لحماية العظام مع الاستخدام الطويل.',
      ],
      precautionsEn: [
        'NEVER stop steroids suddenly! Always taper doses gradually under medical supervision.',
        'Limit salt and excess sugar to reduce fluid retention, blood pressure, or blood sugar spikes.',
        'Monitor bone health with Calcium and Vitamin D during longer courses.',
      ],
      sideEffectsAr: [
        'زيادة الشهية أو احتباس السوائل (انتفاخ بسيط بالوجه).',
        'أرق أو تقلب مزاج مؤقت مع الجرعات العالية.',
        'حموضة بالمعدة عند أخذه على معدة فارغة.',
      ],
      sideEffectsEn: [
        'Increased appetite or fluid retention.',
        'Temporary insomnia or mood shifts on higher doses.',
        'Stomach irritation if taken on an empty stomach.',
      ],
      howToTakeAr:
          'يُؤخذ عادةً صباحًا بعد الفطار لتقليل الأرق وحماية المعدة.',
      howToTakeEn:
          'Usually taken in the morning after breakfast to protect the stomach and reduce insomnia.',
      pregnancyInfoAr:
          'يمكن استخدامه بجرعات محددة تحت إشراف طبيب الروماتيزم عند الحاجة أثناء الحمل.',
      pregnancyInfoEn:
          'Can be used at carefully monitored doses during pregnancy if needed under doctor supervision.',
      safetyLevel: DrugSafetyLevel.supervised,
      sourceName: 'Mayo Clinic & NHS',
      accentColor: Color(0xFF0891B2),
    ),
    DrugInfoModel(
      id: 'drug_azathioprine',
      nameAr: 'أزاثيوبرين (إميوران)',
      nameEn: 'Azathioprine (Imuran)',
      scientificName: 'Azathioprine',
      categoryAr: 'مثبّط للمناعة',
      categoryEn: 'Immunosuppressant',
      roleAr:
          'يهدئ نشاط الجهاز المناعي في الحالات المتوسطة والشديدة ويساعد على تقليل الحاجة لجرعات عالية من الكورتيزون.',
      roleEn:
          'Calms an overactive immune system in moderate-to-severe lupus and helps reduce steroid doses.',
      precautionsAr: [
        'يلزم متابعة صورة الدم الكاملة (CBC) ووظائف الكبد بانتظام.',
        'الوقاية من العدوى وغسل اليدين وتجنب المخالطة المباشرة للمرضى بنزلات عدوى شديدة.',
        'الالتزام بواقي الشمس اليومي.',
      ],
      precautionsEn: [
        'Requires regular CBC and liver function lab monitoring.',
        'Practice good infection prevention and report fevers or persistent sore throats.',
        'Maintain daily sun protection.',
      ],
      sideEffectsAr: [
        'غثيان بسيط في الأسابيع الأولى.',
        'انخفاض مؤقت في كرات الدم البيضاء (يُكتشف بالتحليل الدوري).',
      ],
      sideEffectsEn: [
        'Mild nausea during the first few weeks.',
        'Possible drop in white blood cell counts (monitored via regular labs).',
      ],
      howToTakeAr: 'يُؤخذ بعد الأكل مع كوب ماء كامل.',
      howToTakeEn: 'Take after meals with a full glass of water.',
      pregnancyInfoAr:
          'يُعد من مثبطات المناعة التي يمكن استخدامها بأمان نسبي أثناء الحمل تحت إشراف الطبيب.',
      pregnancyInfoEn:
          'One of the immunosuppressants considered relatively safe during pregnancy under specialist guidance.',
      safetyLevel: DrugSafetyLevel.supervised,
      sourceName: 'NIH/NIAMS & ACR',
      accentColor: Color(0xFF059669),
    ),
    DrugInfoModel(
      id: 'drug_mmf',
      nameAr: 'ميكوفينولات (سيلسيبت / مايكوفين)',
      nameEn: 'Mycophenolate (CellCept)',
      scientificName: 'Mycophenolate Mofetil',
      categoryAr: 'مثبّط للمناعة (حماية الكلى)',
      categoryEn: 'Immunosuppressant (Kidney Care)',
      roleAr:
          'دواء فعّال جدًا خاصة في حالات الذئبة الكلوية (Lupus Nephritis) والالتهابات المناعية الشديدة.',
      roleEn:
          'Highly effective immunosuppressant, especially for lupus nephritis and systemic organ inflammation.',
      precautionsAr: [
        'تحذير مهم جدًا: غير آمن أثناء الحمل — يجب استبداله قبل التخطيط للحمل بـ 6 أسابيع على الأقل تحت إشراف الطبيب.',
        'متابعة دورية لصورة الدم ووظائف الكلى والكبد.',
        'تجنب التطعيمات الحية دون استشارة الطبيب.',
      ],
      precautionsEn: [
        'Critical warning: NOT safe during pregnancy—must be switched at least 6 weeks before trying to conceive.',
        'Regular blood count, kidney, and liver monitoring required.',
        'Avoid live vaccines unless cleared by your doctor.',
      ],
      sideEffectsAr: [
        'اضطراب بالمعدة أو إسهال خفيف أحيانًا.',
        'زيادة القابلية للعدوى البسيطة.',
      ],
      sideEffectsEn: [
        'Stomach discomfort or mild diarrhea.',
        'Slightly increased susceptibility to infections.',
      ],
      howToTakeAr:
          'يُؤخذ بانتظام كل 12 ساعة، وتجنبي أخذه في نفس لحظة مضادات الحموضة أو مكملات الحديد/الكالسيوم.',
      howToTakeEn:
          'Take consistently every 12 hours; separate from antacids and iron/calcium supplements.',
      pregnancyInfoAr:
          'ممنوع أثناء الحمل والرضاعة — يجب التبديل لبديل آمن قبل التخطيط للحمل.',
      pregnancyInfoEn:
          'Contraindicated in pregnancy and breastfeeding; switch to a safe alternative before conceiving.',
      safetyLevel: DrugSafetyLevel.caution,
      sourceName: 'American College of Rheumatology & FDA',
      accentColor: Color(0xFFE11D48),
    ),
    DrugInfoModel(
      id: 'drug_mtx',
      nameAr: 'ميثوتريكسات (Methotrexate)',
      nameEn: 'Methotrexate',
      scientificName: 'Methotrexate',
      categoryAr: 'مثبّط للمناعة (المفاصل والجلد)',
      categoryEn: 'Immunosuppressant (Joints & Skin)',
      roleAr:
          'يساعد بفعالية في تهدئة التهاب المفاصل والطفح الجلدي المقاوم عند مرضى الذئبة.',
      roleEn:
          'Helps control persistent joint inflammation and skin symptoms in lupus.',
      precautionsAr: [
        'يُؤخذ مرة واحدة فقط في الأسبوع (وليس يوميًا!) — التزمي باليوم المحدد أسبوعيًا.',
        'يُؤخذ معه حمض الفوليك في باقي الأيام لتقليل الأعراض الجانبية.',
        'غير آمن أثناء الحمل؛ يجب إيقافه قبل التخطيط للحمل بـ 3 أشهر على الأقل.',
      ],
      precautionsEn: [
        'Taken ONCE WEEKLY only (NEVER daily!) — stick strictly to your chosen day.',
        'Pair with Folic Acid on other days as prescribed to reduce side effects.',
        'Not safe during pregnancy; stop at least 3 months before trying to conceive.',
      ],
      sideEffectsAr: [
        'إرهاق أو غثيان بسيط في يوم الجرعة.',
        'قرح فم بسيطة (يخففها حمض الفوليك).',
      ],
      sideEffectsEn: [
        'Mild fatigue or nausea on dose day.',
        'Occasional mouth sores (helped by Folic Acid).',
      ],
      howToTakeAr: 'جرعة واحدة أسبوعيًا في نفس اليوم، حسب وصف الطبيب.',
      howToTakeEn: 'Single weekly dose on the same day each week as prescribed.',
      pregnancyInfoAr: 'ممنوع تمامًا أثناء الحمل والرضاعة.',
      pregnancyInfoEn: 'Strictly contraindicated during pregnancy and nursing.',
      safetyLevel: DrugSafetyLevel.caution,
      sourceName: 'NHS & Mayo Clinic',
      accentColor: Color(0xFFD97706),
    ),
    DrugInfoModel(
      id: 'drug_vitamins',
      nameAr: 'فيتامين د3 + كالسيوم + حمض الفوليك',
      nameEn: 'Vitamin D3, Calcium & Folic Acid',
      scientificName: 'Supportive Supplements',
      categoryAr: 'مكملات داعمة',
      categoryEn: 'Supportive Supplements',
      roleAr:
          'تعوض نقص فيتامين د الناتج عن تجنب الشمس، وتحمي العظام خصوصًا مع الكورتيزون.',
      roleEn:
          'Compensates for Vitamin D deficiency from sun avoidance and protects bones, especially alongside steroids.',
      precautionsAr: [
        'لا تتجاوزي الجرعة الموصوفة بدون تحليل فيتامين د.',
        'افصلي بين الكالسيوم وبعض الأدوية (مثل الحديد أو سيلسيبت) بساعتين.',
      ],
      precautionsEn: [
        'Avoid megadoses without checking your Vitamin D blood level.',
        'Separate Calcium from iron or Mycophenolate by at least 2 hours.',
      ],
      sideEffectsAr: ['آمنة جدًا عند الالتزام بالجرعة اليومية الموصوفة.'],
      sideEffectsEn: ['Very well tolerated when taken at recommended doses.'],
      howToTakeAr: 'فيتامين د3 يُمتص أفضل مع وجبة تحتوي على دهون صحية.',
      howToTakeEn: 'Vitamin D3 absorbs best alongside a meal with healthy fats.',
      pregnancyInfoAr: 'آمنة ومهمة جدًا أثناء الحمل بالجرعات التي يحددها الطبيب.',
      pregnancyInfoEn: 'Safe and important during pregnancy at doctor-guided doses.',
      safetyLevel: DrugSafetyLevel.supportive,
      sourceName: 'Lupus Foundation of America',
      accentColor: Color(0xFF16A34A),
    ),
    DrugInfoModel(
      id: 'drug_pain',
      nameAr: 'المسكنات (باراسيتامول مقابل مضادات الالتهاب NSAIDs)',
      nameEn: 'Pain Relievers (Paracetamol vs NSAIDs)',
      scientificName: 'Paracetamol / Ibuprofen / Naproxen',
      categoryAr: 'مسكنات الألم',
      categoryEn: 'Pain Relief',
      roleAr:
          'الباراسيتامول (مثل بنادول) هو الخيار الأكثر أمانًا للألم الخفيف، بينما مضادات الالتهاب (إيبوبروفين، كيتوفان، فولتارين) تحتاج حذرًا شديدًا لمرضى الذئبة.',
      roleEn:
          'Paracetamol (acetaminophen) is generally safest for mild pain, while NSAIDs (ibuprofen, diclofenac) require strict caution in lupus.',
      precautionsAr: [
        'تجنبي الإفراط في مضادات الالتهاب (NSAIDs) خاصة لو عندك أي تأثر في الكلى أو بتاخدي كورتيزون.',
        'مضادات الالتهاب قد ترفع الضغط أو تسبب قرحة معدة.',
        'استشيري طبيبك دائمًا قبل أخذ أي مسكن قوي بشكل متكرر.',
      ],
      precautionsEn: [
        'Avoid frequent NSAIDs especially with kidney involvement or while on steroids.',
        'NSAIDs can raise blood pressure or irritate the stomach.',
        'Always consult your doctor before taking strong painkillers regularly.',
      ],
      sideEffectsAr: [
        'حموضة أو ألم بالمعدة مع الـ NSAIDs.',
        'تأثير على وظائف الكلى مع الاستخدام العشوائي المتكرر.',
      ],
      sideEffectsEn: [
        'Stomach irritation or heartburn with NSAIDs.',
        'Potential kidney strain with frequent unmonitored use.',
      ],
      howToTakeAr: 'عند الحاجة لمسكن بسيط، يُفضل الباراسيتامول بالجرعة الآمنة.',
      howToTakeEn: 'For mild occasional pain, Paracetamol at standard doses is preferred.',
      pregnancyInfoAr:
          'الباراسيتامول آمن عند اللزوم، بينما تُمنع مضادات الالتهاب NSAIDs في الثلث الأخير من الحمل.',
      pregnancyInfoEn:
          'Paracetamol is generally safe when needed; NSAIDs are avoided in late pregnancy.',
      safetyLevel: DrugSafetyLevel.caution,
      sourceName: 'CDC & Mayo Clinic',
      accentColor: Color(0xFFEA580C),
    ),
  ];
}
