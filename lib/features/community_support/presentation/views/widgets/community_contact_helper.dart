import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';

class CommunityContactHelper {
  static void openWhatsApp(
    BuildContext context, {
    required String phone,
    String? message,
  }) {
    final l10n = context.l10n;
    final textToCopy = message != null && message.trim().isNotEmpty
        ? '$phone\n$message'
        : phone;
    Clipboard.setData(ClipboardData(text: textToCopy));
    _showContactDialog(
      context,
      icon: Icons.chat_rounded,
      iconColor: AppColors.successColor,
      title: l10n.tr('التواصل عبر واتساب', 'Contact via WhatsApp'),
      subtitle: l10n.tr(
        'تم نسخ الرقم${message != null ? ' والرسالة' : ''} جاهزاً للإرسال على واتساب:',
        'Phone number${message != null ? ' and message' : ''} copied and ready for WhatsApp:',
      ),
      value: phone,
      extraMessage: message,
    );
  }

  static void makePhoneCall(BuildContext context, {required String phone}) {
    final l10n = context.l10n;
    Clipboard.setData(ClipboardData(text: phone));
    _showContactDialog(
      context,
      icon: Icons.phone_rounded,
      iconColor: AppColors.primary(context),
      title: l10n.tr('اتصال هاتفي', 'Phone Call'),
      subtitle: l10n.tr(
        'تم نسخ رقم الهاتف للحافظة للاتصال المباشر:',
        'Phone number copied to clipboard for calling:',
      ),
      value: phone,
    );
  }

  static void copyContactValue(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final l10n = context.l10n;
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.tr('تم نسخ $label: $value', 'Copied $label: $value')),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary(context),
      ),
    );
  }

  static void _showContactDialog(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String value,
    String? extraMessage,
  }) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary(context),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                value,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary(context),
                ),
              ),
            ),
            if (extraMessage != null && extraMessage.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.softSurface(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.subtleBorder(context)),
                ),
                child: Text(
                  extraMessage,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textPrimary(context),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: Text(l10n.tr('حسناً', 'OK')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
