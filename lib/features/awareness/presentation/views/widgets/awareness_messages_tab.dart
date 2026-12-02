import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/view_models/awareness_view_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessMessagesTab extends StatelessWidget {
  const AwarenessMessagesTab({super.key});

  void _showAddPositiveMessageSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.scaffoldBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddPositiveMessageSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = AwarenessViewModel.instance;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final messages = vm.shareableMessages;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.shareMessagesIntro,
                style: Styles.text12GrayW400(context).copyWith(height: 1.55),
              ),
              const SizedBox(height: 12),

              // Add Positive Message CTA Banner
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showAddPositiveMessageSheet(context),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
                  label: Text(l10n.addPositiveMessageBtn),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              ...messages.map((msg) {
                final text = msg.text(isAr);
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: isDark ? msg.darkGradient : msg.lightGradient,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: primary.withValues(alpha: isDark ? 0.3 : 0.16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isDark ? Colors.black : primary)
                            .withValues(alpha: isDark ? 0.25 : 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(21),
                    child: Stack(
                      children: [
                        PositionedDirectional(
                          end: -14,
                          top: -14,
                          child: Icon(
                            msg.icon,
                            size: 92,
                            color: primary.withValues(
                              alpha: isDark ? 0.12 : 0.08,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface(context)
                                      .withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  msg.tag(isAr),
                                  style: Styles.text11PrimaryW600(context),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '"$text"',
                                style: Styles.textStyle14(context).copyWith(
                                  color: AppColors.textPrimary(context),
                                  fontWeight: FontWeight.w600,
                                  height: 1.65,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          AwarenessShareHelper.shareToWhatsApp(
                                        context,
                                        text,
                                      ),
                                      icon: const Icon(
                                        Icons.chat_rounded,
                                        size: 16,
                                        color: Color(0xFF25D366),
                                      ),
                                      label: Text(
                                        l10n.shareViaWhatsApp,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor:
                                            AppColors.surface(context)
                                                .withValues(alpha: 0.78),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 9,
                                          horizontal: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          AwarenessShareHelper.copyAndOfferSend(
                                        context,
                                        text,
                                      ),
                                      icon: const Icon(
                                        Icons.share_rounded,
                                        size: 16,
                                      ),
                                      label: Text(
                                        l10n.sendToFriendBtn,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 9,
                                          horizontal: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _AddPositiveMessageSheet extends StatefulWidget {
  const _AddPositiveMessageSheet();

  @override
  State<_AddPositiveMessageSheet> createState() =>
      _AddPositiveMessageSheetState();
}

class _AddPositiveMessageSheetState extends State<_AddPositiveMessageSheet> {
  final TextEditingController _tagController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  int _selectedTheme = 0;
  String? _error;

  static const _palettes = [
    (
      light: [Color(0xFFFCE7F3), Color(0xFFF3E8FF)],
      dark: [Color(0xFF3B1938), Color(0xFF231D4B)],
      dot: Color(0xFFDB2777),
      icon: Icons.favorite_rounded,
    ),
    (
      light: [Color(0xFFEDE9FE), Color(0xFFE0E7FF)],
      dark: [Color(0xFF271E54), Color(0xFF181C39)],
      dot: Color(0xFF7C3AED),
      icon: Icons.auto_awesome_rounded,
    ),
    (
      light: [Color(0xFFE0F2FE), Color(0xFFEDE9FE)],
      dark: [Color(0xFF132D46), Color(0xFF231D4B)],
      dot: Color(0xFF0284C7),
      icon: Icons.wb_sunny_rounded,
    ),
    (
      light: [Color(0xFFDCFCE7), Color(0xFFE0F2FE)],
      dark: [Color(0xFF14352A), Color(0xFF152940)],
      dot: Color(0xFF16A34A),
      icon: Icons.spa_rounded,
    ),
  ];

  @override
  void dispose() {
    _tagController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _publish() {
    final l10n = context.l10n;
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _error = l10n.pleaseWriteMessageError);
      return;
    }

    final tag = _tagController.text.trim().isEmpty
        ? (l10n.isArabic ? 'رسالة إيجابية 💜' : 'Positive Note 💜')
        : _tagController.text.trim();
    final palette = _palettes[_selectedTheme];

    AwarenessViewModel.instance.addPositiveMessage(
      tag: tag,
      text: body,
      lightGradient: palette.light,
      darkGradient: palette.dark,
      icon: palette.icon,
    );

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.positiveMessageAddedSnack,
            style: const TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.addPositiveMessageTitle,
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.positiveMessageTagLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _tagController,
              decoration: InputDecoration(
                hintText: l10n.positiveMessageTagHint,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.positiveMessageBodyLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _bodyController,
              maxLines: 3,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                hintText: l10n.positiveMessageBodyHint,
                errorText: _error,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.positiveMessageColorLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(_palettes.length, (i) {
                final p = _palettes[i];
                final selected = _selectedTheme == i;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTheme = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.dot,
                        border: Border.all(
                          color: selected
                              ? AppColors.textPrimary(context)
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 20,
                            )
                          : null,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _publish,
                child: Text(l10n.publishPositiveMessageBtn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
