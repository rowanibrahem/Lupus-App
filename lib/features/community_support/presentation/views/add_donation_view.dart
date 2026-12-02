import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';

class AddDonationView extends StatefulWidget {
  const AddDonationView({
    super.key,
    this.communityId,
    this.isCharityContext = false,
    this.initialSubTab = 0,
  });

  final String? communityId;
  final bool isCharityContext;
  final int initialSubTab; // 0 = Offer Donation, 1 = Request Medicine/Blood

  @override
  State<AddDonationView> createState() => _AddDonationViewState();
}

enum _PostMode { offerDonation, financialCase, medicineNeed, bloodNeed }

class _AddDonationViewState extends State<AddDonationView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _itemNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _expiryController = TextEditingController();
  final _locationController = TextEditingController();
  final _targetAmountController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedImagePath;
  String? _attachmentName;

  late _PostMode _postMode;
  DonationItemCategory _itemCategory = DonationItemCategory.medicine;
  CaseUrgency _urgency = CaseUrgency.urgent;
  String? _selectedCommunityId; // null = General / Direct (no charity)
  bool _confirmedMedicineSafety = false;

  @override
  void initState() {
    super.initState();
    _selectedCommunityId = widget.communityId;
    final cubit = context.read<CommunitySupportCubit>();
    final isCharityRole = cubit.state.userRole == CommunityUserRole.charity;

    if (widget.isCharityContext && isCharityRole) {
      _postMode = _PostMode.financialCase;
    } else if (!widget.isCharityContext && widget.initialSubTab == 1) {
      _postMode = _PostMode.medicineNeed;
    } else {
      _postMode = _PostMode.offerDonation;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _itemNameController.dispose();
    _quantityController.dispose();
    _expiryController.dispose();
    _locationController.dispose();
    _targetAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final l10n = context.l10n;
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() => _selectedImagePath = picked.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(l10n.tr('تعذر فتح معرض الصور', 'Could not open gallery')),
        ),
      );
    }
  }

  Future<void> _pickAttachment() async {
    final l10n = context.l10n;
    try {
      final result = await FilePicker.pickFiles();
      if (result != null && result.files.isNotEmpty && mounted) {
        setState(() => _attachmentName = result.files.first.name);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('تعذر إرفاق الملف', 'Could not attach file')),
        ),
      );
    }
  }

  void _submit(CommunitySupportState state) {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    final cubit = context.read<CommunitySupportCubit>();

    if (_postMode == _PostMode.offerDonation) {
      if (_itemCategory == DonationItemCategory.medicine &&
          !_confirmedMedicineSafety) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.tr(
                'يرجى تأكيد سلامة الدواء وصلاحيته قبل النشر',
                'Please confirm medicine safety and validity before posting',
              ),
            ),
            backgroundColor: AppColors.errorColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final itemName = _itemNameController.text.trim();
      final title = _titleController.text.trim().isNotEmpty
          ? _titleController.text.trim()
          : (itemName.isNotEmpty
              ? l10n.tr(
                  'متبرع فردي يعرض $itemName',
                  'Individual donor offering $itemName',
                )
              : l10n.tr(
                  'متبرع فردي يعرض مساهمة للمرضى',
                  'Individual donor offering a contribution',
                ));

      cubit.addContribution(
        communityId: _selectedCommunityId,
        title: title,
        description: _descriptionController.text.trim(),
        phone: _phoneController.text.trim(),
        category: _itemCategory,
        itemName: itemName,
        quantity: _quantityController.text.trim(),
        expiryDate: _expiryController.text.trim(),
        location: _locationController.text.trim(),
        localImagePath: _selectedImagePath,
        attachmentName: _attachmentName,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.tr(
              'تم نشر تبرعك بنجاح 🤍 جزاك الله خيراً',
              'Your donation has been published 🤍 Thank you!',
            ),
          ),
          backgroundColor: AppColors.successColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, 0); // Switch to مساهمات sub-tab
      return;
    }

    if (_postMode == _PostMode.financialCase) {
      final targetCommunityId = _selectedCommunityId ??
          widget.communityId ??
          (state.communities.isNotEmpty ? state.communities.first.id : null);
      if (targetCommunityId == null) return;
      final target = double.tryParse(_targetAmountController.text.trim()) ?? 0;
      cubit.addFinancialSupportCase(
        communityId: targetCommunityId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        targetAmount: target,
        localImagePath: _selectedImagePath,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.tr(
              'تم نشر حالة الدعم المادي بنجاح',
              'Financial support case published successfully',
            ),
          ),
          backgroundColor: AppColors.successColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
      return;
    }

    // Medicine need or Blood need
    final linkedCommunity = _selectedCommunityId != null
        ? state.communityById(_selectedCommunityId!)
        : null;
    cubit.addMedicalNeedCase(
      communityId: _selectedCommunityId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      caseType: _postMode == _PostMode.bloodNeed
          ? MedicalCaseType.bloodDonation
          : MedicalCaseType.medicine,
      urgency: _urgency,
      phone: _phoneController.text.trim().isNotEmpty
          ? _phoneController.text.trim()
          : (linkedCommunity?.primaryPhone ?? '01027778899'),
      location: _locationController.text.trim(),
      localImagePath: _selectedImagePath,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.tr(
            'تم نشر الحالة بنجاح في قسم الأدوية والحالات',
            'Case published in Medicines & Cases tab',
          ),
        ),
        backgroundColor: AppColors.successColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context, 1); // Switch to أدوية وحالات sub-tab
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
      builder: (context, state) {
        final isCharityRole = state.userRole == CommunityUserRole.charity;
        final activeCommunity = _selectedCommunityId != null
            ? state.communityById(_selectedCommunityId!)
            : null;

        return Scaffold(
          appBar: CustomAppBar(
            title: _postMode == _PostMode.offerDonation
                ? l10n.tr('أضف تبرعك', 'Add Your Donation')
                : l10n.tr('إضافة حالة جديدة', 'Add New Case'),
          ),
          body: SafeArea(
            top: false,
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Author Header ───────────────────────────
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundImage: AssetImage(
                            widget.isCharityContext && isCharityRole
                                ? (activeCommunity?.logoAsset ??
                                    'assets/images/chat6.png')
                                : state.currentUserAvatar,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.isCharityContext && isCharityRole
                                    ? (activeCommunity?.name ??
                                        l10n.tr('الجمعية', 'Charity'))
                                    : state.currentUserName,
                                style: Styles.text14BlackW700(context),
                              ),
                              Text(
                                widget.isCharityContext && isCharityRole
                                    ? l10n.tr(
                                        'حساب جمعية معتمدة',
                                        'Verified Charity Account',
                                      )
                                    : l10n.tr(
                                        'مستخدم التطبيق (تبرع مباشر أو عبر جمعية)',
                                        'App User (Direct or via Charity)',
                                      ),
                                style: Styles.text12GrayW400(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // ── Post Mode Selector ──────────────────────
                    Text(
                      l10n.tr('نوع النشر', 'Post Type'),
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 10),
                    if (widget.isCharityContext && isCharityRole)
                      Row(
                        children: [
                          _buildModeChip(
                            label: l10n.tr('دعم مادي', 'Financial'),
                            selected: _postMode == _PostMode.financialCase,
                            onTap: () => setState(
                                () => _postMode = _PostMode.financialCase),
                          ),
                          const SizedBox(width: 8),
                          _buildModeChip(
                            label: l10n.tr('حالة دواء', 'Medicine'),
                            selected: _postMode == _PostMode.medicineNeed,
                            onTap: () => setState(
                                () => _postMode = _PostMode.medicineNeed),
                          ),
                          const SizedBox(width: 8),
                          _buildModeChip(
                            label: l10n.tr('تبرع بالدم', 'Blood'),
                            selected: _postMode == _PostMode.bloodNeed,
                            onTap: () =>
                                setState(() => _postMode = _PostMode.bloodNeed),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          _buildModeChip(
                            label: l10n.tr('عرض تبرع', 'Offer Donation'),
                            selected: _postMode == _PostMode.offerDonation,
                            onTap: () => setState(
                                () => _postMode = _PostMode.offerDonation),
                          ),
                          const SizedBox(width: 8),
                          _buildModeChip(
                            label: l10n.tr('طلب دواء', 'Need Medicine'),
                            selected: _postMode == _PostMode.medicineNeed,
                            onTap: () => setState(
                                () => _postMode = _PostMode.medicineNeed),
                          ),
                          const SizedBox(width: 8),
                          _buildModeChip(
                            label: l10n.tr('تبرع بالدم', 'Blood Need'),
                            selected: _postMode == _PostMode.bloodNeed,
                            onTap: () =>
                                setState(() => _postMode = _PostMode.bloodNeed),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),

                    // ── Charity Affiliation Dropdown (Public vs Charity) ─
                    if (_postMode != _PostMode.financialCase) ...[
                      DropdownButtonFormField<String?>(
                        initialValue: _selectedCommunityId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.tr(
                            'التبعية (عام مباشر أم عبر جمعية؟)',
                            'Affiliation (Direct Public or via Charity?)',
                          ),
                          prefixIcon: const Icon(Icons.apartment_outlined),
                        ),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(
                              l10n.tr(
                                'تبرع عام مباشر (بدون جمعية)',
                                'Direct Public Donation (No Charity)',
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ...state.communities.map(
                            (c) => DropdownMenuItem<String?>(
                              value: c.id,
                              child: Text(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            setState(() => _selectedCommunityId = val),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // ── Category Chips when Offering a Donation ─
                    if (_postMode == _PostMode.offerDonation) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.tr('دواء', 'Medicine')),
                            selected:
                                _itemCategory == DonationItemCategory.medicine,
                            onSelected: (_) => setState(() =>
                                _itemCategory = DonationItemCategory.medicine),
                          ),
                          ChoiceChip(
                            label: Text(
                                l10n.tr('مستلزمات طبية', 'Medical Supplies')),
                            selected: _itemCategory ==
                                DonationItemCategory.medicalSupplies,
                            onSelected: (_) => setState(() => _itemCategory =
                                DonationItemCategory.medicalSupplies),
                          ),
                          ChoiceChip(
                            label: Text(l10n.tr('شيء آخر', 'Other Item')),
                            selected:
                                _itemCategory == DonationItemCategory.other,
                            onSelected: (_) => setState(() =>
                                _itemCategory = DonationItemCategory.other),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _itemNameController,
                        decoration: InputDecoration(
                          labelText: _itemCategory ==
                                  DonationItemCategory.medicine
                              ? l10n.tr('اسم الدواء والتركيز',
                                  'Medicine Name & Strength')
                              : l10n.tr('اسم الشيء المتبرع به', 'Item Name'),
                          hintText: _itemCategory ==
                                  DonationItemCategory.medicine
                              ? l10n.tr('مثال: سليسليبت 500 أو بلاكونيل 200',
                                  'e.g., CellCept 500 or Plaquenil 200')
                              : l10n.tr('مثال: جهاز قياس ضغط أو كرسي متحرك',
                                  'e.g., Blood pressure monitor'),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: l10n.tr('عنوان الحالة', 'Case Title'),
                          hintText: l10n.tr(
                            'مثال: مطلوب دعم مادي عاجل أو حالة دواء مسجلة',
                            'e.g., Urgent financial support or medicine case',
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.tr(
                                'يرجى إدخال عنوان الحالة',
                                'Please enter a case title',
                              )
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],

                    // ── Main Description Box ────────────────────
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: _postMode == _PostMode.offerDonation
                            ? l10n.tr(
                                'إضافة تفاصيل الشيء المتبرع به وطريقة التسليم...',
                                'Add details about your donation and pickup...',
                              )
                            : l10n.tr(
                                'اكتب تفاصيل الحالة والاحتياج المطلوب...',
                                'Write case details and needed support...',
                              ),
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.tr(
                              'يرجى كتابة التفاصيل',
                              'Please enter details',
                            )
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // ── Structured Business Fields ──────────────
                    if (_postMode == _PostMode.offerDonation) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              decoration: InputDecoration(
                                labelText: l10n.tr('الكمية', 'Quantity'),
                                hintText:
                                    l10n.tr('مثال: علبتان', 'e.g., 2 boxes'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _expiryController,
                              decoration: InputDecoration(
                                labelText: l10n.tr(
                                  'تاريخ الصلاحية',
                                  'Expiry Date',
                                ),
                                hintText:
                                    l10n.tr('مثال: 12/2027', 'e.g., 12/2027'),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _locationController,
                        decoration: InputDecoration(
                          labelText: l10n.tr(
                            'المحافظة / المنطقة',
                            'City / Area',
                          ),
                          hintText: l10n.tr(
                            'مثال: القاهرة - مدينة نصر',
                            'e.g., Cairo - Nasr City',
                          ),
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) {
                          if (_selectedCommunityId == null &&
                              (v == null || v.trim().isEmpty)) {
                            return l10n.tr(
                              'يرجى إدخال المحافظة / المنطقة للتسليم المباشر',
                              'Please enter city/area for direct pickup',
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: l10n.tr(
                            'رقم التواصل / واتساب',
                            'Contact / WhatsApp Number',
                          ),
                          hintText: '01xxxxxxxxx',
                          prefixIcon: const Icon(Icons.phone_outlined),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length < 8) {
                            return l10n.tr(
                              'يرجى إدخال رقم تواصل صحيح',
                              'Please enter a valid contact number',
                            );
                          }
                          return null;
                        },
                      ),
                      if (_itemCategory == DonationItemCategory.medicine) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warningBg(context),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: CheckboxListTile(
                            value: _confirmedMedicineSafety,
                            onChanged: (val) => setState(
                                () => _confirmedMedicineSafety = val ?? false),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: AppColors.primary(context),
                            title: Text(
                              l10n.tr(
                                'أقرّ بأن الدواء سليم ومغلق جيداً وغير منتهي الصلاحية ومخزن بشكل مناسب.',
                                'I confirm the medicine is sealed, unexpired, and properly stored.',
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.warningText(context),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ] else if (_postMode == _PostMode.financialCase) ...[
                      TextFormField(
                        controller: _targetAmountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.tr(
                            'المبلغ المطلوب (بالجنيه المصري)',
                            'Target Amount (EGP)',
                          ),
                          hintText: l10n.tr('مثال: 3000', 'e.g., 3000'),
                          prefixIcon: const Icon(Icons.payments_outlined),
                        ),
                        validator: (v) {
                          final val = double.tryParse(v?.trim() ?? '');
                          if (val == null || val <= 0) {
                            return l10n.tr(
                              'يرجى إدخال مبلغ صحيح أكبر من 0',
                              'Please enter a valid amount greater than 0',
                            );
                          }
                          return null;
                        },
                      ),
                    ] else ...[
                      TextFormField(
                        controller: _locationController,
                        decoration: InputDecoration(
                          labelText: l10n.tr(
                            'المحافظة / المنطقة',
                            'City / Area',
                          ),
                          hintText: activeCommunity?.location ??
                              l10n.tr('مثال: القاهرة - مدينة نصر',
                                  'e.g., Cairo - Nasr City'),
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: l10n.tr(
                            'رقم التواصل للحالة',
                            'Case Contact Phone',
                          ),
                          hintText:
                              activeCommunity?.primaryPhone ?? '010xxxxxxxx',
                          prefixIcon: const Icon(Icons.phone_outlined),
                        ),
                        validator: (v) {
                          if (_selectedCommunityId == null &&
                              (v == null || v.trim().length < 8)) {
                            return l10n.tr(
                              'يرجى إدخال رقم تواصل صحيح',
                              'Please enter a valid contact number',
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Text(
                            l10n.tr('درجة الاستعجال:', 'Urgency:'),
                            style: Styles.text12BlackW700(context),
                          ),
                          ChoiceChip(
                            label: Text(l10n.tr('عاجلة ⏳', 'Urgent ⏳')),
                            selected: _urgency == CaseUrgency.urgent,
                            onSelected: (_) =>
                                setState(() => _urgency = CaseUrgency.urgent),
                          ),
                          ChoiceChip(
                            label: Text(l10n.tr('عادية', 'Normal')),
                            selected: _urgency == CaseUrgency.normal,
                            onSelected: (_) =>
                                setState(() => _urgency = CaseUrgency.normal),
                          ),
                        ],
                      ),
                    ],

                    // ── Media Preview ───────────────────────────
                    if (_selectedImagePath != null) ...[
                      const SizedBox(height: 14),
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(
                              File(_selectedImagePath!),
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          PositionedDirectional(
                            top: 8,
                            end: 8,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.close,
                                    color: Colors.white, size: 18),
                                onPressed: () =>
                                    setState(() => _selectedImagePath = null),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_attachmentName != null) ...[
                      const SizedBox(height: 10),
                      Chip(
                        avatar: const Icon(Icons.attach_file, size: 18),
                        label: Text(_attachmentName!),
                        onDeleted: () => setState(() => _attachmentName = null),
                      ),
                    ],

                    const SizedBox(height: 18),

                    // ── Bottom Actions ──────────────────────────
                    Row(
                      children: [
                        IconButton(
                          tooltip: l10n.tr('إضافة صورة', 'Add Photo'),
                          onPressed: _pickImage,
                          icon: Icon(
                            Icons.add_photo_alternate_outlined,
                            color: AppColors.primary(context),
                            size: 26,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.tr('إرفاق ملف', 'Attach File'),
                          onPressed: _pickAttachment,
                          icon: Icon(
                            Icons.attach_file_rounded,
                            color: AppColors.primary(context),
                            size: 24,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => _submit(state),
                            style: ElevatedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 28),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _postMode == _PostMode.offerDonation
                                  ? l10n.tr('شارك الآن', 'Share Now')
                                  : l10n.tr('نشر الحالة', 'Publish Case'),
                              style: Styles.text13WhiteW600(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary(context)
                : AppColors.lavenderCard(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textPrimary(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
