import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';

class OrganizationContributionsChatView extends StatefulWidget {
  const OrganizationContributionsChatView({super.key});

  @override
  State<OrganizationContributionsChatView> createState() =>
      _OrganizationContributionsChatViewState();
}

class _OrganizationContributionsChatViewState
    extends State<OrganizationContributionsChatView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _chatCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('المساهمات وشات الجمعية', 'Contributions & Chat')),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primary,
          unselectedLabelColor: AppColors.textSecondary(context),
          indicatorColor: primary,
          tabs: [
            Tab(text: l10n.tr('مساهمات المتبرعين', 'Donor Items')),
            Tab(text: l10n.tr('شات الجمعية', 'Association Chat')),
          ],
        ),
      ),
      body: BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
        builder: (context, state) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildContributionsTab(context, state),
              _buildChatTab(context, state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContributionsTab(
    BuildContext context,
    CommunitySupportState state,
  ) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final items = state.publicContributions;

    if (items.isEmpty) {
      return Center(
        child: Text(
          l10n.tr('لا توجد مساهمات عينية من المتبرعين حالياً',
              'No donor contributions yet'),
          style: Styles.text12Gray(context),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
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
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: AssetImage(item.donorAvatar),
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
                          '${item.donorName} • ${item.phone}',
                          style: Styles.text11GrayW500(context),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: item.isDelivered
                          ? AppColors.successBg(context)
                          : primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.isDelivered
                          ? l10n.tr('تم التسليم', 'Delivered')
                          : l10n.tr('متاح', 'Available'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: item.isDelivered
                            ? AppColors.successText(context)
                            : primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.description,
                style: Styles.text12GrayW400(context),
              ),
              if (item.itemName != null || item.quantity != null) ...[
                const SizedBox(height: 6),
                Text(
                  [
                    if (item.itemName != null) item.itemName!,
                    if (item.quantity != null) item.quantity!,
                    if (item.expiryDate != null) item.expiryDate!,
                  ].join(' • '),
                  style: Styles.text11PrimaryW600(context),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: item.isDelivered
                    ? OutlinedButton.icon(
                        onPressed: () => context
                            .read<CommunitySupportCubit>()
                            .toggleContributionStatus(item.id),
                        icon: const Icon(Icons.undo_rounded, size: 17),
                        label: Text(
                          l10n.tr('إعادة لمتاح', 'Mark as Available'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: () => context
                            .read<CommunitySupportCubit>()
                            .toggleContributionStatus(item.id),
                        icon: const Icon(Icons.check_circle_outline, size: 17),
                        label: Text(
                          l10n.tr('تأكيد الاستلام والتسليم لمريض',
                              'Mark as Delivered to Patient'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatTab(
    BuildContext context,
    CommunitySupportState state,
  ) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final threadId = state.myCommunity.id;
    final messages = state.messagesForThread(threadId);

    return Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Text(
                    l10n.tr(
                      'لا توجد رسائل بعد — ستظهر هنا رسائل المرضى والمتبرعين',
                      'No messages yet — patient & donor messages appear here',
                    ),
                    textAlign: TextAlign.center,
                    style: Styles.text12Gray(context),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isFromCharity = !msg.isFromUser;
                    return Align(
                      alignment: isFromCharity
                          ? AlignmentDirectional.centerStart
                          : AlignmentDirectional.centerEnd,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                        ),
                        decoration: BoxDecoration(
                          color: isFromCharity
                              ? primary
                              : AppColors.lavenderCard(context),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          msg.text,
                          style: TextStyle(
                            color: isFromCharity
                                ? Colors.white
                                : AppColors.textPrimary(context),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 92),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatCtrl,
                    decoration: InputDecoration(
                      hintText: l10n.tr(
                        'اكتب رد الجمعية هنا...',
                        'Write association reply...',
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                ),
                CircleAvatar(
                  backgroundColor: primary,
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 19),
                    onPressed: () {
                      final txt = _chatCtrl.text.trim();
                      if (txt.isEmpty) return;
                      context.read<CommunitySupportCubit>().sendCharityReply(
                            threadId: threadId,
                            text: txt,
                          );
                      _chatCtrl.clear();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
