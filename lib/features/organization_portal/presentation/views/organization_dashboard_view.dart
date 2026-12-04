import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/organization_portal/presentation/views/organization_cases_view.dart';

class OrganizationDashboardView extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const OrganizationDashboardView({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      body: BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
        builder: (context, state) {
          final community = state.myCommunity;
          final financialCases = community.financialSupports;
          final totalCollected = financialCases.fold<double>(
            0,
            (sum, c) => sum + c.collectedAmount,
          );
          final medicalCases = state.publicMedicalCases
              .where((c) => c.communityId == community.id || c.communityId == null)
              .toList();
          final availableContributions = state.publicContributions
              .where((c) => !c.isDelivered)
              .length;
          final recentDonations = state.donationHistory
              .where((d) => d.communityId == community.id)
              .toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    MediaQuery.paddingOf(context).top + 16,
                    20,
                    24,
                  ),
                  decoration: Styles.primaryGradientDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            child: const Icon(
                              Icons.volunteer_activism_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  community.name,
                                  style: Styles.text16WhiteW700(context),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: Colors.white70,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        community.location,
                                        style: Styles.text12WhiteW400(context),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.favorite_rounded,
                              color: Colors.amberAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.tr(
                                  'إجمالي التبرعات المجمّعة: ${totalCollected.toStringAsFixed(0)} ج.م',
                                  'Total Donations Raised: ${totalCollected.toStringAsFixed(0)} EGP',
                                ),
                                style: Styles.text12WhiteW400(context).copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.55,
                      children: [
                        _OrgStatTile(
                          icon: Icons.volunteer_activism_outlined,
                          value: '${financialCases.length}',
                          label: l10n.tr('حالات دعم مادي', 'Financial Cases'),
                          color: primary,
                          onTap: () => onNavigateTab?.call(1),
                        ),
                        _OrgStatTile(
                          icon: Icons.medical_services_outlined,
                          value: '${medicalCases.length}',
                          label: l10n.tr('حالات دواء / دم', 'Med / Blood Cases'),
                          color: AppColors.errorColor,
                          onTap: () => onNavigateTab?.call(1),
                        ),
                        _OrgStatTile(
                          icon: Icons.inventory_2_outlined,
                          value: '$availableContributions',
                          label: l10n.tr('تبرعات عينية متاحة', 'Donor Items'),
                          color: AppColors.successColor,
                          onTap: () => onNavigateTab?.call(2),
                        ),
                        _OrgStatTile(
                          icon: Icons.receipt_outlined,
                          value: '${recentDonations.length}',
                          label: l10n.tr('إيصالات التبرع', 'Receipts'),
                          color: AppColors.cyan,
                          onTap: () => _showReceiptsSheet(
                            context,
                            recentDonations,
                            community,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Quick Actions
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                showAddFinancialCaseSheet(context),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.add_circle_outline, size: 18),
                            label: Text(
                              l10n.tr('حالة دعم مادي', 'Financial Case'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                showAddMedicalNeedCaseSheet(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.bloodtype_outlined, size: 18),
                            label: Text(
                              l10n.tr('حالة دواء / دم', 'Med / Blood'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Active Financial Cases Preview
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.tr('حالات الدعم المادي النشطة',
                              'Active Financial Cases'),
                          style: Styles.text16BlackW700(context),
                        ),
                        TextButton(
                          onPressed: () => onNavigateTab?.call(1),
                          child: Text(
                            l10n.tr('عرض الكل', 'View All'),
                            style: Styles.text11PrimaryW600(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (financialCases.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.lavenderCard(context),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            l10n.tr('لا توجد حالات دعم مادي حالياً',
                                'No financial cases yet'),
                            style: Styles.text12Gray(context),
                          ),
                        ),
                      )
                    else
                      ...financialCases.take(3).map(
                        (c) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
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
                                    child: Text(
                                      c.title,
                                      style: Styles.text14BlackW700(context),
                                    ),
                                  ),
                                  Text(
                                    '${c.percent}%',
                                    style: Styles.text12BlackW700(context)
                                        .copyWith(color: primary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: c.progress,
                                  minHeight: 7,
                                  backgroundColor:
                                      AppColors.lavenderCard(context),
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(primary),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.tr(
                                      'تم جمع: ${c.formattedCollected}',
                                      'Raised: ${c.collectedAmount.toStringAsFixed(0)} EGP',
                                    ),
                                    style: Styles.text11GrayW500(context),
                                  ),
                                  Text(
                                    l10n.tr(
                                      'المتبقي: ${c.formattedRemaining}',
                                      'Remaining: ${c.remainingAmount.toStringAsFixed(0)} EGP',
                                    ),
                                    style: Styles.text11PrimaryW600(context),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),

                    // Donation Receipts Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.tr(
                            'سجل إيصالات التبرعات (${recentDonations.length})',
                            'Donation Receipts (${recentDonations.length})',
                          ),
                          style: Styles.text16BlackW700(context),
                        ),
                        if (recentDonations.isNotEmpty)
                          TextButton(
                            onPressed: () => _showReceiptsSheet(
                              context,
                              recentDonations,
                              community,
                            ),
                            child: Text(
                              l10n.tr('عرض الكل', 'View All'),
                              style: Styles.text11PrimaryW600(context),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (recentDonations.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.lavenderCard(context),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            l10n.tr('لا توجد إيصالات تبرعات بعد',
                                'No donation receipts yet'),
                            style: Styles.text12Gray(context),
                          ),
                        ),
                      )
                    else
                      ...recentDonations.take(3).map(
                        (receipt) => _ReceiptCard(
                          receipt: receipt,
                          caseTitle: _resolveCaseTitle(community, receipt.caseId, l10n),
                        ),
                      ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _resolveCaseTitle(
    CommunityModel community,
    String caseId,
    AppLocalizations l10n,
  ) {
    for (final c in community.financialSupports) {
      if (c.id == caseId) return c.title;
    }
    return l10n.tr('حالة دعم مادي', 'Financial Support Case');
  }

  void _showReceiptsSheet(
    BuildContext context,
    List<DonationReceipt> receipts,
    CommunityModel community,
  ) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border(sheetCtx),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.tr(
                      'سجل إيصالات التبرعات الواردة (${receipts.length})',
                      'Incoming Donation Receipts (${receipts.length})',
                    ),
                    style: Styles.text16BlackW700(sheetCtx),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: receipts.isEmpty
                        ? Center(
                            child: Text(
                              l10n.tr('لا توجد إيصالات بعد', 'No receipts yet'),
                              style: Styles.text12Gray(sheetCtx),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollCtrl,
                            itemCount: receipts.length,
                            itemBuilder: (_, idx) => _ReceiptCard(
                              receipt: receipts[idx],
                              caseTitle: _resolveCaseTitle(
                                community,
                                receipts[idx].caseId,
                                l10n,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  final DonationReceipt receipt;
  final String caseTitle;

  const _ReceiptCard({
    required this.receipt,
    required this.caseTitle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final isVodafone = receipt.method == DonationPaymentMethod.vodafoneCash;
    final methodLabel = isVodafone
        ? l10n.tr('فودافون كاش', 'Vodafone Cash')
        : l10n.tr('بطاقة بنكية', 'Credit Card');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.successBg(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isVodafone
                  ? Icons.phone_android_rounded
                  : Icons.credit_card_rounded,
              color: AppColors.successText(context),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caseTitle,
                  style: Styles.text12BlackW700(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '$methodLabel • ${l10n.formatDate(receipt.donatedAt)}',
                  style: Styles.text11GrayW500(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            l10n.tr(
              '+${receipt.amount.toStringAsFixed(0)} ج.م',
              '+${receipt.amount.toStringAsFixed(0)} EGP',
            ),
            style: Styles.text14BlackW700(context).copyWith(
              color: AppColors.successText(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrgStatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _OrgStatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Text(
                  value,
                  style: Styles.text20BlackW700(context).copyWith(color: color),
                ),
              ],
            ),
            Text(
              label,
              style: Styles.text12W500(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
