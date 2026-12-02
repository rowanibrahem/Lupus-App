import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/data/models/drug_info_model.dart';
import 'package:lupus_app/features/awareness/presentation/view_models/awareness_view_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessDrugsTab extends StatefulWidget {
  const AwarenessDrugsTab({super.key});

  @override
  State<AwarenessDrugsTab> createState() => _AwarenessDrugsTabState();
}

class _AwarenessDrugsTabState extends State<AwarenessDrugsTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = AwarenessViewModel.instance.drugSearchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  ({String label, Color bg, Color fg}) _safetyBadge(
    BuildContext context,
    DrugSafetyLevel level,
  ) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    switch (level) {
      case DrugSafetyLevel.coreLupus:
        return (
          label: l10n.drugSafetyCore,
          bg: primary.withValues(alpha: isDark ? 0.24 : 0.12),
          fg: primary,
        );
      case DrugSafetyLevel.supervised:
        return (
          label: l10n.drugSafetySupervised,
          bg: AppColors.cyan.withValues(alpha: isDark ? 0.22 : 0.12),
          fg: isDark ? AppColors.cyan : const Color(0xFF0E7490),
        );
      case DrugSafetyLevel.caution:
        return (
          label: l10n.drugSafetyCaution,
          bg: AppColors.warningBg(context),
          fg: AppColors.warningText(context),
        );
      case DrugSafetyLevel.supportive:
        return (
          label: l10n.drugSafetySupportive,
          bg: AppColors.successBg(context),
          fg: AppColors.successText(context),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = AwarenessViewModel.instance;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final localDrugs = vm.filteredLocalDrugs;
        final query = vm.drugSearchQuery.trim();

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drug Search Bar (Local + Live Free OpenFDA)
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: vm.setDrugSearchQuery,
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty) {
                    vm.searchOpenFda(val);
                  }
                },
                style: Styles.textStyle14(context).copyWith(
                  color: AppColors.textPrimary(context),
                ),
                decoration: InputDecoration(
                  hintText: l10n.drugsSearchHint,
                  filled: true,
                  fillColor: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                  prefixIcon: Icon(
                    Icons.medication_outlined,
                    color: primary,
                    size: 22,
                  ),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            vm.setDrugSearchQuery('');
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

              if (query.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: vm.isSearchingFda
                        ? null
                        : () => vm.searchOpenFda(query),
                    icon: vm.isSearchingFda
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.public_rounded, size: 18),
                    label: Text(
                      vm.isSearchingFda
                          ? l10n.searchingFdaLabel
                          : '${l10n.searchOnlineFdaBtn}: "$query"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 11,
                        horizontal: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],

              // Live OpenFDA Results Section
              if (vm.hasRunFdaSearch && !vm.isSearchingFda) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.fdaResultsTitle,
                  style: Styles.text14BlackW700(context),
                ),
                const SizedBox(height: 8),
                if (vm.fdaHasError)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: AppColors.errorBg(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l10n.fdaNetworkErrorHint,
                      style: Styles.text12GrayW400(context).copyWith(
                        color: AppColors.errorColor,
                      ),
                    ),
                  )
                else if (vm.fdaResults.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l10n.fdaNoResultsHint,
                      style: Styles.text12GrayW400(context),
                    ),
                  )
                else
                  ...vm.fdaResults.map(
                    (drug) => _DrugCardTile(
                      drug: drug,
                      badge: _safetyBadge(context, drug.safetyLevel),
                      onTap: () => Navigator.of(context).pushNamed(
                        Routes.awarenessDrugDetails,
                        arguments: drug,
                      ),
                    ),
                  ),
              ],

              const SizedBox(height: 16),

              // Local Curated Lupus Drugs Guide
              Text(
                l10n.curatedLupusDrugsTitle,
                style: Styles.text16BlackW700(context),
              ),
              const SizedBox(height: 10),

              if (localDrugs.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderCard(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    l10n.fdaNoResultsHint,
                    style: Styles.text12GrayW400(context),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...localDrugs.map(
                  (drug) => _DrugCardTile(
                    drug: drug,
                    badge: _safetyBadge(context, drug.safetyLevel),
                    onTap: () => Navigator.of(context).pushNamed(
                      Routes.awarenessDrugDetails,
                      arguments: drug,
                    ),
                  ),
                ),

              const SizedBox(height: 8),
              const AwarenessDisclaimerBanner(),
            ],
          ),
        );
      },
    );
  }
}

class _DrugCardTile extends StatelessWidget {
  final DrugInfoModel drug;
  final ({String label, Color bg, Color fg}) badge;
  final VoidCallback onTap;

  const _DrugCardTile({
    required this.drug,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: drug.accentColor.withValues(alpha: isDark ? 0.32 : 0.18),
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? Colors.black : drug.accentColor)
                      .withValues(alpha: isDark ? 0.2 : 0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: drug.accentColor.withValues(
                          alpha: isDark ? 0.22 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        drug.isFromOpenFda
                            ? Icons.public_rounded
                            : Icons.medication_rounded,
                        color: drug.accentColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            drug.name(isAr),
                            style: Styles.text14BlackW700(context),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            drug.scientificName,
                            style: Styles.text11GrayW500(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: drug.accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  drug.role(isAr),
                  style: Styles.text12GrayW400(context).copyWith(height: 1.45),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badge.bg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        drug.isFromOpenFda
                            ? l10n.drugSourceFdaBadge
                            : badge.label,
                        style: Styles.text10BlackW600(context).copyWith(
                          color: badge.fg,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softSurface(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        drug.category(isAr),
                        style: Styles.text10GrayW500(context),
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
  }
}
