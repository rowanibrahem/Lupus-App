import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/community_contact_helper.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/contact_button.dart';

class MedicineDetailsView extends StatefulWidget {
  const MedicineDetailsView({
    super.key,
    required this.medicine,
  });

  final MedicalNeedCase medicine;

  @override
  State<MedicineDetailsView> createState() => _MedicineDetailsViewState();
}

class _MedicineDetailsViewState extends State<MedicineDetailsView> {
  late final TextEditingController _messageController;
  bool _isEditingMessage = false;

  @override
  void initState() {
    super.initState();
    _messageController =
        TextEditingController(text: widget.medicine.defaultQuickMessage);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final medicine = widget.medicine;

    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.tr('تواصل مع الحالة', 'Contact Case'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoCard(medicine: medicine).paddingBottom(20),
              _buildQuickMessageSection(context).paddingBottom(24),
              Text(
                l10n.tr('طرق التواصل', 'Contact Methods'),
                style: Styles.text14BlackW700(context),
              ).paddingBottom(12),
              ContactButton(
                label: l10n.tr('رسالة واتساب', 'WhatsApp Message'),
                svgPicture: 'assets/icons/whats.svg',
                onTap: () => CommunityContactHelper.openWhatsApp(
                  context,
                  phone: medicine.phone,
                  message: _messageController.text.trim(),
                ),
              ).paddingBottom(12),
              ContactButton(
                label: l10n.tr('اتصال هاتفي', 'Phone Call'),
                svgPicture: 'assets/icons/phone.svg',
                onTap: () => CommunityContactHelper.makePhoneCall(
                  context,
                  phone: medicine.phone,
                ),
              ).paddingBottom(12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    Routes.charityChat,
                    arguments: {
                      'threadId': medicine.chatThreadId,
                      'peerName': medicine.isLinkedToCharity
                          ? medicine.communityName!
                          : medicine.title,
                      'peerAvatar': medicine.isLinkedToCharity
                          ? 'assets/images/chat6.png'
                          : 'assets/images/chat1.png',
                      'peerSubtitle': medicine.isLinkedToCharity
                          ? l10n.tr('جمعية معتمدة', 'Verified Charity')
                          : l10n.tr('تواصل مباشر', 'Direct Contact'),
                      'isCharityChat': medicine.isLinkedToCharity,
                      'initialMessage': _messageController.text.trim(),
                    },
                  ),
                  icon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: AppColors.primary(context),
                    size: 18,
                  ),
                  label: Text(
                    medicine.isLinkedToCharity
                        ? l10n.tr(
                            'إرسال الرسالة عبر شات الجمعية',
                            'Send Message via Charity Chat',
                          )
                        : l10n.tr(
                            'محادثة مباشرة داخل التطبيق',
                            'Direct In-App Chat',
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
      ),
    );
  }

  Widget _buildQuickMessageSection(BuildContext context) {
    final l10n = context.l10n;
    return CustomCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.tr('رسالة سريعة', 'Quick Message'),
            style: Styles.text14BlackW700(context),
          ).paddingBottom(12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: Styles.msgDecoration.copyWith(
              color: AppColors.softSurface(context),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: _isEditingMessage
                ? TextField(
                    controller: _messageController,
                    maxLines: 3,
                    style: Styles.text12BlackW700(context)
                        .copyWith(fontWeight: FontWeight.w500),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  )
                : Text(
                    _messageController.text,
                    style:
                        Styles.text10BlackW500(context).copyWith(fontSize: 12),
                  ),
          ).paddingBottom(12),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox(
              height: 40,
              child: ElevatedButton(
                onPressed: () =>
                    setState(() => _isEditingMessage = !_isEditingMessage),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  _isEditingMessage
                      ? l10n.tr('حفظ الرسالة', 'Save Message')
                      : l10n.tr('تعديل الرسالة', 'Edit Message'),
                  style: Styles.text12BlackW700(context)
                      .copyWith(color: AppColors.whiteSoft),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.medicine});
  final MedicalNeedCase medicine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final requestType = medicine.caseType == MedicalCaseType.medicine
        ? l10n.tr('حالة دواء مسجّلة', 'Registered Medicine Case')
        : l10n.tr('طلب تبرع بالدم', 'Blood Donation Request');
    final urgency = medicine.urgency == CaseUrgency.urgent
        ? l10n.tr('عاجلة ⏳', 'Urgent ⏳')
        : l10n.tr('عادية', 'Normal');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: Styles.primaryGradientDecoration.copyWith(
        borderRadius: const BorderRadius.all(Radius.circular(18)),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -16,
            top: -12,
            child: Opacity(
              opacity: 0.14,
              child: Image.asset(
                'assets/images/awareness_ribbon.png',
                width: 130,
                height: 130,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(
                label: l10n.tr('نوع الطلب:', 'Request Type:'),
                value: requestType,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                label: l10n.tr('الجهة:', 'Entity:'),
                value: medicine.isLinkedToCharity
                    ? medicine.organizationLabel
                    : l10n.tr('طلب مباشر من مستخدم', 'Direct User Request'),
              ),
              const SizedBox(height: 12),
              _InfoRow(
                label: l10n.tr('الحالة:', 'Status:'),
                value: urgency,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          label,
          style: Styles.text14BlackW700(context)
              .copyWith(color: AppColors.whiteSoft),
        ),
        Flexible(
          child: Text(
            value,
            style: Styles.text13WhiteW600(context),
          ),
        ),
      ],
    );
  }
}
