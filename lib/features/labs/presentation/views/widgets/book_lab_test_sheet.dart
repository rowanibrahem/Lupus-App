import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/labs/data/models/lab_models.dart';
import 'package:lupus_app/features/labs/presentation/view_models/lab_view_model.dart';

void showBookLabTestSheet(
  BuildContext context, {
  required LabModel lab,
  required LabTestOfferModel test,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _BookLabTestSheet(lab: lab, test: test),
  );
}

class _BookLabTestSheet extends StatefulWidget {
  final LabModel lab;
  final LabTestOfferModel test;

  const _BookLabTestSheet({
    required this.lab,
    required this.test,
  });

  @override
  State<_BookLabTestSheet> createState() => _BookLabTestSheetState();
}

class _BookLabTestSheetState extends State<_BookLabTestSheet> {
  LabSampleMethod _method = LabSampleMethod.branch;
  late DateTime _selectedDate;
  String _selectedSlot = '9:00 ص';
  final TextEditingController _addressCtrl = TextEditingController();

  static const List<String> _slots = [
    '8:30 ص',
    '9:00 ص',
    '10:30 ص',
    '12:00 م',
    '4:00 م',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  double get _finalTotal {
    final testPrice = widget.test.discountedPrice(widget.lab.discountPercent);
    final homeFee = _method == LabSampleMethod.homeSample
        ? widget.lab.homeSampleFeeEgp
        : 0.0;
    return testPrice + homeFee;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day).add(Duration(days: i + 1)),
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.labBookingTitle,
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.test.displayName(isAr),
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.lab.displayName(isAr),
                    style: Styles.text12GrayW400(context),
                  ),
                  if (widget.lab.isPartner) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.discountAppliedLabel}: -${widget.lab.discountPercent}% (${widget.lab.promoCode ?? ''})',
                      style: Styles.text11PrimaryW600(context).copyWith(
                        color: AppColors.successText(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.sampleMethodLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MethodChip(
                    icon: Icons.local_hospital_outlined,
                    label: l10n.branchVisitOption,
                    selected: _method == LabSampleMethod.branch,
                    onTap: () =>
                        setState(() => _method = LabSampleMethod.branch),
                  ),
                ),
                if (widget.lab.hasHomeSample) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MethodChip(
                      icon: Icons.home_outlined,
                      label: l10n.homeSampleOption,
                      selected: _method == LabSampleMethod.homeSample,
                      onTap: () =>
                          setState(() => _method = LabSampleMethod.homeSample),
                    ),
                  ),
                ],
              ],
            ),
            if (_method == LabSampleMethod.homeSample) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _addressCtrl,
                decoration: InputDecoration(
                  labelText: l10n.deliveryAddressLabel,
                  hintText: l10n.deliveryAddressHint,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              l10n.chooseDayLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final day = days[index];
                  final selected = day == _selectedDate;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = day),
                    child: Container(
                      width: 62,
                      decoration: BoxDecoration(
                        color: selected
                            ? primary
                            : (isDark
                                ? AppColors.deepBlue
                                : AppColors.lavenderCard(context)),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.weekdayShortLabel(day.weekday),
                            style: Styles.text10BlackW600(context).copyWith(
                              color: selected
                                  ? Colors.white70
                                  : AppColors.textSecondary(context),
                            ),
                          ),
                          Text(
                            l10n.formatShortDate(day),
                            style: Styles.text12BlackW700(context).copyWith(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.chooseSlotLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _slots.map((slot) {
                final selected = _selectedSlot == slot;
                return ChoiceChip(
                  label: Text(
                    slot,
                    style: Styles.text12W500(context).copyWith(
                      color: selected
                          ? Colors.white
                          : AppColors.textPrimary(context),
                    ),
                  ),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: primary,
                  backgroundColor: AppColors.lavenderCard(context),
                  onSelected: (_) => setState(() => _selectedSlot = slot),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.totalPriceLabel,
                  style: Styles.text14BlackW700(context),
                ),
                Text(
                  l10n.priceEgp(_finalTotal),
                  style: Styles.text16BlackW700(context)
                      .copyWith(color: primary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  LabViewModel.instance.bookTest(
                    lab: widget.lab,
                    test: widget.test,
                    sampleMethod: _method,
                    date: _selectedDate,
                    timeSlot: _selectedSlot,
                    address: _addressCtrl.text,
                  );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.labBookingConfirmedSnack,
                          style: const TextStyle(color: Colors.white),
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: primary,
                      ),
                    );
                },
                child: Text(l10n.confirmBookingBtn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MethodChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.14)
              : AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? primary : AppColors.subtleBorder(context),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? primary : AppColors.textSecondary(context),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Styles.text11PrimaryW600(context).copyWith(
                  color: selected ? primary : AppColors.textPrimary(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
