import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/community_card.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/contribution_card.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/medicine_card.dart';

class CommunitiesSupportView extends StatefulWidget {
  const CommunitiesSupportView({
    super.key,
    this.initialMainTab = 0,
    this.initialDonationsSubTab = 0,
  });

  final int initialMainTab;
  final int initialDonationsSubTab;

  @override
  State<CommunitiesSupportView> createState() => _CommunitiesSupportViewState();
}

class _CommunitiesSupportViewState extends State<CommunitiesSupportView> {
  final TextEditingController _searchController = TextEditingController();
  late int _mainTab; // 0 = Charities, 1 = Donations
  late int _donationsSubTab; // 0 = Contributions, 1 = Medicines & Blood
  String _query = '';

  @override
  void initState() {
    super.initState();
    _mainTab = widget.initialMainTab.clamp(0, 1);
    _donationsSubTab = widget.initialDonationsSubTab.clamp(0, 1);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CommunityModel> _filterCommunities(List<CommunityModel> items) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((c) {
      if (c.name.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q) ||
          c.location.toLowerCase().contains(q)) {
        return true;
      }
      return c.financialSupports.any((f) => f.title.toLowerCase().contains(q));
    }).toList();
  }

  List<ContributionItem> _filterContributions(List<ContributionItem> items) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          item.donorName.toLowerCase().contains(q) ||
          (item.itemName?.toLowerCase().contains(q) ?? false) ||
          (item.location?.toLowerCase().contains(q) ?? false) ||
          (item.communityName?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<MedicalNeedCase> _filterMedicines(List<MedicalNeedCase> items) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          (item.location?.toLowerCase().contains(q) ?? false) ||
          item.organizationLabel.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openAddDonation() async {
    final result = await Navigator.pushNamed(
      context,
      Routes.addDonation,
      arguments: {
        'communityId': null, // Public donation by default (user can pick a charity or keep general)
        'isCharityContext': false,
        'initialSubTab': _donationsSubTab,
      },
    );
    if (result is int && mounted) {
      setState(() {
        _mainTab = 1;
        _donationsSubTab = result.clamp(0, 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.tr(
          'الجمعيات والدعم المجتمعي',
          'Charities & Community Support',
        ),
      ),
      floatingActionButton: _mainTab == 1
          ? FloatingActionButton.extended(
              onPressed: _openAddDonation,
              backgroundColor: AppColors.primary(context),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: Text(
                l10n.tr('أضف تبرعك', 'Add Donation'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      body: BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top Main Tabs: الجمعيات | التبرعات ──────────
                _buildMainTabs(context).paddingBottom(14),

                // ── Search Bar ──────────────────────────────────
                TextFormField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _query = val),
                  decoration: InputDecoration(
                    hintText: _mainTab == 0
                        ? l10n.tr(
                            'ابحث عن جمعية أو نشاط...',
                            'Search for a charity or activity...',
                          )
                        : l10n.tr(
                            'ابحث عن دواء، مساهمة، أو حالة...',
                            'Search for a medicine, donation, or case...',
                          ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close,
                                color: AppColors.textSecondary(context),
                                size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : Icon(Icons.search,
                            color: AppColors.textSecondary(context)),
                  ),
                ).paddingBottom(14),

                // ── Tab Body ────────────────────────────────────
                if (_mainTab == 0)
                  ..._buildCharitiesTab(context, state)
                else
                  ..._buildDonationsTab(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainTabs(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(26),
        border: isDark ? Border.all(color: AppColors.indigoDark) : null,
      ),
      child: Row(
        children: [
          _buildMainTabItem(
            context: context,
            label: l10n.tr('الجمعيات', 'Charities'),
            icon: Icons.apartment_rounded,
            selected: _mainTab == 0,
            onTap: () => setState(() {
              _mainTab = 0;
              _searchController.clear();
              _query = '';
            }),
          ),
          _buildMainTabItem(
            context: context,
            label: l10n.tr('التبرعات', 'Donations'),
            icon: Icons.volunteer_activism_outlined,
            selected: _mainTab == 1,
            onTap: () => setState(() {
              _mainTab = 1;
              _searchController.clear();
              _query = '';
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTabItem({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 42,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? Colors.white
                    : AppColors.textSecondary(context),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Colors.white
                          : AppColors.textSecondary(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCharitiesTab(
      BuildContext context, CommunitySupportState state) {
    final l10n = context.l10n;
    final filtered = _filterCommunities(state.communities);

    return [
      Text(
        l10n.tr('جمعيات موصى بها', 'Recommended Charities'),
        style: Styles.text14BlackW700(context),
      ).paddingBottom(12),
      Expanded(
        child: filtered.isEmpty
            ? Center(
                child: Text(
                  l10n.tr(
                    'لا توجد جمعيات مطابقة لبحثك',
                    'No charities match your search',
                  ),
                  style: Styles.text12GrayW400(context),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    CommunityCard(community: filtered[index]),
              ),
      ),
    ];
  }

  List<Widget> _buildDonationsTab(
      BuildContext context, CommunitySupportState state) {
    final l10n = context.l10n;
    final contributions = _filterContributions(state.publicContributions);
    final medicines = _filterMedicines(state.publicMedicalCases);

    return [
      // ── Sub-tabs: مساهمات | أدوية وحالات ──────────────────
      Row(
        children: [
          _buildSubTabChip(
            context: context,
            label: l10n.tr(
              'مساهمات (${state.publicContributions.length})',
              'Contributions (${state.publicContributions.length})',
            ),
            selected: _donationsSubTab == 0,
            onTap: () => setState(() => _donationsSubTab = 0),
          ),
          const SizedBox(width: 10),
          _buildSubTabChip(
            context: context,
            label: l10n.tr(
              'أدوية وحالات (${state.publicMedicalCases.length})',
              'Medicines & Cases (${state.publicMedicalCases.length})',
            ),
            selected: _donationsSubTab == 1,
            onTap: () => setState(() => _donationsSubTab = 1),
          ),
        ],
      ).paddingBottom(12),

      Expanded(
        child: _donationsSubTab == 0
            ? (contributions.isEmpty
                ? Center(
                    child: Text(
                      l10n.tr(
                        'لا توجد مساهمات مطابقة حالياً، اضغط "أضف تبرعك" لنشر مساهمة جديدة',
                        'No matching contributions yet. Tap "Add Donation" to post one',
                      ),
                      textAlign: TextAlign.center,
                      style: Styles.text12GrayW400(context),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 92),
                    itemCount: contributions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        ContributionCard(contribute: contributions[index]),
                  ))
            : (medicines.isEmpty
                ? Center(
                    child: Text(
                      l10n.tr(
                        'لا توجد حالات أدوية أو تبرع بالدم مطابقة',
                        'No matching medicine or blood donation cases',
                      ),
                      textAlign: TextAlign.center,
                      style: Styles.text12GrayW400(context),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 92),
                    itemCount: medicines.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        MedicineCard(medicine: medicines[index]),
                  )),
      ),
    ];
  }

  Widget _buildSubTabChip({
    required BuildContext context,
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
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary(context).withValues(alpha: 0.14)
                : AppColors.surface(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.primary(context)
                  : AppColors.subtleBorder(context),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected
                    ? AppColors.primary(context)
                    : AppColors.textSecondary(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
