import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/member_profile_sheet.dart';

class FriendsView extends StatefulWidget {
  const FriendsView({super.key});

  @override
  State<FriendsView> createState() => _FriendsViewState();
}

class _FriendsViewState extends State<FriendsView> {
  int _selectedTab = 0;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDiscoverFriendsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return BlocBuilder<PsychologicalSupportCubit,
            PsychologicalSupportState>(
          builder: (context, state) {
            final l10n = context.l10n;
            final primary = AppColors.primary(context);
            final suggestions = state.suggestedMembers;

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.5,
              minChildSize: 0.3,
              maxChildSize: 0.8,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.discoverFriendsTitle,
                          style: Styles.text16BlackW700(context),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: AppColors.border(context)),
                    Expanded(
                      child: suggestions.isEmpty
                          ? Center(
                              child: Text(
                                l10n.noNewSuggestions,
                                style: Styles.text13GrayW400(context),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: suggestions.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final member = suggestions[index];
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.lavenderCard(context),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pop(sheetContext);
                                          showMemberProfileSheet(
                                              context, member);
                                        },
                                        child: CircleAvatar(
                                          radius: 22,
                                          backgroundImage:
                                              AssetImage(member.avatar),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () {
                                            Navigator.pop(sheetContext);
                                            showMemberProfileSheet(
                                                context, member);
                                          },
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                member.name(l10n.isArabic),
                                                style: Styles.text12BlackW700(
                                                    context),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                member.bio(l10n.isArabic),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Styles.text11GrayW500(
                                                    context),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          context
                                              .read<
                                                  PsychologicalSupportCubit>()
                                              .addFriend(member.id);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  l10n.friendRequestAccepted),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: primary,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: Text(
                                          l10n.addFriendBtn,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.friendsScreenTitle,
        actions: [
          IconButton(
            tooltip: l10n.discoverFriendsTitle,
            onPressed: () => _showDiscoverFriendsSheet(context),
            icon: Icon(
              Icons.add_box_outlined,
              color: AppColors.textPrimary(context),
            ),
          ),
        ],
      ),
      body: BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
        builder: (context, state) {
          final friends = state.friends.where((f) {
            if (_query.isEmpty) return true;
            return f.name(l10n.isArabic).toLowerCase().contains(_query);
          }).toList();

          final requests = state.friendRequests.where((f) {
            if (_query.isEmpty) return true;
            return f.name(l10n.isArabic).toLowerCase().contains(_query);
          }).toList();

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding, vertical: 10),
                  child: Column(
                    children: [
                      _TopTabs(
                        selectedTab: _selectedTab,
                        requestsCount: state.friendRequests.length,
                        onChanged: (index) =>
                            setState(() => _selectedTab = index),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _searchController,
                        onChanged: (v) =>
                            setState(() => _query = v.trim().toLowerCase()),
                        decoration: InputDecoration(
                          hintText: l10n.searchFriendsHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          filled: true,
                          fillColor: AppColors.softSurface(context),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide:
                                BorderSide(color: AppColors.border(context)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide:
                                BorderSide(color: AppColors.border(context)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: _selectedTab == 0
                            ? (friends.isEmpty
                                ? Center(
                                    child: Text(
                                      l10n.noFriendsYet,
                                      style: Styles.text13GrayW400(context),
                                    ),
                                  )
                                : ListView.separated(
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: friends.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) =>
                                        _FriendCard(member: friends[index]),
                                  ))
                            : (requests.isEmpty
                                ? Center(
                                    child: Text(
                                      l10n.noFriendRequests,
                                      style: Styles.text13GrayW400(context),
                                    ),
                                  )
                                : ListView.separated(
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: requests.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) =>
                                        _FriendRequestCard(
                                            member: requests[index]),
                                  )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TopTabs extends StatelessWidget {
  final int selectedTab;
  final int requestsCount;
  final ValueChanged<int> onChanged;

  const _TopTabs({
    required this.selectedTab,
    required this.requestsCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.border(context).withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          _tab(
            context: context,
            title: l10n.friendsScreenTitle,
            index: 0,
            primary: primary,
          ),
          _tab(
            context: context,
            title: requestsCount > 0
                ? '${l10n.friendRequestsTab} ($requestsCount)'
                : l10n.friendRequestsTab,
            index: 1,
            primary: primary,
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required BuildContext context,
    required String title,
    required int index,
    required Color primary,
  }) {
    final isSelected = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          decoration: BoxDecoration(
            color: isSelected ? primary : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: Styles.text12W500(context).copyWith(
              color:
                  isSelected ? Colors.white : AppColors.textPrimary(context),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _FriendCard extends StatelessWidget {
  final SupportMember member;
  const _FriendCard({required this.member});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(
        Routes.friendChat,
        arguments: member,
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border(context).withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => showMemberProfileSheet(context, member),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundImage: AssetImage(member.avatar),
                  ),
                  if (member.isOnline)
                    PositionedDirectional(
                      bottom: 0,
                      end: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.successColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.lavenderCard(context),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name(l10n.isArabic),
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member.bio(l10n.isArabic),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Styles.text12GrayW400(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                color: primary,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendRequestCard extends StatelessWidget {
  final SupportMember member;
  const _FriendRequestCard({required this.member});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<PsychologicalSupportCubit>();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border(context).withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => showMemberProfileSheet(context, member),
            child: CircleAvatar(
              radius: 23,
              backgroundImage: AssetImage(member.avatar),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name(l10n.isArabic),
                  style: Styles.text14BlackW700(context),
                ),
                const SizedBox(height: 3),
                Text(
                  member.bio(l10n.isArabic),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Styles.text11GrayW500(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  cubit.acceptFriendRequest(member.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.friendRequestAccepted),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.successBg(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    color: AppColors.successText(context),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  cubit.declineFriendRequest(member.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.friendRequestDeclined),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg(context),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.errorColor,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
