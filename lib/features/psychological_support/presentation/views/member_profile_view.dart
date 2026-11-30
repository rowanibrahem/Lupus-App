import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/community_post_card.dart';

class MemberProfileView extends StatefulWidget {
  final SupportMember member;

  const MemberProfileView({super.key, required this.member});

  @override
  State<MemberProfileView> createState() => _MemberProfileViewState();
}

class _MemberProfileViewState extends State<MemberProfileView> {
  int _selectedTab = 1; // 0: About Me, 1: My Posts (matches design)

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;

    return BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
      builder: (context, state) {
        final cubit = context.read<PsychologicalSupportCubit>();
        final member = state.allMembers.firstWhere(
          (m) => m.id == widget.member.id,
          orElse: () => widget.member,
        );
        final isFriend = cubit.isFriend(member.id);
        final isMe = member.id == state.currentUser.id;

        final memberPosts = [
          ...state.posts,
          ...state.stories,
          ...state.discussions,
        ].where((p) => p.author.id == member.id).toList();

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg(context),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Purple Gradient Curved Header (matching Screenshot 7)
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: isDark
                          ? const [
                              Color(0xFF4C1D95),
                              Color(0xFF6D28D9),
                              Color(0xFF2B1B69),
                            ]
                          : const [
                              Color(0xFF8B5CF6),
                              Color(0xFF6C18D8),
                              Color(0xFF5405BA),
                            ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(32),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 26),
                      child: Column(
                        children: [
                          // Back button
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // Avatar
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    width: 2.5,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 44,
                                  backgroundColor: Colors.white,
                                  backgroundImage: AssetImage(member.avatar),
                                ),
                              ),
                              if (member.isOnline)
                                PositionedDirectional(
                                  bottom: 4,
                                  end: 4,
                                  child: Container(
                                    width: 15,
                                    height: 15,
                                    decoration: BoxDecoration(
                                      color: AppColors.successColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            member.name(l10n.isArabic),
                            style: Styles.text16WhiteW700(context).copyWith(
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            member.isOnline
                                ? l10n.onlineNow
                                : l10n.offlineStatus,
                            style: Styles.text12WhiteW400(context).copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                          if (!isMe) ...[
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Add friend / Friends pill
                                _HeaderActionPill(
                                  icon: isFriend
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.person_add_alt_1_rounded,
                                  label: isFriend
                                      ? l10n.alreadyFriendsLabel
                                      : l10n.addFriendBtn,
                                  onTap: isFriend
                                      ? null
                                      : () {
                                          cubit.addFriend(member.id);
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
                                ),
                                const SizedBox(width: 14),
                                // Private chat pill
                                _HeaderActionPill(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  label: l10n.privateMessageBtn,
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    Routes.friendChat,
                                    arguments: member,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Body content
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPadding, 18, horizontalPadding, 28),
                      child: Column(
                        children: [
                          // Segmented Tabs ("نبذة عني" | "منشوراتي")
                          Container(
                            height: 46,
                            constraints: const BoxConstraints(maxWidth: 340),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.lavenderCard(context),
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: AppColors.border(context)
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                _ProfileTabButton(
                                  title: l10n.aboutMeTab,
                                  isSelected: _selectedTab == 0,
                                  primary: primary,
                                  onTap: () =>
                                      setState(() => _selectedTab = 0),
                                ),
                                _ProfileTabButton(
                                  title: l10n.myPostsTab,
                                  isSelected: _selectedTab == 1,
                                  primary: primary,
                                  onTap: () =>
                                      setState(() => _selectedTab = 1),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          if (_selectedTab == 0)
                            _AboutSection(
                              member: member,
                              postsCount: memberPosts.length,
                            )
                          else if (memberPosts.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 42),
                              child: Text(
                                l10n.noMemberPostsYet,
                                style: Styles.text13GrayW400(context),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: memberPosts.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 14),
                              itemBuilder: (context, index) =>
                                  CommunityPostCard(post: memberPosts[index]),
                            ),
                        ],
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

class _HeaderActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _HeaderActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: onTap == null ? 0.18 : 0.28),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTabButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final Color primary;
  final VoidCallback onTap;

  const _ProfileTabButton({
    required this.title,
    required this.isSelected,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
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

class _AboutSection extends StatelessWidget {
  final SupportMember member;
  final int postsCount;

  const _AboutSection({
    required this.member,
    required this.postsCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lavenderCard(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.border(context).withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.person_outline_rounded, color: primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    l10n.memberBioTitle,
                    style: Styles.text14BlackW700(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                member.bio(l10n.isArabic),
                style: Styles.text13GrayW400(context).copyWith(
                  color: AppColors.textPrimary(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.article_outlined,
                label: l10n.memberPostsStat,
                value: '$postsCount',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.circle,
                iconColor: member.isOnline
                    ? AppColors.successColor
                    : AppColors.graySoft,
                label: l10n.memberStatusStat,
                value: member.isOnline ? l10n.onlineNow : l10n.offlineStatus,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border(context).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor ?? primary, size: 20),
          const SizedBox(height: 8),
          Text(value, style: Styles.text14BlackW700(context)),
          const SizedBox(height: 3),
          Text(label, style: Styles.text11GrayW500(context)),
        ],
      ),
    );
  }
}
