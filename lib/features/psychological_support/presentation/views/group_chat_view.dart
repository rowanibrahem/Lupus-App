import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/member_profile_sheet.dart';

class GroupChatView extends StatefulWidget {
  const GroupChatView({super.key});

  @override
  State<GroupChatView> createState() => _GroupChatViewState();
}

class _GroupChatViewState extends State<GroupChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    context.read<PsychologicalSupportCubit>().sendGroupMessage(text);
    _messageController.clear();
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

  void _showMembersSheet(
      BuildContext context, List<SupportMember> members) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final l10n = context.l10n;
        final primary = AppColors.primary(context);

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.35,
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
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                  child: Row(
                    children: [
                      Text(
                        l10n.groupMembersTitle,
                        style: Styles.text16BlackW700(context),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${members.length}',
                          style: Styles.text11PrimaryW600(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.tapMemberHint,
                      style: Styles.text11GrayW500(context),
                    ),
                  ),
                ),
                Divider(height: 1, color: AppColors.border(context)),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: members.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final member = members[index];
                      return InkWell(
                        onTap: () {
                          Navigator.pop(sheetContext);
                          showMemberProfileSheet(context, member);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundImage: AssetImage(member.avatar),
                                  ),
                                  if (member.isOnline)
                                    PositionedDirectional(
                                      bottom: 0,
                                      end: 0,
                                      child: Container(
                                        width: 11,
                                        height: 11,
                                        decoration: BoxDecoration(
                                          color: AppColors.successColor,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.surface(context),
                                            width: 1.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      member.name(l10n.isArabic),
                                      style: Styles.text12BlackW700(context),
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
                              IconButton(
                                tooltip: l10n.privateMessageBtn,
                                onPressed: () {
                                  Navigator.pop(sheetContext);
                                  Navigator.pushNamed(
                                    context,
                                    Routes.friendChat,
                                    arguments: member,
                                  );
                                },
                                icon: Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  color: primary,
                                  size: 20,
                                ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
      builder: (context, state) {
        final onlineCount = state.allMembers.where((m) => m.isOnline).length;
        final activeSession = state.activeSession;

        return Scaffold(
          extendBodyBehindAppBar: false,
          appBar: AppBar(
            backgroundColor:
                isDark ? AppColors.deepBlue : const Color(0xFFD5C4FB),
            elevation: 0,
            centerTitle: false,
            titleSpacing: 0,
            title: GestureDetector(
              onTap: () => _showMembersSheet(context, state.allMembers),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.groupChatTitle,
                    style: Styles.text16BlackW700(context),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.membersOnlineCount(onlineCount),
                    style: Styles.text11GrayW500(context).copyWith(
                      color: isDark
                          ? AppColors.successTextDark
                          : AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: l10n.groupMembersTitle,
                icon: Icon(
                  Icons.groups_rounded,
                  color: AppColors.textPrimary(context),
                ),
                onPressed: () => _showMembersSheet(context, state.allMembers),
              ),
            ],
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
                // Live therapeutic session banner (if active)
                if (activeSession != null && activeSession.isLive)
                  Container(
                    margin: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.deepBlue.withValues(alpha: 0.92)
                          : Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            activeSession.isVideo
                                ? Icons.videocam_rounded
                                : Icons.call_rounded,
                            color: primary,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.activeSessionBannerTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Styles.text12BlackW700(context),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.activeSessionBannerSub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Styles.text11GrayW500(context),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            Routes.liveSession,
                            arguments: activeSession,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            l10n.joinNowBtn,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Messages List
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    itemCount: state.groupMessages.length,
                    itemBuilder: (context, index) {
                      final msg = state.groupMessages[index];
                      return _GroupMessageBubble(
                        message: msg,
                        onTapSender: () =>
                            showMemberProfileSheet(context, msg.sender),
                      );
                    },
                  ),
                ),

                // Bottom Input Bar
                _ChatInputBar(
                  controller: _messageController,
                  onSend: _sendMessage,
                  onVoiceTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.voiceNoteSent),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  onAttachmentTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.attachmentSent),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GroupMessageBubble extends StatelessWidget {
  final SupportChatMessage message;
  final VoidCallback onTapSender;

  const _GroupMessageBubble({
    required this.message,
    required this.onTapSender,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final isMe = message.isMe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            GestureDetector(
              onTap: onTapSender,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.surface(context),
                backgroundImage: AssetImage(message.sender.avatar),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.72,
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe
                    ? (isDark ? primary : Colors.white)
                    : (isDark
                        ? AppColors.deepBlue
                        : Colors.white.withValues(alpha: 0.94)),
                borderRadius: BorderRadiusDirectional.only(
                  topStart: const Radius.circular(18),
                  topEnd: const Radius.circular(18),
                  bottomStart: Radius.circular(isMe ? 18 : 4),
                  bottomEnd: Radius.circular(isMe ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    GestureDetector(
                      onTap: onTapSender,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          message.sender.name(l10n.isArabic),
                          style: Styles.text11PrimaryW600(context).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Text(
                    message.text,
                    style: Styles.text12W500(context).copyWith(
                      color: isMe && isDark
                          ? Colors.white
                          : AppColors.textPrimary(context),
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
  }
}

class _ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onVoiceTap;
  final VoidCallback onAttachmentTap;

  const _ChatInputBar({
    required this.controller,
    required this.onSend,
    required this.onVoiceTap,
    required this.onAttachmentTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            IconButton(
              onPressed: onAttachmentTap,
              icon: Icon(
                Icons.attach_file_rounded,
                color: isDark ? AppColors.whiteSoft : AppColors.blackColor,
                size: 22,
              ),
            ),
            IconButton(
              onPressed: onAttachmentTap,
              icon: Icon(
                Icons.image_outlined,
                color: isDark ? AppColors.whiteSoft : AppColors.blackColor,
                size: 22,
              ),
            ),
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
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => onSend(),
                        style: Styles.text12W500(context).copyWith(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.messageHint,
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
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onVoiceTap,
                      icon: Icon(
                        Icons.mic_none_rounded,
                        color: isDark ? AppColors.whiteSoft : Colors.black87,
                        size: 21,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: onSend,
              icon: Icon(
                Icons.send_rounded,
                color: isDark ? AppColors.purple : AppColors.blackColor,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
