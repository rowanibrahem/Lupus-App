import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/member_profile_sheet.dart';

class FriendChatView extends StatefulWidget {
  final SupportMember? member;
  const FriendChatView({super.key, this.member});

  @override
  State<FriendChatView> createState() => _FriendChatViewState();
}

class _FriendChatViewState extends State<FriendChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  SupportMember _resolveMember(PsychologicalSupportState state) {
    if (widget.member != null) return widget.member!;
    return state.allMembers.first;
  }

  void _sendMessage(SupportMember peer, bool isArabic) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final cubit = context.read<PsychologicalSupportCubit>();
    cubit.sendPrivateMessage(peer, text);
    _messageController.clear();
    _scrollToBottom();

    // Friendly simulated reply
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      final replies = isArabic
          ? [
              'شكرًا لمشاركتك! أنا هنا أسمعك دايمًا 💜',
              'فاهماكِ جدًا، كلنا معاكِ في كل خطوة 🌸',
              'أنتِ قوية وربنا يقويكِ دايمًا 🤍',
            ]
          : [
              'Thank you for sharing! I am always here to listen 💜',
              'I completely understand, we are with you every step 🌸',
              'You are so strong, keep going 🤍',
            ];
      replies.shuffle();
      cubit.receiveSimulatedPrivateReply(peer, replies.first);
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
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

  void _startCall(SupportMember peer, {required bool isVideo}) {
    final session = ActiveTherapySession(
      id: 'private_${peer.id}',
      titleAr: 'مكالمة مع ${peer.nameAr}',
      titleEn: 'Call with ${peer.nameEn}',
      hostAr: peer.nameAr,
      hostEn: peer.nameEn,
      scheduleAr: 'مباشر الآن',
      scheduleEn: 'Live Now',
      isLive: true,
      isVideo: isVideo,
      participantsCount: 2,
    );
    Navigator.pushNamed(context, Routes.liveSession, arguments: session);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
      builder: (context, state) {
        final peer = _resolveMember(state);
        final messages = state.privateMessages[peer.id] ?? const [];

        return Scaffold(
          appBar: AppBar(
            backgroundColor:
                isDark ? AppColors.deepBlue : const Color(0xFFD5C4FB),
            elevation: 0,
            titleSpacing: 0,
            title: GestureDetector(
              onTap: () => showMemberProfileSheet(context, peer),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: AssetImage(peer.avatar),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          peer.name(l10n.isArabic),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Styles.text14BlackW700(context),
                        ),
                        if (peer.isOnline)
                          Text(
                            l10n.onlineNow,
                            style: Styles.text11GrayW500(context).copyWith(
                              color: isDark
                                  ? AppColors.successTextDark
                                  : AppColors.successTextLight,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: l10n.videoCallLabel,
                icon: Icon(
                  Icons.videocam_outlined,
                  color: AppColors.textPrimary(context),
                ),
                onPressed: () => _startCall(peer, isVideo: true),
              ),
              IconButton(
                tooltip: l10n.audioCallLabel,
                icon: Icon(
                  Icons.call_outlined,
                  color: AppColors.textPrimary(context),
                ),
                onPressed: () => _startCall(peer, isVideo: false),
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
                Expanded(
                  child: messages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 34,
                                  backgroundImage: AssetImage(peer.avatar),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  peer.name(l10n.isArabic),
                                  style: Styles.text14BlackW700(context),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.privateChatTitle,
                                  style: Styles.text12W500(context).copyWith(
                                    color: isDark
                                        ? AppColors.graySoft
                                        : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final msg = messages[index];
                            final isMe = msg.isMe;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                mainAxisAlignment: isMe
                                    ? MainAxisAlignment.end
                                    : MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (!isMe) ...[
                                    CircleAvatar(
                                      radius: 17,
                                      backgroundImage: AssetImage(peer.avatar),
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
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.06),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        msg.text,
                                        style:
                                            Styles.text12W500(context).copyWith(
                                          color: isMe && isDark
                                              ? Colors.white
                                              : AppColors.textPrimary(context),
                                          height: 1.55,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),

                // Input Bar
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.attachmentSent),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.attach_file_rounded,
                            color: isDark
                                ? AppColors.whiteSoft
                                : AppColors.blackColor,
                            size: 22,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.attachmentSent),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.image_outlined,
                            color: isDark
                                ? AppColors.whiteSoft
                                : AppColors.blackColor,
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
                                    controller: _messageController,
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: (_) =>
                                        _sendMessage(peer, l10n.isArabic),
                                    style: Styles.text12W500(context).copyWith(
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: l10n.messageHint,
                                      hintStyle:
                                          Styles.text12W500(context).copyWith(
                                        color: isDark
                                            ? AppColors.graySoft
                                            : Colors.white
                                                .withValues(alpha: 0.9),
                                      ),
                                      filled: false,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.voiceNoteSent),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.mic_none_rounded,
                                    color: isDark
                                        ? AppColors.whiteSoft
                                        : Colors.black87,
                                    size: 21,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          onPressed: () => _sendMessage(peer, l10n.isArabic),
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
