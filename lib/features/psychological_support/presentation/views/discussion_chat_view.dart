import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/member_profile_sheet.dart';

class DiscussionChatView extends StatefulWidget {
  final String discussionId;

  const DiscussionChatView({super.key, required this.discussionId});

  @override
  State<DiscussionChatView> createState() => _DiscussionChatViewState();
}

class _DiscussionChatViewState extends State<DiscussionChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendReply() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<PsychologicalSupportCubit>().addComment(
          SupportContentType.discussion,
          widget.discussionId,
          text,
        );
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
      builder: (context, state) {
        final discussion = state.discussions.firstWhere(
          (d) => d.id == widget.discussionId,
          orElse: () => state.discussions.first,
        );
        // Display oldest -> newest in chat room
        final replies = discussion.comments.reversed.toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor:
                isDark ? AppColors.deepBlue : const Color(0xFFD5C4FB),
            elevation: 0,
            centerTitle: true,
            title: Text(
              l10n.discussionsTitle,
              style: Styles.text16BlackW700(context),
            ),
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [Color(0xFF1A163A), Color(0xFF0E162A)]
                    : const [Color(0xFFD5C4FB), Color(0xFFA78AE8)],
              ),
            ),
            child: Column(
              children: [
                // Pinned discussion topic card
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.deepBlue.withValues(alpha: 0.94)
                        : Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            showMemberProfileSheet(context, discussion.author),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundImage:
                                  AssetImage(discussion.author.avatar),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                discussion.author.name(l10n.isArabic),
                                style: Styles.text12BlackW700(context),
                              ),
                            ),
                            Text(
                              discussion.timeAgo(l10n.isArabic),
                              style: Styles.text11GrayW500(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        discussion.content,
                        style: Styles.text12W500(context).copyWith(height: 1.55),
                      ),
                    ],
                  ),
                ),

                // Replies as chat bubbles (matching Screenshot 2)
                Expanded(
                  child: replies.isEmpty
                      ? Center(
                          child: Text(
                            l10n.noCommentsYet,
                            style: Styles.text13WhiteW600(context),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                          itemCount: replies.length,
                          itemBuilder: (context, index) {
                            final reply = replies[index];
                            final isMe =
                                reply.author.id == state.currentUser.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                mainAxisAlignment: isMe
                                    ? MainAxisAlignment.end
                                    : MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (!isMe) ...[
                                    GestureDetector(
                                      onTap: () => showMemberProfileSheet(
                                          context, reply.author),
                                      child: CircleAvatar(
                                        radius: 17,
                                        backgroundImage:
                                            AssetImage(reply.author.avatar),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Flexible(
                                    child: Container(
                                      constraints: BoxConstraints(
                                        maxWidth:
                                            MediaQuery.sizeOf(context).width *
                                                0.72,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: isMe
                                            ? (isDark ? primary : Colors.white)
                                            : (isDark
                                                ? AppColors.deepBlue
                                                : Colors.white
                                                    .withValues(alpha: 0.94)),
                                        borderRadius:
                                            BorderRadiusDirectional.only(
                                          topStart: const Radius.circular(18),
                                          topEnd: const Radius.circular(18),
                                          bottomStart:
                                              Radius.circular(isMe ? 18 : 4),
                                          bottomEnd:
                                              Radius.circular(isMe ? 4 : 18),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (!isMe)
                                            GestureDetector(
                                              onTap: () =>
                                                  showMemberProfileSheet(
                                                      context, reply.author),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    bottom: 4),
                                                child: Text(
                                                  reply.author
                                                      .name(l10n.isArabic),
                                                  style: Styles.text11PrimaryW600(
                                                          context)
                                                      .copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          Text(
                                            reply.content,
                                            style: Styles.text12W500(context)
                                                .copyWith(
                                              color: isMe && isDark
                                                  ? Colors.white
                                                  : AppColors.textPrimary(
                                                      context),
                                              height: 1.55,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),

                // Input bar
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.deepBlue.withValues(alpha: 0.9)
                                  : Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.indigoDark
                                    : Colors.white.withValues(alpha: 0.85),
                                width: 1.2,
                              ),
                            ),
                            child: TextField(
                              controller: _controller,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _sendReply(),
                              style: Styles.text12W500(context).copyWith(
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              decoration: InputDecoration(
                                hintText: l10n.writeReplyHint,
                                hintStyle: Styles.text12W500(context).copyWith(
                                  color: isDark
                                      ? AppColors.graySoft
                                      : Colors.white.withValues(alpha: 0.9),
                                ),
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 11,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _sendReply,
                          icon: Icon(
                            Icons.send_rounded,
                            color: isDark
                                ? AppColors.purple
                                : AppColors.blackColor,
                            size: 24,
                          ),
                        ),
                      ],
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
