import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AwarenessShareHelper {
  static Future<void> shareToWhatsApp(BuildContext context, String text) async {
    final l10n = context.l10n;
    final encoded = Uri.encodeComponent(text);
    final waUri = Uri.parse('https://wa.me/?text=$encoded');

    try {
      final launched = await launchUrl(
        waUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        Clipboard.setData(ClipboardData(text: text));
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.shareWhatsAppError),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } catch (_) {
      if (context.mounted) {
        Clipboard.setData(ClipboardData(text: text));
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.shareWhatsAppError),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }
  }

  static Future<void> shareViaSystem(String text) async {
    await Share.share(text);
  }

  /// Opens a modern Share Sheet with WhatsApp, System Share, App Friends, & Copy.
  static void copyAndOfferSend(BuildContext context, String text) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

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
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border(sheetContext),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.shareOptionsTitle,
                  style: Styles.text16BlackW700(sheetContext),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderCard(sheetContext),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.subtleBorder(sheetContext),
                    ),
                  ),
                  child: Text(
                    text,
                    style: Styles.text12GrayW400(sheetContext).copyWith(
                      color: AppColors.textPrimary(sheetContext),
                      height: 1.45,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 14),
                _ShareOptionTile(
                  icon: Icons.chat_rounded,
                  iconColor: const Color(0xFF25D366),
                  title: l10n.shareViaWhatsApp,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    shareToWhatsApp(context, text);
                  },
                ),
                const SizedBox(height: 8),
                _ShareOptionTile(
                  icon: Icons.ios_share_rounded,
                  iconColor: primary,
                  title: l10n.shareViaApps,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    shareViaSystem(text);
                  },
                ),
                const SizedBox(height: 8),
                _ShareOptionTile(
                  icon: Icons.people_alt_outlined,
                  iconColor: const Color(0xFF4F46E5),
                  title: l10n.sendInAppFriendsBtn,
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: text));
                    Navigator.of(sheetContext).pop();
                    Navigator.of(context).pushNamed(Routes.friends);
                  },
                ),
                const SizedBox(height: 8),
                _ShareOptionTile(
                  icon: Icons.copy_rounded,
                  iconColor: AppColors.textSecondary(sheetContext),
                  title: l10n.copyMessageBtn,
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: text));
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.copiedToShareSnack,
                            style: const TextStyle(color: Colors.white),
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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

class _ShareOptionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _ShareOptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.subtleBorder(context)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Styles.text14BlackW700(context),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.textSecondary(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AwarenessHeroHeader extends StatelessWidget {
  const AwarenessHeroHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: isDark
                ? const [Color(0xFF4C1D95), Color(0xFF6D28D9), Color(0xFF312E81)]
                : const [Color(0xFF6518C8), Color(0xFF8B5CF6), Color(0xFFA855F7)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary(context)
                  .withValues(alpha: isDark ? 0.3 : 0.24),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -14,
              bottom: -14,
              child: Opacity(
                opacity: 0.16,
                child: Image.asset(
                  AssetImages.awarenessRibbon,
                  width: 112,
                  height: 112,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            PositionedDirectional(
              top: -30,
              start: -24,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.awarenessHeroTitle,
                    style: Styles.text16WhiteW700(context),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.awarenessHeroSub,
                    style: Styles.text12WhiteW400(context).copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AwarenessDisclaimerBanner extends StatelessWidget {
  const AwarenessDisclaimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.warningBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.warningColor.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.warningColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.medicalDisclaimerText,
              style: Styles.text11GrayW500(context).copyWith(
                color: AppColors.warningText(context),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
