import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_chat_message_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';

class PharmacyChatBody extends StatefulWidget {
  final PharmacyModel pharmacy;
  final PharmacyMedicineModel? initialMedicine;

  const PharmacyChatBody({
    super.key,
    required this.pharmacy,
    this.initialMedicine,
  });

  @override
  State<PharmacyChatBody> createState() => _PharmacyChatBodyState();
}

class _PharmacyChatBodyState extends State<PharmacyChatBody> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  PharmacyMedicineModel? _attachedMedicine;
  bool _didInitPrefill = false;

  @override
  void initState() {
    super.initState();
    _attachedMedicine = widget.initialMedicine;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitPrefill && widget.initialMedicine != null) {
      _didInitPrefill = true;
      final l10n = context.l10n;
      _messageController.text = l10n.askAboutMedPrefill(
        widget.initialMedicine!.displayName(l10n.isArabic),
      );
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
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? overrideText]) async {
    final text = (overrideText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    final attached = _attachedMedicine;
    if (overrideText == null) {
      _messageController.clear();
    }
    setState(() => _attachedMedicine = null);

    final isArabic = context.l10n.isArabic;
    _scrollToBottom();
    await PharmacyViewModel.instance.sendChatMessage(
      pharmacy: widget.pharmacy,
      text: text,
      isArabic: isArabic,
      attachedMedicine: attached,
    );
    _scrollToBottom();
  }

  void _showMyMedsPicker(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final myMeds = MedicationViewModel.instance.medications;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.scaffoldBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border(sheetContext),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.chooseFromMyMedsTitle,
                  style: Styles.text16BlackW700(sheetContext),
                ),
                const SizedBox(height: 12),
                if (myMeds.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        l10n.noMyMedsAddedYet,
                        style: Styles.text12GrayW400(sheetContext),
                      ),
                    ),
                  )
                else
                  ...myMeds.map((med) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.medication_rounded, color: primary),
                      ),
                      title: Text(
                        med.name,
                        style: Styles.text14BlackW700(sheetContext),
                      ),
                      subtitle: med.scientificName != null
                          ? Text(
                              med.scientificName!,
                              style: Styles.text12GrayW400(sheetContext),
                            )
                          : null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        final queryText = l10n.askAboutMedPrefill(med.name);
                        _send(queryText);
                      },
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = PharmacyViewModel.instance;

    final quickQuestions = [
      l10n.quickAskStock,
      l10n.quickAskPrice,
      l10n.quickAskDelivery,
      l10n.quickAskInteraction,
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            final messages = vm.messagesForPharmacy(
              widget.pharmacy,
              isArabic: l10n.isArabic,
            );
            final typing = vm.isTyping(widget.pharmacy.id);

            return Column(
              children: [
                // Messages Area
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: messages.length + (typing ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (typing && index == messages.length) {
                        return Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lavenderCard(context),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              l10n.pharmacistTypingLabel,
                              style: Styles.text12GrayW400(context),
                            ),
                          ),
                        );
                      }
                      return _ChatBubble(message: messages[index]);
                    },
                  ),
                ),

                // Quick Questions Strip
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: quickQuestions.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return ActionChip(
                          avatar: Icon(
                            Icons.medication_liquid_rounded,
                            size: 16,
                            color: primary,
                          ),
                          label: Text(
                            l10n.sendFromMyMedsBtn,
                            style: Styles.text11PrimaryW600(context),
                          ),
                          backgroundColor: primary.withValues(
                            alpha: isDark ? 0.22 : 0.1,
                          ),
                          side: BorderSide(
                            color: primary.withValues(alpha: 0.35),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onPressed: () => _showMyMedsPicker(context),
                        );
                      }
                      final q = quickQuestions[index - 1];
                      return ActionChip(
                        label: Text(
                          q,
                          style: Styles.text11GrayW500(context).copyWith(
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        backgroundColor: isDark
                            ? AppColors.deepBlue
                            : AppColors.lavenderCard(context),
                        side: BorderSide(
                          color: AppColors.subtleBorder(context),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        onPressed: () => _send(q),
                      );
                    },
                  ),
                ),

                // Attached Medicine Preview (if opened from a specific med)
                if (_attachedMedicine != null)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.medication_rounded,
                          size: 18,
                          color: primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${_attachedMedicine!.displayName(l10n.isArabic)} • ${l10n.priceEgp(_attachedMedicine!.priceEgp)}',
                            style: Styles.text12BlackW700(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _attachedMedicine = null),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Message Composer
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            style: Styles.textStyle14(context).copyWith(
                              color: AppColors.textPrimary(context),
                            ),
                            decoration: InputDecoration(
                              hintText: l10n.typeMessageToPharmacistHint,
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.deepBlue
                                  : AppColors.lavenderCard(context),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: AppColors.subtleBorder(context),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: AppColors.subtleBorder(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => _send(),
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 46,
                              height: 46,
                              child: Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 20,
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
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final PharmacyChatMessageModel message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final isUser = message.isFromUser;
    final timeStr = l10n.formatTime(TimeOfDay.fromDateTime(message.sentAt));

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isUser
              ? primary
              : (isDark ? AppColors.deepBlue : AppColors.lavenderCard(context)),
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(18),
            topEnd: const Radius.circular(18),
            bottomStart: Radius.circular(isUser ? 18 : 4),
            bottomEnd: Radius.circular(isUser ? 4 : 18),
          ),
          border: isUser
              ? null
              : Border.all(color: AppColors.subtleBorder(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.attachedMedicine != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.medication_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        message.attachedMedicine!.displayName(l10n.isArabic),
                        style: Styles.text10BlackW600(context)
                            .copyWith(color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Text(
              message.text,
              style: Styles.textStyle14(context).copyWith(
                color: isUser
                    ? Colors.white
                    : AppColors.textPrimary(context),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              timeStr,
              style: Styles.text10GrayW500(context).copyWith(
                color: isUser
                    ? Colors.white.withValues(alpha: 0.78)
                    : AppColors.textSecondary(context),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
