import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';

class PharmacyInventoryView extends StatefulWidget {
  const PharmacyInventoryView({super.key});

  @override
  State<PharmacyInventoryView> createState() => _PharmacyInventoryViewState();
}

class _PharmacyInventoryViewState extends State<PharmacyInventoryView> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  PharmacyMedicineCategory _selectedCat = PharmacyMedicineCategory.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _catLabel(AppLocalizations l10n, PharmacyMedicineCategory cat) {
    switch (cat) {
      case PharmacyMedicineCategory.all:
        return l10n.tr('الكل', 'All');
      case PharmacyMedicineCategory.lupusCore:
        return l10n.tr('أدوية الذئبة', 'Lupus');
      case PharmacyMedicineCategory.immunosuppressant:
        return l10n.tr('مناعة', 'Immuno');
      case PharmacyMedicineCategory.supplements:
        return l10n.tr('مكملات', 'Supplements');
      case PharmacyMedicineCategory.painRelief:
        return l10n.tr('مسكنات', 'Pain Relief');
      case PharmacyMedicineCategory.general:
        return l10n.tr('أدوية عامة', 'General');
    }
  }

  String _availLabel(AppLocalizations l10n, MedicineAvailability a) {
    switch (a) {
      case MedicineAvailability.inStock:
        return l10n.tr('متوفر', 'In Stock');
      case MedicineAvailability.lowStock:
        return l10n.tr('كمية محدودة', 'Low Stock');
      case MedicineAvailability.outOfStock:
        return l10n.tr('غير متوفر', 'Out of Stock');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('إدارة الأدوية والمخزون', 'Medicines & Inventory')),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 76),
        child: FloatingActionButton.extended(
          onPressed: () => showAddEditMedicineSheet(context),
          backgroundColor: primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: Text(l10n.tr('إضافة دواء', 'Add Medicine')),
        ),
      ),
      body: AnimatedBuilder(
        animation: PharmacyViewModel.instance,
        builder: (context, _) {
          final vm = PharmacyViewModel.instance;
          final meds = vm.myPharmacy.medicines.where((m) {
            final matchesCat = _selectedCat == PharmacyMedicineCategory.all ||
                m.category == _selectedCat;
            final matchesQuery = m.matchesQuery(_query);
            return matchesCat && matchesQuery;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l10n.tr(
                      'ابحث عن أي دواء بالاسم أو المادة الفعالة...',
                      'Search any medicine by name or ingredient...',
                    ),
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: PharmacyMedicineCategory.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = PharmacyMedicineCategory.values[index];
                    final sel = _selectedCat == cat;
                    return ChoiceChip(
                      selected: sel,
                      showCheckmark: false,
                      selectedColor: primary,
                      backgroundColor: AppColors.lavenderCard(context),
                      label: Text(
                        _catLabel(l10n, cat),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: sel
                              ? Colors.white
                              : AppColors.textPrimary(context),
                        ),
                      ),
                      onSelected: (_) => setState(() => _selectedCat = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: meds.isEmpty
                    ? Center(
                        child: Text(
                          l10n.tr('لا توجد أدوية مطابقة',
                              'No matching medicines'),
                          style: Styles.text12Gray(context),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 150),
                        itemCount: meds.length,
                        itemBuilder: (context, index) {
                          final med = meds[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface(context),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.indigoDark
                                    : AppColors.lightGrayColor,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            med.displayName(l10n.isArabic),
                                            style:
                                                Styles.text14BlackW700(context),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${med.scientificName} • ${med.strength}',
                                            style:
                                                Styles.text11GrayW500(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      l10n.tr(
                                        '${med.priceEgp.toStringAsFixed(0)} ج.م',
                                        '${med.priceEgp.toStringAsFixed(0)} EGP',
                                      ),
                                      style: Styles.text14BlackW700(context)
                                          .copyWith(color: primary),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Wrap(
                                        spacing: 6,
                                        children: MedicineAvailability.values
                                            .map((avail) {
                                          final isSelected =
                                              med.availability == avail;
                                          Color chipColor =
                                              AppColors.successColor;
                                          if (avail ==
                                              MedicineAvailability.lowStock) {
                                            chipColor = AppColors.warningColor;
                                          } else if (avail ==
                                              MedicineAvailability.outOfStock) {
                                            chipColor = AppColors.errorColor;
                                          }
                                          return ChoiceChip(
                                            selected: isSelected,
                                            showCheckmark: false,
                                            visualDensity: VisualDensity.compact,
                                            selectedColor: chipColor,
                                            backgroundColor:
                                                AppColors.softSurface(context),
                                            label: Text(
                                              _availLabel(l10n, avail),
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: isSelected
                                                    ? Colors.white
                                                    : AppColors.textPrimary(
                                                        context),
                                              ),
                                            ),
                                            onSelected: (_) =>
                                                vm.updateMedicineAvailability(
                                                    med.id, avail),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: l10n.tr('تعديل', 'Edit'),
                                      icon: const Icon(Icons.edit_outlined,
                                          size: 20),
                                      onPressed: () => showAddEditMedicineSheet(
                                        context,
                                        existing: med,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: l10n.tr('حذف', 'Delete'),
                                      icon: const Icon(Icons.delete_outline,
                                          size: 20,
                                          color: AppColors.errorColor),
                                      onPressed: () =>
                                          vm.deleteMedicine(med.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> showAddEditMedicineSheet(
  BuildContext context, {
  PharmacyMedicineModel? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AddEditMedicineSheet(existing: existing),
  );
}

class _AddEditMedicineSheet extends StatefulWidget {
  final PharmacyMedicineModel? existing;

  const _AddEditMedicineSheet({this.existing});

  @override
  State<_AddEditMedicineSheet> createState() => _AddEditMedicineSheetState();
}

class _AddEditMedicineSheetState extends State<_AddEditMedicineSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameArCtrl;
  late final TextEditingController _nameEnCtrl;
  late final TextEditingController _sciCtrl;
  late final TextEditingController _strengthCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _altCtrl;
  late PharmacyMedicineCategory _category;
  late MedicineAvailability _availability;
  late bool _requiresRx;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameArCtrl = TextEditingController(text: e?.nameAr ?? '');
    _nameEnCtrl = TextEditingController(text: e?.nameEn ?? '');
    _sciCtrl = TextEditingController(text: e?.scientificName ?? '');
    _strengthCtrl = TextEditingController(text: e?.strength ?? '');
    _priceCtrl = TextEditingController(
      text: e != null ? e.priceEgp.toStringAsFixed(0) : '',
    );
    _altCtrl = TextEditingController(text: e?.alternativeAr ?? '');
    _category = e?.category ?? PharmacyMedicineCategory.general;
    _availability = e?.availability ?? MedicineAvailability.inStock;
    _requiresRx = e?.requiresPrescription ?? false;
  }

  @override
  void dispose() {
    _nameArCtrl.dispose();
    _nameEnCtrl.dispose();
    _sciCtrl.dispose();
    _strengthCtrl.dispose();
    _priceCtrl.dispose();
    _altCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    final nameAr = _nameArCtrl.text.trim();
    final nameEn =
        _nameEnCtrl.text.trim().isEmpty ? nameAr : _nameEnCtrl.text.trim();

    final med = PharmacyMedicineModel(
      id: widget.existing?.id ??
          'm_${DateTime.now().millisecondsSinceEpoch}',
      nameAr: nameAr,
      nameEn: nameEn,
      scientificName: _sciCtrl.text.trim().isEmpty ? nameEn : _sciCtrl.text.trim(),
      strength: _strengthCtrl.text.trim().isEmpty
          ? '1 عبوة'
          : _strengthCtrl.text.trim(),
      priceEgp: double.tryParse(_priceCtrl.text.trim()) ?? 0,
      availability: _availability,
      category: _category,
      requiresPrescription: _requiresRx,
      alternativeAr:
          _altCtrl.text.trim().isEmpty ? null : _altCtrl.text.trim(),
      alternativeEn:
          _altCtrl.text.trim().isEmpty ? null : _altCtrl.text.trim(),
    );

    PharmacyViewModel.instance.addOrUpdateMedicine(med);
    final msg = l10n.tr(
      'تم حفظ الدواء وظهر الآن للمرضى في صفحة الصيدلية',
      'Medicine saved and now visible to patients',
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final categories = PharmacyMedicineCategory.values
        .where((c) => c != PharmacyMedicineCategory.all)
        .toList();

    String catName(PharmacyMedicineCategory c) {
      switch (c) {
        case PharmacyMedicineCategory.all:
          return '';
        case PharmacyMedicineCategory.lupusCore:
          return l10n.tr('أدوية الذئبة', 'Lupus');
        case PharmacyMedicineCategory.immunosuppressant:
          return l10n.tr('مناعة', 'Immuno');
        case PharmacyMedicineCategory.supplements:
          return l10n.tr('مكملات', 'Supplements');
        case PharmacyMedicineCategory.painRelief:
          return l10n.tr('مسكنات', 'Pain Relief');
        case PharmacyMedicineCategory.general:
          return l10n.tr('أدوية عامة', 'General');
      }
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existing == null
                    ? l10n.tr('إضافة دواء جديد للصيدلية', 'Add New Medicine')
                    : l10n.tr('تعديل بيانات الدواء', 'Edit Medicine'),
                style: Styles.text16BlackW700(context),
              ),
              const SizedBox(height: 14),
              LabelTextFormField(
                controller: _nameArCtrl,
                label: l10n.tr('اسم الدواء (عربي)', 'Medicine Name (AR)'),
                hintText: l10n.tr('مثال: بنادول إكسترا / بلاكونيل',
                    'e.g. Panadol Extra / Plaquenil'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.tr('أدخل اسم الدواء', 'Enter medicine name')
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LabelTextFormField(
                      controller: _nameEnCtrl,
                      label: l10n.tr('الاسم (إنجليزي)', 'Name (EN)'),
                      hintText: 'Panadol Extra',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LabelTextFormField(
                      controller: _priceCtrl,
                      label: l10n.tr('السعر (ج.م)', 'Price (EGP)'),
                      hintText: '85',
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.tr('أدخل السعر', 'Enter price')
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LabelTextFormField(
                      controller: _strengthCtrl,
                      label: l10n.tr('التركيز والعبوة', 'Strength & Pack'),
                      hintText: '500 mg • 24 قرص',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LabelTextFormField(
                      controller: _sciCtrl,
                      label: l10n.tr('المادة الفعالة', 'Active Ingredient'),
                      hintText: 'Paracetamol',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(l10n.tr('التصنيف', 'Category'),
                  style: Styles.text12BlackW700(context)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: categories.map((cat) {
                  final sel = _category == cat;
                  return ChoiceChip(
                    selected: sel,
                    selectedColor: primary,
                    backgroundColor: AppColors.lavenderCard(context),
                    label: Text(
                      catName(cat),
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            sel ? Colors.white : AppColors.textPrimary(context),
                      ),
                    ),
                    onSelected: (_) => setState(() => _category = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              LabelTextFormField(
                controller: _altCtrl,
                label: l10n.tr('البديل المقترح (اختياري)',
                    'Suggested Alternative (Optional)'),
                hintText: l10n.tr('في حالة عدم التوفر...', 'If out of stock...'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _requiresRx,
                activeThumbColor: primary,
                title: Text(
                  l10n.tr('يحتاج روشتة طبية', 'Requires Prescription'),
                  style: Styles.text12BlackW700(context),
                ),
                onChanged: (v) => setState(() => _requiresRx = v),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(l10n.tr('حفظ ونشر للمرضى', 'Save & Publish')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
