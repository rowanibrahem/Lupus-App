import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/community_contact_helper.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/contact_button.dart';

class ContributeDetailsView extends StatelessWidget {
  const ContributeDetailsView({
    super.key,
    required this.communityId,
    required this.contribute,
  });

  final String communityId;
  final ContributionItem contribute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);

    return Scaffold(
      appBar: CustomAppBar(title: l10n.tr('مساهمات', 'Contributions')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.lavenderCard(context),
              borderRadius: BorderRadius.circular(20),
              border: isDark ? Border.all(color: AppColors.indigoDark) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 210,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: contribute.localImagePath != null
                        ? Image.file(
                            File(contribute.localImagePath!),
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            contribute.image,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contribute.title,
                        style: Styles.text14BlackW700(context),
                      ).paddingBottom(6),
                      Text(
                        contribute.description,
                        style: Styles.text12GrayW400(context),
                      ).paddingBottom(14),
                      if (contribute.medicineName != null ||
                          contribute.quantity != null ||
                          contribute.expiryDate != null)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (contribute.medicineName != null)
                              _MetaChip(
                                icon: Icons.medication_outlined,
                                label: contribute.medicineName!,
                              ),
                            if (contribute.quantity != null)
                              _MetaChip(
                                icon: Icons.inventory_2_outlined,
                                label: l10n.tr(
                                  'الكمية: ${contribute.quantity!}',
                                  'Qty: ${contribute.quantity!}',
                                ),
                              ),
                            if (contribute.expiryDate != null)
                              _MetaChip(
                                icon: Icons.event_available_outlined,
                                label: l10n.tr(
                                  'الصلاحية: ${contribute.expiryDate!}',
                                  'Expiry: ${contribute.expiryDate!}',
                                ),
                              ),
                          ],
                        ).paddingBottom(18),
                      Text(
                        l10n.tr('طرق التواصل:', 'Contact Methods:'),
                        style: Styles.text14BlackW700(context),
                      ).paddingBottom(14),
                      ContactButton(
                        label: l10n.tr('رسالة واتساب', 'WhatsApp Message'),
                        svgPicture: 'assets/icons/whats.svg',
                        filled: true,
                        onTap: () => CommunityContactHelper.openWhatsApp(
                          context,
                          phone: contribute.phone,
                          message: l10n.tr(
                            'مرحباً ${contribute.donorName}، أتواصل معك بخصوص مساهمتك: ${contribute.title}',
                            'Hello ${contribute.donorName}, I am contacting you regarding your contribution: ${contribute.title}',
                          ),
                        ),
                      ).paddingBottom(12),
                      ContactButton(
                        label: l10n.tr('اتصال هاتفي', 'Phone Call'),
                        svgPicture: 'assets/icons/phone.svg',
                        filled: true,
                        onTap: () => CommunityContactHelper.makePhoneCall(
                          context,
                          phone: contribute.phone,
                        ),
                      ).paddingBottom(12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            Routes.charityChat,
                            arguments: {
                              'communityId': communityId,
                              'initialMessage': l10n.tr(
                                'مرحباً، أستفسر عن المساهمة: ${contribute.title} (${contribute.description})',
                                'Hello, I am inquiring about the contribution: ${contribute.title} (${contribute.description})',
                              ),
                            },
                          ),
                          icon: Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: AppColors.primary(context),
                            size: 18,
                          ),
                          label: Text(
                            l10n.tr(
                              'التنسيق عبر شات الجمعية',
                              'Coordinate via Charity Chat',
                            ),
                            style: Styles.text13WhiteW600(context)
                                .copyWith(color: AppColors.primary(context)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppColors.primary(context)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.subtleBorder(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primary(context)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Styles.text10BlackW600(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
