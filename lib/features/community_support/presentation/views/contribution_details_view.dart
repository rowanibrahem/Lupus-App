import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/community_contact_helper.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/contact_button.dart';

class ContributeDetailsView extends StatelessWidget {
  const ContributeDetailsView({
    super.key,
    required this.contribute,
  });

  final ContributionItem contribute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);

    return BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
      builder: (context, state) {
        final item = state.contributionById(contribute.id) ?? contribute;
        final isOwner = item.donorName == state.currentUserName;

        return Scaffold(
          appBar: CustomAppBar(
            title: l10n.tr('تفاصيل التبرع', 'Donation Details'),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      isDark ? Border.all(color: AppColors.indigoDark) : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 210,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: item.localImagePath != null
                            ? Image.file(
                                File(item.localImagePath!),
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                item.image,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Affiliation + Status Badges ─────────
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: item.isLinkedToCharity
                                      ? AppColors.primary(context)
                                          .withValues(alpha: 0.14)
                                      : AppColors.successBg(context),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  item.isLinkedToCharity
                                      ? l10n.tr(
                                          'تبرع عبر ${item.communityName!}',
                                          'Via ${item.communityName!}',
                                        )
                                      : l10n.tr(
                                          'تبرع مباشر من مستخدم (بدون جمعية)',
                                          'Direct User Donation (No Charity)',
                                        ),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: item.isLinkedToCharity
                                        ? AppColors.primary(context)
                                        : AppColors.successText(context),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: item.isDelivered
                                      ? AppColors.subtleBorder(context)
                                      : AppColors.successBg(context),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  item.isDelivered
                                      ? l10n.tr('تم التسليم ✓', 'Delivered ✓')
                                      : l10n.tr('متاح الآن', 'Available Now'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: item.isDelivered
                                        ? AppColors.textSecondary(context)
                                        : AppColors.successText(context),
                                  ),
                                ),
                              ),
                            ],
                          ).paddingBottom(10),

                          Text(
                            item.title,
                            style: Styles.text14BlackW700(context),
                          ).paddingBottom(6),
                          Text(
                            item.description,
                            style: Styles.text12GrayW400(context),
                          ).paddingBottom(14),

                          // ── Donor + Item + Location Metadata ────
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _MetaChip(
                                icon: Icons.person_outline,
                                label: l10n.tr(
                                  'المتبرع: ${item.donorName}',
                                  'Donor: ${item.donorName}',
                                ),
                              ),
                              if (item.location != null &&
                                  item.location!.trim().isNotEmpty)
                                _MetaChip(
                                  icon: Icons.location_on_outlined,
                                  label: item.location!,
                                ),
                              if (item.itemName != null)
                                _MetaChip(
                                  icon: Icons.medication_outlined,
                                  label: item.itemName!,
                                ),
                              if (item.quantity != null)
                                _MetaChip(
                                  icon: Icons.inventory_2_outlined,
                                  label: l10n.tr(
                                    'الكمية: ${item.quantity!}',
                                    'Qty: ${item.quantity!}',
                                  ),
                                ),
                              if (item.expiryDate != null)
                                _MetaChip(
                                  icon: Icons.event_available_outlined,
                                  label: l10n.tr(
                                    'الصلاحية: ${item.expiryDate!}',
                                    'Expiry: ${item.expiryDate!}',
                                  ),
                                ),
                            ],
                          ).paddingBottom(16),

                          // ── Medical Safety Disclaimer ───────────
                          if (item.category == DonationItemCategory.medicine)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.warningBg(context),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.health_and_safety_outlined,
                                    color: AppColors.warningText(context),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.tr(
                                        'تنبيه طبي: يرجى التحقق من سلامة العبوة وتاريخ الصلاحية ومراجعة الطبيب أو الصيدلي قبل استخدام أي دواء.',
                                        'Medical Notice: Please verify package integrity and expiry date, and consult your doctor or pharmacist before use.',
                                      ),
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.warningText(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ).paddingBottom(16),

                          // ── Owner Status Toggle (متاح / تم التسليم) ─
                          if (isOwner) ...[
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: () => context
                                    .read<CommunitySupportCubit>()
                                    .toggleContributionStatus(item.id),
                                icon: Icon(
                                  item.isDelivered
                                      ? Icons.refresh_rounded
                                      : Icons.check_circle_outline_rounded,
                                  color: item.isDelivered
                                      ? AppColors.primary(context)
                                      : AppColors.successColor,
                                ),
                                label: Text(
                                  item.isDelivered
                                      ? l10n.tr('إعادة إتاحة التبرع',
                                          'Mark as Available Again')
                                      : l10n.tr('تحديد كـ تم التسليم ✓',
                                          'Mark as Delivered ✓'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: item.isDelivered
                                        ? AppColors.primary(context)
                                        : AppColors.successText(context),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: item.isDelivered
                                        ? AppColors.primary(context)
                                        : AppColors.successColor,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ).paddingBottom(16),
                          ],

                          // ── Contact Section (disabled if delivered) ─
                          if (item.isDelivered)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surface(context),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: AppColors.subtleBorder(context)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle_rounded,
                                      color: AppColors.successColor, size: 22),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      l10n.tr(
                                        'تم تسليم هذا التبرع بنجاح ولم يعد متاحاً للتواصل 🤍',
                                        'This donation has been delivered and is no longer available 🤍',
                                      ),
                                      style: Styles.text12BlackW700(context),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            Text(
                              l10n.tr('طرق التواصل:', 'Contact Methods:'),
                              style: Styles.text14BlackW700(context),
                            ).paddingBottom(14),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  Routes.charityChat,
                                  arguments: {
                                    'threadId': item.donorChatThreadId,
                                    'peerName': item.donorName,
                                    'peerAvatar': item.donorAvatar,
                                    'peerSubtitle': l10n.tr(
                                        'متبرع فردي', 'Individual Donor'),
                                    'isCharityChat': false,
                                    'initialMessage': l10n.tr(
                                      'مرحباً ${item.donorName}، أتواصل معك بخصوص التبرع: ${item.title}',
                                      'Hello ${item.donorName}, I am contacting you regarding: ${item.title}',
                                    ),
                                  },
                                ),
                                icon: const Icon(Icons.chat_rounded, size: 20),
                                label: Text(
                                  l10n.tr(
                                    'محادثة مباشرة مع المتبرع داخل التطبيق',
                                    'Direct In-App Chat with Donor',
                                  ),
                                  style: Styles.text13WhiteW600(context),
                                ),
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ).paddingBottom(12),
                            ContactButton(
                              label:
                                  l10n.tr('رسالة واتساب', 'WhatsApp Message'),
                              svgPicture: 'assets/icons/whats.svg',
                              filled: true,
                              onTap: () => CommunityContactHelper.openWhatsApp(
                                context,
                                phone: item.phone,
                                message: l10n.tr(
                                  'مرحباً ${item.donorName}، أتواصل معك بخصوص مساهمتك: ${item.title}',
                                  'Hello ${item.donorName}, I am contacting you regarding your contribution: ${item.title}',
                                ),
                              ),
                            ).paddingBottom(12),
                            ContactButton(
                              label: l10n.tr('اتصال هاتفي', 'Phone Call'),
                              svgPicture: 'assets/icons/phone.svg',
                              filled: true,
                              onTap: () => CommunityContactHelper.makePhoneCall(
                                context,
                                phone: item.phone,
                              ),
                            ),
                            if (item.isLinkedToCharity) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: OutlinedButton.icon(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    Routes.charityChat,
                                    arguments: {
                                      'threadId': item.communityId!,
                                      'peerName': item.communityName!,
                                      'peerAvatar': 'assets/images/chat6.png',
                                      'peerSubtitle': l10n.tr(
                                          'جمعية معتمدة', 'Verified Charity'),
                                      'isCharityChat': true,
                                      'initialMessage': l10n.tr(
                                        'مرحباً، أستفسر عن المساهمة: ${item.title}',
                                        'Hello, I am inquiring about: ${item.title}',
                                      ),
                                    },
                                  ),
                                  icon: Icon(
                                    Icons.apartment_rounded,
                                    color: AppColors.primary(context),
                                    size: 18,
                                  ),
                                  label: Text(
                                    l10n.tr(
                                      'التنسيق مع الجمعية',
                                      'Coordinate with Charity',
                                    ),
                                    style: Styles.text13WhiteW600(context)
                                        .copyWith(
                                            color: AppColors.primary(context)),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                        color: AppColors.primary(context)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
