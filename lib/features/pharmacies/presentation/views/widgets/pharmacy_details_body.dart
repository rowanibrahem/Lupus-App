import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/widgets/pharmacy_medicine_card.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/widgets/pharmacy_reservation_sheet.dart';

class PharmacyDetailsBody extends StatefulWidget {
  final PharmacyModel pharmacy;

  const PharmacyDetailsBody({
    super.key,
    required this.pharmacy,
  });

  @override
  State<PharmacyDetailsBody> createState() => _PharmacyDetailsBodyState();
}

class _PharmacyDetailsBodyState extends State<PharmacyDetailsBody> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  PharmacyMedicineCategory _selectedCategory = PharmacyMedicineCategory.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _catLabel(AppLocalizations l10n, PharmacyMedicineCategory cat) {
    switch (cat) {
      case PharmacyMedicineCategory.all:
        return l10n.medCatAll;
      case PharmacyMedicineCategory.lupusCore:
        return l10n.medCatLupus;
      case PharmacyMedicineCategory.immunosuppressant:
        return l10n.medCatImmuno;
      case PharmacyMedicineCategory.supplements:
        return l10n.medCatSupplements;
      case PharmacyMedicineCategory.painRelief:
        return l10n.medCatPain;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final isAr = l10n.isArabic;
    final pharmacy = widget.pharmacy;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth > 700 ? 28.0 : 16.0;

    final filteredMeds = pharmacy.medicines.where((med) {
      final matchesCat = _selectedCategory == PharmacyMedicineCategory.all ||
          med.category == _selectedCategory;
      final matchesQuery = med.matchesQuery(_query);
      return matchesCat && matchesQuery;
    }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  8,
                  horizontalPadding,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Info Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                          colors: isDark
                              ? const [Color(0xFF231D4B), Color(0xFF181C39)]
                              : const [Color(0xFFF3F0FA), Color(0xFFE9E3F8)],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                alignment: Alignment.center,
                                child: SvgPicture.asset(
                                  AssetIcons.pharmacyIcon,
                                  width: 28,
                                  height: 28,
                                  colorFilter: ColorFilter.mode(
                                    primary,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pharmacy.displayName(isAr),
                                      style: Styles.text16BlackW700(context),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      pharmacy.displayPharmacist(isAr),
                                      style: Styles.text12GrayW400(context),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warningBg(context),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 16,
                                      color: AppColors.warningColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${pharmacy.rating.toStringAsFixed(1)} (${pharmacy.reviewsCount})',
                                      style: Styles.text10BlackW600(context)
                                          .copyWith(
                                        color: AppColors.warningText(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${pharmacy.displayAddress(isAr)} • ${l10n.distanceKm(pharmacy.distanceKm)}',
                                  style: Styles.text12GrayW400(context),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Metrics Row
                          Row(
                            children: [
                              Expanded(
                                child: _InfoMiniTile(
                                  label: l10n.workingHoursLabel,
                                  value: pharmacy.displayWorkingHours(isAr),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _InfoMiniTile(
                                  label: l10n.deliveryTimeLabel,
                                  value: pharmacy.hasDelivery
                                      ? '${pharmacy.displayDeliveryEta(isAr)} (${pharmacy.deliveryFeeEgp == 0 ? l10n.freeDeliveryLabel : l10n.priceEgp(pharmacy.deliveryFeeEgp)})'
                                      : l10n.pickupFromPharmacy,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      Navigator.of(context).pushNamed(
                                    Routes.pharmacyChat,
                                    arguments: {'pharmacyId': pharmacy.id},
                                  ),
                                  icon: const Icon(
                                    Icons.chat_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.chatPharmacistBtn),
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: pharmacy.phone),
                                  );
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.phoneCopiedSnack),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                },
                                icon: const Icon(Icons.phone_outlined, size: 18),
                                label: Text(l10n.copyPhoneBtn),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Inventory Section Header
                    Text(
                      l10n.availableMedicinesTitle,
                      style: Styles.text16BlackW700(context),
                    ),
                    const SizedBox(height: 12),

                    // Search inside pharmacy
                    TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      style: Styles.textStyle14(context).copyWith(
                        color: AppColors.textPrimary(context),
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.searchInPharmacyHint,
                        filled: true,
                        fillColor: isDark
                            ? AppColors.deepBlue
                            : AppColors.lavenderCard(context),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: primary,
                          size: 20,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.textSecondary(context),
                                ),
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: AppColors.subtleBorder(context),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: AppColors.subtleBorder(context),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Medicine Category Chips
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: PharmacyMedicineCategory.values.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = PharmacyMedicineCategory.values[index];
                          final selected = _selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(
                              _catLabel(l10n, cat),
                              style: Styles.text12W500(context).copyWith(
                                color: selected
                                    ? Colors.white
                                    : AppColors.textPrimary(context),
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            selected: selected,
                            showCheckmark: false,
                            selectedColor: primary,
                            backgroundColor: isDark
                                ? AppColors.deepBlue
                                : AppColors.lavenderCard(context),
                            side: BorderSide(
                              color: selected
                                  ? primary
                                  : AppColors.subtleBorder(context),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),

            if (filteredMeds.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Text(
                      l10n.noMedsInPharmacy,
                      style: Styles.text14BlackW700(context),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  0,
                  horizontalPadding,
                  28,
                ),
                sliver: SliverList.separated(
                  itemCount: filteredMeds.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final med = filteredMeds[index];
                    return PharmacyMedicineCard(
                      medicine: med,
                      onAskPharmacist: () => Navigator.of(context).pushNamed(
                        Routes.pharmacyChat,
                        arguments: {
                          'pharmacyId': pharmacy.id,
                          'medicine': med,
                        },
                      ),
                      onReserve: () => showReserveMedicineSheet(
                        context,
                        pharmacy: pharmacy,
                        medicine: med,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoMiniTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoMiniTile({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface(context).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.subtleBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Styles.text10GrayW500(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Styles.text10BlackW600(context),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
