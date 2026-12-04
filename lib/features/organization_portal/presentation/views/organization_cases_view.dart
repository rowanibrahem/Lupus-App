import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';

class OrganizationCasesView extends StatefulWidget {
  const OrganizationCasesView({super.key});

  @override
  State<OrganizationCasesView> createState() => _OrganizationCasesViewState();
}

class _OrganizationCasesViewState extends State<OrganizationCasesView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('إدارة الحالات المحتاجة', 'Manage Support Cases')),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primary,
          unselectedLabelColor: AppColors.textSecondary(context),
          indicatorColor: primary,
          tabs: [
            Tab(text: l10n.tr('الدعم المادي', 'Financial Support')),
            Tab(text: l10n.tr('الأدوية والتبرع بالدم', 'Medicine & Blood')),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 76),
        child: FloatingActionButton.extended(
          onPressed: () {
            if (_tabController.index == 0) {
              showAddFinancialCaseSheet(context);
            } else {
              showAddMedicalNeedCaseSheet(context);
            }
          },
          backgroundColor: primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: Text(l10n.tr('إضافة حالة', 'Add Case')),
        ),
      ),
      body: BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
        builder: (context, state) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildFinancialCasesTab(context, state),
              _buildMedicalCasesTab(context, state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFinancialCasesTab(
    BuildContext context,
    CommunitySupportState state,
  ) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final community = state.myCommunity;
    final cases = community.financialSupports;

    if (cases.isEmpty) {
      return Center(
        child: Text(
          l10n.tr('لا توجد حالات دعم مادي بعد — أضف أول حالة الآن',
              'No financial cases yet — add one now'),
          style: Styles.text12Gray(context),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 150),
      itemCount: cases.length,
      itemBuilder: (context, index) {
        final item = cases[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: Styles.text14BlackW700(context),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.tr('حذف الحالة', 'Delete Case'),
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.errorColor, size: 20),
                    onPressed: () => context
                        .read<CommunitySupportCubit>()
                        .deleteFinancialCase(community.id, item.id),
                  ),
                ],
              ),
              Text(
                item.description,
                style: Styles.text12GrayW400(context),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: item.progress,
                  minHeight: 8,
                  backgroundColor: AppColors.lavenderCard(context),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    item.isCompleted ? AppColors.successColor : primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.tr(
                      'المطلوب: ${item.formattedTarget} • المجموع: ${item.formattedCollected}',
                      'Target: ${item.targetAmount.toStringAsFixed(0)} • Raised: ${item.collectedAmount.toStringAsFixed(0)}',
                    ),
                    style: Styles.text11GrayW500(context),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.isCompleted
                          ? AppColors.successBg(context)
                          : primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.isCompleted
                          ? l10n.tr('مكتملة', 'Completed')
                          : '${item.percent}%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: item.isCompleted
                            ? AppColors.successText(context)
                            : primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMedicalCasesTab(
    BuildContext context,
    CommunitySupportState state,
  ) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final cases = state.publicMedicalCases;

    if (cases.isEmpty) {
      return Center(
        child: Text(
          l10n.tr('لا توجد حالات دواء أو تبرع بالدم حالياً',
              'No medicine or blood cases right now'),
          style: Styles.text12Gray(context),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 150),
      itemCount: cases.length,
      itemBuilder: (context, index) {
        final item = cases[index];
        final isBlood = item.caseType == MedicalCaseType.bloodDonation;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (isBlood ? AppColors.errorColor : primary)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isBlood
                          ? Icons.bloodtype_outlined
                          : Icons.medication_outlined,
                      color: isBlood ? AppColors.errorColor : primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: Styles.text14BlackW700(context),
                        ),
                        Text(
                          item.organizationLabel,
                          style: Styles.text11GrayW500(context),
                        ),
                      ],
                    ),
                  ),
                  if (item.urgency == CaseUrgency.urgent)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.errorBg(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.tr('عاجلة', 'Urgent'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.errorColor,
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.tr('حذف', 'Delete'),
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.errorColor, size: 20),
                    onPressed: () => context
                        .read<CommunitySupportCubit>()
                        .deleteMedicalCase(item.id),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.description,
                style: Styles.text12GrayW400(context),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.phone_outlined, size: 14, color: primary),
                  const SizedBox(width: 4),
                  Text(item.phone, style: Styles.text11GrayW500(context)),
                  if (item.location != null) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.location_on_outlined, size: 14, color: primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.location!,
                        style: Styles.text11GrayW500(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> showAddFinancialCaseSheet(BuildContext context) {
  final l10n = context.l10n;
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.of(sheetCtx).viewInsets.bottom,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tr('نشر حالة دعم مادي جديدة', 'Publish Financial Case'),
                  style: Styles.text16BlackW700(sheetCtx),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.tr(
                    'ستظهر الحالة فوراً للمرضى والمتبرعين في صفحة الجمعية',
                    'Will appear immediately to donors in the association page',
                  ),
                  style: Styles.text12Gray(sheetCtx),
                ),
                const SizedBox(height: 14),
                LabelTextFormField(
                  controller: titleCtrl,
                  label: l10n.tr('عنوان الحالة', 'Case Title'),
                  hintText: l10n.tr('مثال: دعم علاجي شهري لمريضة ذئبة',
                      'e.g. Monthly treatment support'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.tr('أدخل العنوان', 'Enter title')
                      : null,
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: descCtrl,
                  label: l10n.tr('تفاصيل الحالة', 'Case Details'),
                  hintText: l10n.tr('اشرح احتياج الحالة باختصار...',
                      'Describe the patient need...'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.tr('أدخل التفاصيل', 'Enter details')
                      : null,
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: amountCtrl,
                  label: l10n.tr('المبلغ المستهدف (ج.م)', 'Target Amount (EGP)'),
                  hintText: '3000',
                  keyboardType: TextInputType.number,
                  validator: (v) => (double.tryParse(v?.trim() ?? '') ?? 0) <= 0
                      ? l10n.tr('أدخل مبلغ صحيح', 'Enter a valid amount')
                      : null,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final cubit = context.read<CommunitySupportCubit>();
                      cubit.addFinancialSupportCase(
                        communityId: cubit.state.myCommunity.id,
                        title: titleCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        targetAmount: double.parse(amountCtrl.text.trim()),
                      );
                      Navigator.pop(sheetCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.tr(
                            'تم نشر حالة الدعم المادي وظهرت للمرضى',
                            'Financial case published',
                          )),
                        ),
                      );
                    },
                    child: Text(l10n.tr('نشر الحالة', 'Publish Case')),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showAddMedicalNeedCaseSheet(BuildContext context) {
  final l10n = context.l10n;
  final cubit = context.read<CommunitySupportCubit>();
  final community = cubit.state.myCommunity;
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final phoneCtrl = TextEditingController(text: community.primaryPhone);
  final formKey = GlobalKey<FormState>();
  MedicalCaseType caseType = MedicalCaseType.medicine;
  CaseUrgency urgency = CaseUrgency.urgent;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          final primary = AppColors.primary(sheetCtx);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              20 + MediaQuery.of(sheetCtx).viewInsets.bottom,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('نشر حالة دواء أو تبرع بالدم',
                          'Publish Medicine / Blood Need'),
                      style: Styles.text16BlackW700(sheetCtx),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            selected: caseType == MedicalCaseType.medicine,
                            selectedColor: primary,
                            label: Center(
                              child: Text(
                                l10n.tr('احتياج دواء', 'Medicine Need'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: caseType == MedicalCaseType.medicine
                                      ? Colors.white
                                      : AppColors.textPrimary(sheetCtx),
                                ),
                              ),
                            ),
                            onSelected: (_) => setSheetState(
                                () => caseType = MedicalCaseType.medicine),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            selected: caseType == MedicalCaseType.bloodDonation,
                            selectedColor: AppColors.errorColor,
                            label: Center(
                              child: Text(
                                l10n.tr('تبرع بالدم', 'Blood Donation'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      caseType == MedicalCaseType.bloodDonation
                                          ? Colors.white
                                          : AppColors.textPrimary(sheetCtx),
                                ),
                              ),
                            ),
                            onSelected: (_) => setSheetState(
                                () => caseType = MedicalCaseType.bloodDonation),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LabelTextFormField(
                      controller: titleCtrl,
                      label: l10n.tr('العنوان', 'Title'),
                      hintText: caseType == MedicalCaseType.bloodDonation
                          ? l10n.tr('مثال: مطلوب فصيلة دم O- عاجل',
                              'e.g. Urgent O- blood needed')
                          : l10n.tr('مثال: مطلوب دواء بلاكونيل 200',
                              'e.g. Plaquenil 200mg needed'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.tr('أدخل العنوان', 'Enter title')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    LabelTextFormField(
                      controller: descCtrl,
                      label: l10n.tr('التفاصيل', 'Details'),
                      hintText: l10n.tr('تفاصيل المستشفى أو الكمية المطلوبة...',
                          'Hospital or quantity details...'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.tr('أدخل التفاصيل', 'Enter details')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    LabelTextFormField(
                      controller: phoneCtrl,
                      label: l10n.tr('رقم التواصل', 'Contact Phone'),
                      hintText: '010...',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: urgency == CaseUrgency.urgent,
                      activeThumbColor: AppColors.errorColor,
                      title: Text(
                        l10n.tr('حالة عاجلة', 'Urgent Case'),
                        style: Styles.text12BlackW700(sheetCtx),
                      ),
                      onChanged: (v) => setSheetState(() => urgency =
                          v ? CaseUrgency.urgent : CaseUrgency.normal),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          cubit.addMedicalNeedCase(
                            communityId: community.id,
                            title: titleCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                            caseType: caseType,
                            urgency: urgency,
                            phone: phoneCtrl.text.trim(),
                            location: community.location,
                          );
                          Navigator.pop(sheetCtx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.tr(
                                'تم نشر الحالة وظهرت فوراً للمتبرعين',
                                'Medical case published live',
                              )),
                            ),
                          );
                        },
                        child: Text(l10n.tr('نشر الحالة', 'Publish Case')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
