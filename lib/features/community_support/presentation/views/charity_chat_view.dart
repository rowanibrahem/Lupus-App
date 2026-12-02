import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';

class CharityChatView extends StatefulWidget {
  const CharityChatView({
    super.key,
    required this.threadId,
    required this.peerName,
    this.peerAvatar = 'assets/images/chat6.png',
    this.peerSubtitle,
    this.isCharityChat = true,
    this.initialMessage,
  });

  final String threadId;
  final String peerName;
  final String peerAvatar;
  final String? peerSubtitle;
  final bool isCharityChat;
  final String? initialMessage;

  @override
  State<CharityChatView> createState() => _CharityChatViewState();
}

class _CharityChatViewState extends State<CharityChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();

  String? _pendingImagePath;
  String? _pendingAttachmentName;

  @override
  void initState() {
    super.initState();
    if (widget.initialMessage != null &&
        widget.initialMessage!.trim().isNotEmpty) {
      _messageController.text = widget.initialMessage!.trim();
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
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

  Future<void> _pickImage() async {
    final l10n = context.l10n;
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() => _pendingImagePath = picked.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('تعذر اختيار الصورة', 'Could not pick image')),
        ),
      );
    }
  }

  Future<void> _pickAttachment() async {
    final l10n = context.l10n;
    try {
      final result = await FilePicker.pickFiles();
      if (result != null && result.files.isNotEmpty && mounted) {
        setState(() => _pendingAttachmentName = result.files.first.name);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('تعذر إرفاق الملف', 'Could not attach file')),
        ),
      );
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty &&
        _pendingImagePath == null &&
        _pendingAttachmentName == null) {
      return;
    }

    context.read<CommunitySupportCubit>().sendChatMessage(
          threadId: widget.threadId,
          text: text,
          isCharityChat: widget.isCharityChat,
          imagePath: _pendingImagePath,
          attachmentName: _pendingAttachmentName,
        );

    _messageController.clear();
    setState(() {
      _pendingImagePath = null;
      _pendingAttachmentName = null;
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CommunitySupportCubit, CommunitySupportState>(
      listener: (context, state) => _scrollToBottom(),
      builder: (context, state) {
        final messages = state.messagesForThread(widget.threadId);

        return Scaffold(
          body: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.tr(
                              'ابدأ المحادثة مع ${widget.peerName} للتنسيق والاستلام 🤍',
                              'Start chatting with ${widget.peerName} to coordinate 🤍',
                            ),
                            textAlign: TextAlign.center,
                            style: Styles.text12GrayW400(context),
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                        itemCount: messages.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _ChatBubble(message: messages[index]),
                      ),
              ),
              if (_pendingImagePath != null || _pendingAttachmentName != null)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: AppColors.lavenderCard(context),
                  child: Row(
                    children: [
                      if (_pendingImagePath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(_pendingImagePath!),
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        ),
                      if (_pendingAttachmentName != null) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.attach_file, size: 18),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _pendingAttachmentName!,
                            overflow: TextOverflow.ellipsis,
                            style: Styles.text12BlackW700(context),
                          ),
                        ),
                      ] else
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              l10n.tr(
                                'صورة جاهزة للإرسال',
                                'Image ready to send',
                              ),
                            ),
                          ),
                        ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => setState(() {
                          _pendingImagePath = null;
                          _pendingAttachmentName = null;
                        }),
                      ),
                    ],
                  ),
                ),
              _buildInputBar(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        bottom: 24,
        left: 16,
        right: 16,
      ),
      decoration: Styles.primaryGradientDecoration,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            end: -20,
            top: -10,
            child: Opacity(
              opacity: 0.14,
              child: Image.asset(
                'assets/images/awareness_ribbon.png',
                width: 140,
                height: 140,
                fit: BoxFit.contain,
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: 0,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Transform.flip(
                  flipX: !isRtl,
                  child: SvgPicture.asset(
                    AssetImages.arrowLeft,
                    colorFilter: const ColorFilter.mode(
                      AppColors.whiteColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    widget.peerAvatar,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.peerName,
                textAlign: TextAlign.center,
                style: Styles.text16WhiteW700(context),
              ),
              if (widget.peerSubtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  widget.peerSubtitle!,
                  textAlign: TextAlign.center,
                  style: Styles.text12WhiteW400(context),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          border: Border(
            top: BorderSide(color: AppColors.subtleBorder(context)),
          ),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.tr('إرفاق ملف', 'Attach File'),
              onPressed: _pickAttachment,
              icon: Icon(
                Icons.attach_file_rounded,
                color: AppColors.textPrimary(context),
              ),
            ),
            IconButton(
              tooltip: l10n.tr('إرسال صورة', 'Send Photo'),
              onPressed: _pickImage,
              icon: Icon(
                Icons.image_outlined,
                color: AppColors.textPrimary(context),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.softSurface(context),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border(context)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: l10n.tr('رسالة', 'Message'),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.tr(
                                'الرسائل الصوتية ستتوفر قريباً',
                                'Voice messages coming soon',
                              ),
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Icon(
                        Icons.mic_none_rounded,
                        color: AppColors.textSecondary(context),
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: l10n.tr('إرسال', 'Send'),
              onPressed: _sendMessage,
              icon: Icon(
                Icons.send_rounded,
                color: AppColors.primary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final CharityChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;
    final bubbleColor = isUser
        ? AppColors.lavenderCard(context)
        : AppColors.softSurface(context);

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(16),
            border: AppColors.isDark(context)
                ? Border.all(color: AppColors.indigoDark)
                : null,
            boxShadow: AppColors.isDark(context)
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.imagePath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(message.imagePath!),
                    width: double.infinity,
                    height: 170,
                    fit: BoxFit.cover,
                  ),
                ),
                if (message.text.isNotEmpty) const SizedBox(height: 8),
              ] else if (message.assetImage != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    message.assetImage!,
                    width: double.infinity,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
                ),
                if (message.text.isNotEmpty) const SizedBox(height: 8),
              ],
              if (message.attachmentName != null) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.insert_drive_file_outlined,
                        size: 18, color: AppColors.primary(context)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        message.attachmentName!,
                        style: Styles.text12BlackW700(context),
                      ),
                    ),
                  ],
                ),
                if (message.text.isNotEmpty) const SizedBox(height: 6),
              ],
              if (message.text.isNotEmpty)
                Text(
                  message.text,
                  style: Styles.text12BlackW700(context).copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
