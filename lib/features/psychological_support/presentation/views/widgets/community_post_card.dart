import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/member_profile_sheet.dart';

class CommunityPostCard extends StatefulWidget {
  final SupportPost post;

  const CommunityPostCard({super.key, required this.post});

  @override
  State<CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<CommunityPostCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final post = widget.post;
    final isLong = post.content.length > 120;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? AppColors.indigoDark
              : primary.withValues(alpha: 0.08),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              GestureDetector(
                onTap: () => showMemberProfileSheet(context, post.author),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.surface(context),
                      backgroundImage: AssetImage(post.author.avatar),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              post.author.name(l10n.isArabic),
                              style: Styles.text12BlackW700(context),
                            ),
                            if (post.visibility == PostVisibility.friends) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.group_rounded,
                                size: 13,
                                color: AppColors.textSecondary(context),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          post.timeAgo(l10n.isArabic),
                          style: Styles.text11GrayW500(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (post.isFeatured)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    size: 16,
                    color: AppColors.warningColor,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Body text with expandable Read More
          Text(
            post.content,
            maxLines: _expanded ? null : 3,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: Styles.text12W500(context).copyWith(
              height: 1.7,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isLong) ...[
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded ? l10n.showLess : l10n.readMore,
                style: Styles.text11PrimaryW600(context).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],

          const SizedBox(height: 14),
          Divider(height: 1, color: AppColors.border(context).withValues(alpha: 0.6)),
          const SizedBox(height: 10),

          // Actions Row
          Row(
            children: [
              // Like toggle + tap count to view reactions
              InkWell(
                onTap: () => context
                    .read<PsychologicalSupportCubit>()
                    .toggleLike(post.type, post.id),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Icon(
                    post.isLikedByMe
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 20,
                    color: post.isLikedByMe
                        ? primary
                        : AppColors.textSecondary(context),
                  ),
                ),
              ),
              InkWell(
                onTap: () => _showReactionsSheet(context, post),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    post.likes.length.toString(),
                    style: Styles.text12W500(context).copyWith(
                      color: post.isLikedByMe
                          ? primary
                          : AppColors.textPrimary(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Comments button
              InkWell(
                onTap: () => _showCommentsSheet(context, post.type, post.id),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.mode_comment_outlined,
                        size: 19,
                        color: AppColors.textSecondary(context),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        post.comments.length.toString(),
                        style: Styles.text12W500(context).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Share button
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.sharedSuccessSnack),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    Icons.share_outlined,
                    size: 19,
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showReactionsSheet(BuildContext context, SupportPost post) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        final l10n = context.l10n;
        final primary = AppColors.primary(context);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.45,
          minChildSize: 0.3,
          maxChildSize: 0.85,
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
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Row(
                    children: [
                      Text(
                        l10n.reactionsTitle,
                        style: Styles.text16BlackW700(context),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${post.likes.length}',
                          style: Styles.text11PrimaryW600(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: AppColors.border(context)),
                Expanded(
                  child: post.likes.isEmpty
                      ? Center(
                          child: Text(
                            l10n.noReactionsYet,
                            style: Styles.text13GrayW400(context),
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: post.likes.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final member = post.likes[index];
                            return InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                showMemberProfileSheet(context, member);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundImage:
                                          AssetImage(member.avatar),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        member.name(l10n.isArabic),
                                        style: Styles.text12BlackW700(context),
                                      ),
                                    ),
                                    Icon(
                                      Icons.favorite_rounded,
                                      color: primary,
                                      size: 22,
                                    ),
                                  ],
                                ),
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
  }

  void _showCommentsSheet(
      BuildContext context, SupportContentType type, String postId) {
    final commentController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: BlocBuilder<PsychologicalSupportCubit,
              PsychologicalSupportState>(
            builder: (context, state) {
              final l10n = context.l10n;
              final primary = AppColors.primary(context);
              final sourceList = switch (type) {
                SupportContentType.post => state.posts,
                SupportContentType.discussion => state.discussions,
                SupportContentType.story => state.stories,
              };
              final livePost = sourceList.firstWhere(
                (p) => p.id == postId,
                orElse: () => widget.post,
              );

              return DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.6,
                minChildSize: 0.35,
                maxChildSize: 0.9,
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
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                        child: Row(
                          children: [
                            Text(
                              l10n.commentsTitle,
                              style: Styles.text16BlackW700(context),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${livePost.comments.length}',
                                style: Styles.text11PrimaryW600(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: AppColors.border(context)),
                      Expanded(
                        child: livePost.comments.isEmpty
                            ? Center(
                                child: Text(
                                  l10n.noCommentsYet,
                                  style: Styles.text13GrayW400(context),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                padding: const EdgeInsets.all(16),
                                itemCount: livePost.comments.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 22,
                                  color: AppColors.border(context)
                                      .withValues(alpha: 0.5),
                                ),
                                itemBuilder: (context, index) {
                                  final comment = livePost.comments[index];
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pop(sheetContext);
                                          showMemberProfileSheet(
                                              context, comment.author);
                                        },
                                        child: CircleAvatar(
                                          radius: 19,
                                          backgroundImage: AssetImage(
                                              comment.author.avatar),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              comment.author
                                                  .name(l10n.isArabic),
                                              style: Styles.text12BlackW700(
                                                  context),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              comment.content,
                                              style: Styles.text12GrayW400(
                                                      context)
                                                  .copyWith(height: 1.55),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            comment.timeAgo(l10n.isArabic),
                                            style: Styles.text11GrayW500(
                                                context),
                                          ),
                                          const SizedBox(height: 6),
                                          InkWell(
                                            onTap: () => context
                                                .read<
                                                    PsychologicalSupportCubit>()
                                                .toggleCommentLike(
                                                  type,
                                                  postId,
                                                  comment.id,
                                                ),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Icon(
                                                comment.isLiked
                                                    ? Icons.favorite_rounded
                                                    : Icons
                                                        .favorite_border_rounded,
                                                size: 18,
                                                color: comment.isLiked
                                                    ? primary
                                                    : AppColors.textSecondary(
                                                        context),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                },
                              ),
                      ),
                      // Comment input bar
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface(context),
                          border: Border(
                            top: BorderSide(color: AppColors.border(context)),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: commentController,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: (val) {
                                    if (val.trim().isEmpty) return;
                                    context
                                        .read<PsychologicalSupportCubit>()
                                        .addComment(type, postId, val);
                                    commentController.clear();
                                  },
                                  decoration: InputDecoration(
                                    hintText: l10n.writeCommentHint,
                                    filled: true,
                                    fillColor: AppColors.softSurface(context),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(24),
                                      borderSide: BorderSide(
                                          color: AppColors.border(context)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(24),
                                      borderSide: BorderSide(
                                          color: AppColors.border(context)),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Material(
                                color: primary,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    if (commentController.text.trim().isEmpty) {
                                      return;
                                    }
                                    context
                                        .read<PsychologicalSupportCubit>()
                                        .addComment(
                                          type,
                                          postId,
                                          commentController.text,
                                        );
                                    commentController.clear();
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(11),
                                    child: Icon(
                                      Icons.send_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
