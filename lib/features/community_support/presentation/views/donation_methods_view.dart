import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';

class DonationMethodsView extends StatefulWidget {
  const DonationMethodsView({
    super.key,
    required this.communityId,
    required this.caseId,
  });

  final String communityId;
  final String caseId;

  @override
  State<DonationMethodsView> createState() => _DonationMethodsViewState();
}

class _DonationMethodsViewState extends State<DonationMethodsView> {
  final ValueNotifier<int> _selectedMethod = ValueNotifier(0);
  final TextEditingController _amountController =
      TextEditingController(text: '100');
  final TextEditingController _walletPhoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final List<_PaymentMethod> _methods = const [
    _PaymentMethod(
      title: 'Credit Card',
      subtitle: '+23******56',
      icon: _PaymentIcon.visa,
      methodType: DonationPaymentMethod.creditCard,
    ),
    _PaymentMethod(
      title: 'Vodafone-Cash',
      subtitle: null,
      icon: _PaymentIcon.vodafone,
      methodType: DonationPaymentMethod.vodafoneCash,
    ),
  ];

  @override
  void dispose() {
    _selectedMethod.dispose();
    _amountController.dispose();
    _walletPhoneController.dispose();
    super.dispose();
  }

  void _confirmDonation(FinancialSupportCase? item) {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) return;

    final l10n = context.l10n;
    final chosenMethod = _methods[_selectedMethod.value].methodType;

    context.read<CommunitySupportCubit>().donateToFinancialCase(
          communityId: widget.communityId,
          caseId: widget.caseId,
          amount: amount,
          method: chosenMethod,
        );

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => Dialog(
        backgroundColor: AppColors.surface(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.tr(
                  'تبرعك دلوقتي ممكن يخفف ألم\nويصنع أمل 🤍\nخطوة بسيطة منك، فرق كبير\nلغيرك.',
                  'Your donation today can ease pain\nand bring hope 🤍\nA small step from you makes a big difference for someone else.',
                ),
                textAlign: TextAlign.center,
                style: Styles.text16BlackW700(context).copyWith(height: 1.7),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.successBg(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.tr(
                    'تم تأكيد تبرعك بمبلغ ${amount.toStringAsFixed(0)}ج بنجاح',
                    'Your donation of ${amount.toStringAsFixed(0)} EGP is confirmed',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.successText(context),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogCtx);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(l10n.tr('تم', 'Done')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
      builder: (context, state) {
        final item = state.financialCaseById(widget.communityId, widget.caseId);
        final remaining = item?.remainingAmount ?? 0;

        return Scaffold(
          appBar: CustomAppBar(
            title: l10n.tr('طرق التبرع', 'Donation Methods'),
          ),
          body: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder<int>(
                          valueListenable: _selectedMethod,
                          builder: (context, selected, _) {
                            return Column(
                              children: [
                                ...List.generate(
                                  _methods.length,
                                  (index) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _PaymentMethodCard(
                                      method: _methods[index],
                                      isSelected: selected == index,
                                      onTap: () =>
                                          _selectedMethod.value = index,
                                    ),
                                  ),
                                ),
                                if (selected == 1) ...[
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    controller: _walletPhoneController,
                                    keyboardType: TextInputType.phone,
                                    decoration: InputDecoration(
                                      labelText: l10n.tr(
                                        'رقم محفظة فودافون كاش',
                                        'Vodafone Cash Wallet Number',
                                      ),
                                      hintText: '010xxxxxxxx',
                                      prefixIcon:
                                          const Icon(Icons.phone_android),
                                    ),
                                    validator: (v) {
                                      if (_selectedMethod.value == 1 &&
                                          (v == null || v.trim().length < 10)) {
                                        return l10n.tr(
                                          'يرجى إدخال رقم محفظة صحيح',
                                          'Please enter a valid wallet number',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.tr(
                            'مبلغ التبرع (بالجنيه المصري)',
                            'Donation Amount (EGP)',
                          ),
                          style: Styles.text14BlackW700(context),
                        ),
                        if (item != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            l10n.tr(
                              'المتبقي لاكتمال الحالة: ${item.formattedRemaining}',
                              'Remaining to complete case: ${item.formattedRemaining}',
                            ),
                            style: Styles.text12GrayW400(context),
                          ),
                        ],
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: l10n.tr(
                              'أدخل مبلغ التبرع',
                              'Enter donation amount',
                            ),
                            prefixIcon:
                                const Icon(Icons.volunteer_activism_outlined),
                            suffixText: l10n.tr('ج.م', 'EGP'),
                          ),
                          validator: (v) {
                            final val = double.tryParse(v?.trim() ?? '');
                            if (val == null || val <= 0) {
                              return l10n.tr(
                                'يرجى إدخال مبلغ أكبر من 0',
                                'Please enter an amount greater than 0',
                              );
                            }
                            if (remaining > 0 && val > remaining) {
                              return l10n.tr(
                                'المبلغ أكبر من المتبقي (${remaining.toStringAsFixed(0)}ج)',
                                'Amount exceeds remaining (${remaining.toStringAsFixed(0)} EGP)',
                              );
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final preset in [50, 100, 200, 500])
                              if (remaining <= 0 || preset <= remaining)
                                ActionChip(
                                  label: Text(
                                    l10n.tr('$presetج', '$preset EGP'),
                                  ),
                                  onPressed: () => setState(() {
                                    _amountController.text = '$preset';
                                  }),
                                ),
                            if (remaining > 0)
                              ActionChip(
                                backgroundColor: AppColors.primary(context)
                                    .withValues(alpha: 0.14),
                                label: Text(
                                  l10n.tr(
                                    'المتبقي بالكامل (${remaining.toStringAsFixed(0)}ج)',
                                    'Full Remaining (${remaining.toStringAsFixed(0)} EGP)',
                                  ),
                                  style: TextStyle(
                                    color: AppColors.primary(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: () => setState(() {
                                  _amountController.text =
                                      remaining.toStringAsFixed(0);
                                }),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => _confirmDonation(item),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          l10n.tr('تأكيد', 'Confirm'),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final _PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primary(context)
                : (isDark ? AppColors.indigoDark : Colors.transparent),
            width: 1.5,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            _buildPaymentIcon(method.icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.title,
                    style: Styles.text14BlackW700(context),
                  ),
                  if (method.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      method.subtitle!,
                      style: Styles.text12GrayW400(context),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary(context)
                      : AppColors.textSecondary(context),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary(context),
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentIcon(_PaymentIcon icon) {
    switch (icon) {
      case _PaymentIcon.visa:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1F71),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'VISA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        );

      case _PaymentIcon.vodafone:
        return Container(
          width: 42,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(
            child:
                Icon(Icons.attach_money_rounded, color: Colors.white, size: 22),
          ),
        );
    }
  }
}

class _PaymentMethod {
  final String title;
  final String? subtitle;
  final _PaymentIcon icon;
  final DonationPaymentMethod methodType;

  const _PaymentMethod({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.methodType,
  });
}

enum _PaymentIcon { visa, vodafone }
