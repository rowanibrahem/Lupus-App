import 'package:flutter/material.dart';
import 'package:lupus_app/features/care_store/data/models/care_product_model.dart';

class CareStoreViewModel extends ChangeNotifier {
  CareStoreViewModel._();

  static final CareStoreViewModel instance = CareStoreViewModel._();

  String _searchQuery = '';
  CareProductCategory _selectedCategory = CareProductCategory.all;
  final List<CareCartItemModel> _cart = [];

  String get searchQuery => _searchQuery;
  CareProductCategory get selectedCategory => _selectedCategory;
  List<CareCartItemModel> get cart => List.unmodifiable(_cart);

  int get cartItemCount =>
      _cart.fold<int>(0, (sum, item) => sum + item.quantity);

  double get cartTotal =>
      _cart.fold<double>(0, (sum, item) => sum + item.lineTotal);

  double get cartTotalSavings =>
      _cart.fold<double>(0, (sum, item) => sum + item.lineSavings);

  void setSearchQuery(String q) {
    if (_searchQuery == q) return;
    _searchQuery = q;
    notifyListeners();
  }

  void setCategory(CareProductCategory cat) {
    if (_selectedCategory == cat) return;
    _selectedCategory = cat;
    notifyListeners();
  }

  void addToCart(CareProductModel product) {
    final idx = _cart.indexWhere((c) => c.product.id == product.id);
    if (idx != -1) {
      _cart[idx] = _cart[idx].copyWith(quantity: _cart[idx].quantity + 1);
    } else {
      _cart.add(CareCartItemModel(product: product, quantity: 1));
    }
    notifyListeners();
  }

  void addBundleToCart(CareBundleModel bundle) {
    for (final pid in bundle.productIds) {
      final prod = getById(pid);
      if (prod != null) addToCart(prod);
    }
  }

  void updateQuantity(String productId, int delta) {
    final idx = _cart.indexWhere((c) => c.product.id == productId);
    if (idx == -1) return;
    final nextQty = _cart[idx].quantity + delta;
    if (nextQty <= 0) {
      _cart.removeAt(idx);
    } else {
      _cart[idx] = _cart[idx].copyWith(quantity: nextQty);
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  CareProductModel? getById(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<CareProductModel> get filteredProducts {
    return products.where((p) {
      final matchesCat = _selectedCategory == CareProductCategory.all ||
          p.category == _selectedCategory;
      return matchesCat && p.matchesQuery(_searchQuery);
    }).toList();
  }

  // ── Curated Monthly Bundles ───────────────────────────────────────────────
  final List<CareBundleModel> bundles = const [
    CareBundleModel(
      id: 'bnd_sun',
      titleAr: 'باقة الحماية القصوى من الشمس ☀️',
      titleEn: 'Ultimate Sun Shield Bundle ☀️',
      descAr: 'واقي شمس طبي SPF 50+ + مرطب مهدئ للبشرة الحساسة + قبعة UPF 50+',
      descEn: 'SPF 50+ Medical Sunblock + Calming Moisturizer + UPF 50+ Hat',
      productIds: ['cp_laroche', 'cp_cerave', 'cp_hat'],
      originalPriceEgp: 1580,
      bundlePriceEgp: 1180,
      accentColor: Color(0xFFD97706),
      icon: Icons.wb_sunny_rounded,
    ),
    CareBundleModel(
      id: 'bnd_steroid',
      titleAr: 'باقة دعم العظام مع الكورتيزون 💪',
      titleEn: 'Steroid & Bone Support Pack 💪',
      descAr: 'فيتامين د3 5000 وحدة + كالسيوم مدعّم + أوميجا 3 مضاد للالتهاب',
      descEn: 'Vitamin D3 5000 IU + Calcium Complex + Anti-inflammatory Omega-3',
      productIds: ['cp_vitd', 'cp_calcium', 'cp_omega'],
      originalPriceEgp: 610,
      bundlePriceEgp: 465,
      accentColor: Color(0xFF059669),
      icon: Icons.health_and_safety_rounded,
    ),
  ];

  // ── Curated Lupus-Safe Partner Products ───────────────────────────────────
  final List<CareProductModel> products = const [
    CareProductModel(
      id: 'cp_laroche',
      nameAr: 'لاروش بوزيه أنثيليوس SPF 50+ فلويد',
      nameEn: 'La Roche-Posay Anthelios UVMune SPF 50+',
      brand: 'La Roche-Posay',
      category: CareProductCategory.sunblock,
      subtitleAr: 'حماية فائقة ضد UVA/UVB للبشرة شديدة الحساسية للشمس',
      subtitleEn: 'Ultra broad-spectrum UVA/UVB shield for photosensitive skin',
      whySafeAr:
          'خالي من العطور والبارابين ومختبر للبشرة المصابة بحساسية الشمس وطفح الفراشة، بقوام خفيف لا يسد المسام.',
      whySafeEn:
          'Fragrance-free, dermatologist-tested for severe photosensitivity and malar rash without clogging pores.',
      highlightsAr: ['SPF 50+ UVA/UVB', 'خالي من العطور', 'مقاوم للتعرق'],
      highlightsEn: ['SPF 50+ UVA/UVB', 'Fragrance-Free', 'Sweat Resistant'],
      originalPriceEgp: 850,
      partnerDiscountPercent: 20,
      promoCode: 'LUPUSSUN20',
      rating: 4.9,
      reviewsCount: 164,
      icon: Icons.wb_sunny_rounded,
      accentColor: Color(0xFFD97706),
    ),
    CareProductModel(
      id: 'cp_bioderma',
      nameAr: 'بيوديرما فوتوديرم ماكس SPF 50+',
      nameEn: 'Bioderma Photoderm MAX Aquafluide SPF 50+',
      brand: 'Bioderma',
      category: CareProductCategory.sunblock,
      subtitleAr: 'واقي شمس طبي خفيف يحمي خلايا الجلد من التهيج',
      subtitleEn: 'Lightweight medical sunscreen protecting skin cells from UV flare',
      whySafeAr:
          'يوفر حماية خلوية مزدوجة من الأشعة فوق البنفسجية ولا يترك طبقة بيضاء أو دهنية.',
      whySafeEn:
          'Provides cellular bioprotection against UV triggers with a clean, non-greasy finish.',
      highlightsAr: ['SPF 50+', 'غير دهني', 'مناسب للطفح'],
      highlightsEn: ['SPF 50+', 'Non-Greasy', 'Rash Friendly'],
      originalPriceEgp: 720,
      partnerDiscountPercent: 20,
      promoCode: 'BIOLUPUS20',
      rating: 4.8,
      reviewsCount: 128,
      icon: Icons.wb_sunny_outlined,
      accentColor: Color(0xFFEA580C),
    ),
    CareProductModel(
      id: 'cp_infinity',
      nameAr: 'إنفينيتي كير جل واقي شمس طبي SPF 50+',
      nameEn: 'Infinity Care Medical Sunblock Gel SPF 50+',
      brand: 'Infinity',
      category: CareProductCategory.sunblock,
      subtitleAr: 'خيار اقتصادي موثوق بحماية طبية يومية عالية',
      subtitleEn: 'Budget-friendly reliable daily medical UV protection',
      whySafeAr:
          'مصمم للاستخدام اليومي المتكرر كل ساعتين بسعر مناسب مع حماية واسعة الطيف.',
      whySafeEn:
          'Formulated for frequent 2-hour reapplication at an accessible price with broad-spectrum cover.',
      highlightsAr: ['سعر اقتصادي', 'SPF 50+', 'لطيف يوميًا'],
      highlightsEn: ['Budget Friendly', 'SPF 50+', 'Daily Gentle'],
      originalPriceEgp: 290,
      partnerDiscountPercent: 25,
      promoCode: 'INFLUPUS25',
      rating: 4.7,
      reviewsCount: 210,
      icon: Icons.shield_outlined,
      accentColor: Color(0xFFF59E0B),
    ),
    CareProductModel(
      id: 'cp_vitd',
      nameAr: 'فيتامين د3 — 5000 وحدة دولية',
      nameEn: 'Vitamin D3 — 5000 IU Softgels',
      brand: 'Limitless / Care+',
      category: CareProductCategory.supplements,
      subtitleAr: 'تعويض آمن لنقص فيتامين د الناتج عن تجنب الشمس',
      subtitleEn: 'Safe Vitamin D replenishment when avoiding direct sunlight',
      whySafeAr:
          'مرضى الذئبة يعانون غالبًا من نقص فيتامين د بسبب الحماية من الشمس؛ يدعم العظام والمناعة المتوازنة.',
      whySafeEn:
          'Lupus patients frequently have low Vitamin D from sun avoidance; supports bone & balanced immunity.',
      highlightsAr: ['30 كبسولة', 'امتصاص عالي', 'دعم للعظام'],
      highlightsEn: ['30 Softgels', 'High Absorption', 'Bone Support'],
      originalPriceEgp: 160,
      partnerDiscountPercent: 15,
      promoCode: 'VITLUPUS15',
      rating: 4.9,
      reviewsCount: 94,
      icon: Icons.medication_rounded,
      accentColor: Color(0xFF059669),
    ),
    CareProductModel(
      id: 'cp_calcium',
      nameAr: 'كالسيوم سترات + فيتامين د3 + ماغنسيوم',
      nameEn: 'Calcium Citrate + Vit D3 + Magnesium',
      brand: 'OsteoCare Partner',
      category: CareProductCategory.supplements,
      subtitleAr: 'حماية أساسية للعظام مع استخدام الكورتيزون',
      subtitleEn: 'Essential bone protection alongside corticosteroid therapy',
      whySafeAr:
          'كالسيوم سترات لطيف على المعدة ولا يسبب إمساكًا، ويدعم كثافة العظام خلال فترات الكورتيزون.',
      whySafeEn:
          'Gentle calcium citrate formula that supports bone density during steroid courses.',
      highlightsAr: ['لطيف للمعدة', 'مناسب مع الكورتيزون', '60 قرص'],
      highlightsEn: ['Gentle on Stomach', 'Steroid Safe', '60 Tablets'],
      originalPriceEgp: 220,
      partnerDiscountPercent: 20,
      promoCode: 'BONELUPUS20',
      rating: 4.8,
      reviewsCount: 76,
      icon: Icons.health_and_safety_outlined,
      accentColor: Color(0xFF0D9488),
    ),
    CareProductModel(
      id: 'cp_omega',
      nameAr: 'أوميجا 3 نقي مضاد للالتهاب (1000 ملغ)',
      nameEn: 'Pure Anti-Inflammatory Omega-3 (1000 mg)',
      brand: 'Nordic / Partner',
      category: CareProductCategory.supplements,
      subtitleAr: 'يدعم صحة المفاصل والقلب ويهدئ الالتهاب',
      subtitleEn: 'Supports joint comfort, heart health & calmer inflammation',
      whySafeAr:
          'الأحماض الدهنية EPA و DHA تساعد في تخفيف تيبّس المفاصل ودعم صحة القلب والأوعية الدموية.',
      whySafeEn:
          'EPA & DHA fatty acids help ease joint stiffness and protect cardiovascular health.',
      highlightsAr: ['EPA + DHA', 'دعم للمفاصل', 'بدون طعم سمك'],
      highlightsEn: ['EPA + DHA', 'Joint Support', 'No Fishy Aftertaste'],
      originalPriceEgp: 230,
      partnerDiscountPercent: 15,
      promoCode: 'OMEGALUPUS15',
      rating: 4.8,
      reviewsCount: 88,
      icon: Icons.water_drop_rounded,
      accentColor: Color(0xFF0284C7),
    ),
    CareProductModel(
      id: 'cp_cerave',
      nameAr: 'كريم مرطب طبي بالسيراميد للبشرة الحساسة',
      nameEn: 'Ceramide Medical Barrier Repair Cream',
      brand: 'CeraVe / Partner',
      category: CareProductCategory.skincare,
      subtitleAr: 'تهدئة فورية للاحمرار والجفاف بدون أي عطور',
      subtitleEn: 'Instant fragrance-free relief for redness and dry skin',
      whySafeAr:
          'يعيد بناء حاجز البشرة بالسيراميد والبانثينول بدون كحول أو عطور مهيّجة لمرضى الذئبة الجلدية.',
      whySafeEn:
          'Restores skin barrier with ceramides & panthenol without alcohol or irritating fragrances.',
      highlightsAr: ['خالي من العطور', 'سيراميد + بانثينول', 'تهدئة فورية'],
      highlightsEn: ['Fragrance-Free', 'Ceramides', 'Soothing'],
      originalPriceEgp: 480,
      partnerDiscountPercent: 15,
      promoCode: 'SKINLUPUS15',
      rating: 4.9,
      reviewsCount: 142,
      icon: Icons.spa_rounded,
      accentColor: Color(0xFF7C3AED),
    ),
    CareProductModel(
      id: 'cp_hat',
      nameAr: 'قبعة حماية من الشمس واسعة الحافة UPF 50+',
      nameEn: 'Wide-Brim UV Protection Hat (UPF 50+)',
      brand: 'SunSafe Wear',
      category: CareProductCategory.protectionGear,
      subtitleAr: 'حماية إضافية للوجه والرقبة في المشاوير النهارية',
      subtitleEn: 'Extra face & neck UV shield for daytime outings',
      whySafeAr:
          'قماش قطني خفيف بتقنية UPF 50+ يحجب 98% من الأشعة فوق البنفسجية بأناقة وراحة.',
      whySafeEn:
          'Breathable UPF 50+ fabric blocks 98% of UV rays comfortably and stylishly.',
      highlightsAr: ['UPF 50+', 'قطن خفيف', 'قابلة للطي'],
      highlightsEn: ['UPF 50+', 'Breathable', 'Foldable'],
      originalPriceEgp: 250,
      partnerDiscountPercent: 20,
      promoCode: 'SUNHAT20',
      rating: 4.7,
      reviewsCount: 53,
      icon: Icons.umbrella_rounded,
      accentColor: Color(0xFFDB2777),
    ),
  ];
}
