import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctor_portal/data/models/doctor_portal_models.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/patient_medical_profile_view.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/widgets/create_therapy_session_sheet.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class DoctorInquiriesSessionsView extends StatefulWidget {
  const DoctorInquiriesSessionsView({super.key});

  @override
  State<DoctorInquiriesSessionsView> createState() =>
      _DoctorInquiriesSessionsViewState();
}

class _DoctorInquiriesSessionsViewState
    extends State<DoctorInquiriesSessionsView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _showAnswered = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('الاستفسارات والجلسات العلاجية',
            'Inquiries & Therapy Sessions')),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primary,
          unselectedLabelColor: AppColors.textSecondary(context),
          indicatorColor: primary,
          tabs: [
            Tab(text: l10n.tr('الاستفسارات السريعة', 'Quick Inquiries')),
            Tab(text: l10n.tr('الجلسات العلاجية', 'Therapy Sessions')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInquiriesTab(context),
          _buildSessionsTab(context),
        ],
      ),
    );
  }

  Widget _buildInquiriesTab(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return BlocBuilder<DoctorPortalCubit, DoctorPortalState>(
      builder: (context, state) {
        final list = state.inquiries
            .where((i) => i.isAnswered == _showAnswered)
            .toList();
        final newCount = state.inquiries.where((i) => !i.isAnswered).length;
        final answeredCount = state.inquiries.where((i) => i.isAnswered).length;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      selected: !_showAnswered,
                      showCheckmark: false,
                      selectedColor: primary,
                      backgroundColor: AppColors.lavenderCard(context),
                      label: Center(
                        child: Text(
                          l10n.tr(
                              'أسئلة جديدة ($newCount)', 'New ($newCount)'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: !_showAnswered
                                ? Colors.white
                                : AppColors.textPrimary(context),
                          ),
                        ),
                      ),
                      onSelected: (_) => setState(() => _showAnswered = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      selected: _showAnswered,
                      showCheckmark: false,
                      selectedColor: primary,
                      backgroundColor: AppColors.lavenderCard(context),
                      label: Center(
                        child: Text(
                          l10n.tr('تم الرد ($answeredCount)',
                              'Answered ($answeredCount)'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _showAnswered
                                ? Colors.white
                                : AppColors.textPrimary(context),
                          ),
                        ),
                      ),
                      onSelected: (_) => setState(() => _showAnswered = true),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Text(
                        _showAnswered
                            ? l10n.tr('لا توجد استفسارات تم الرد عليها بعد',
                                'No answered inquiries yet')
                            : l10n.tr('لا توجد استفسارات جديدة حالياً',
                                'No new inquiries right now'),
                        style: Styles.text12Gray(context),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                      itemCount: list.length,
                      itemBuilder: (context, index) =>
                          _InquiryCard(inquiry: list[index]),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSessionsTab(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
      builder: (context, supportState) {
        final sessions = supportState.groupSessions;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(18),
                border:
                    isDark ? Border.all(color: AppColors.indigoDark) : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.groups_rounded, color: primary, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.tr('الجلسات العلاجية في الدعم النفسي',
                              'Psychological Support Therapy Sessions'),
                          style: Styles.text14BlackW700(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.tr(
                      'أي جلسة علاجية تنشئها هنا تظهر فوراً للمرضى في قسم الدعم النفسي ليتمكنوا من الانضمام.',
                      'Any session you create here appears immediately for patients in Psychological Support.',
                    ),
                    style: Styles.text12GrayW400(context),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => showCreateTherapySessionSheet(context),
                      icon: const Icon(Icons.add_circle_outline),
                      label: Text(l10n.tr('إنشاء جلسة علاجية جديدة',
                          'Create New Therapy Session')),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.tr('الجلسات المتاحة حالياً (${sessions.length})',
                  'Active Sessions (${sessions.length})'),
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 10),
            if (sessions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.tr('لا توجد جلسات علاجية بعد — أنشئ أول جلسة الآن',
                        'No sessions yet — create your first session now'),
                    style: Styles.text12Gray(context),
                  ),
                ),
              )
            else
              ...sessions.map(
                (session) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.indigoDark
                          : AppColors.lightGrayColor,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              session.title(l10n.isArabic),
                              style: Styles.text14BlackW700(context),
                            ),
                          ),
                          if (session.isLive)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successBg(context),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.tr('منشورة للمرضى', 'Live for Patients'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.successText(context),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        session.desc(l10n.isArabic),
                        style: Styles.text12GrayW400(context),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.person_outline, size: 15, color: primary),
                          const SizedBox(width: 4),
                          Text(
                            session.host(l10n.isArabic),
                            style: Styles.text11GrayW500(context),
                          ),
                          const Spacer(),
                          Icon(Icons.schedule, size: 15, color: primary),
                          const SizedBox(width: 4),
                          Text(
                            session.schedule(l10n.isArabic),
                            style: Styles.text11PrimaryW600(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _InquiryCard extends StatelessWidget {
  final PatientInquiryItem inquiry;

  const _InquiryCard({required this.inquiry});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: AssetImage(inquiry.patientAvatar),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inquiry.patientName,
                      style: Styles.text14BlackW700(context),
                    ),
                    Text(
                      '${inquiry.lupusType} • ${inquiry.createdAtLabel}',
                      style: Styles.text11GrayW500(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.tr('بروفايل المريض', 'Patient Profile'),
                icon: Icon(Icons.badge_outlined, color: primary),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PatientMedicalProfileView(
                        patientId: inquiry.patientId,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            inquiry.question,
            style: Styles.text12W500(context).copyWith(height: 1.6),
          ),
          if (inquiry.isAnswered) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tr('ردك الطبي:', 'Your Medical Reply:'),
                    style: Styles.text11PrimaryW600(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    inquiry.doctorReply!,
                    style: Styles.text12W500(context).copyWith(height: 1.5),
                  ),
                  if (inquiry.suggestedBooking) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.event_available, size: 14, color: primary),
                        const SizedBox(width: 4),
                        Text(
                          l10n.tr('تم اقتراح حجز كشف للمريض',
                              'Booking suggested to patient'),
                          style: Styles.text11PrimaryW600(context),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showReplySheet(context, inquiry),
                icon: const Icon(Icons.reply_rounded, size: 18),
                label: Text(l10n.tr('الرد على الاستفسار', 'Reply to Inquiry')),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showReplySheet(BuildContext context, PatientInquiryItem inquiry) {
    final l10n = context.l10n;
    final replyCtrl = TextEditingController();
    bool suggestBooking = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final primary = AppColors.primary(sheetCtx);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                20 + MediaQuery.of(sheetCtx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tr('الرد على ${inquiry.patientName}',
                        'Reply to ${inquiry.patientName}'),
                    style: Styles.text16BlackW700(sheetCtx),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    inquiry.question,
                    style: Styles.text12GrayW400(sheetCtx),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: replyCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.tr(
                        'اكتب إجابتك الطبية الواضحة هنا...',
                        'Write your clear medical reply here...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    value: suggestBooking,
                    activeColor: primary,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.tr(
                        'اقتراح حجز كشف (عيادة أو أونلاين) للمتابعة',
                        'Suggest booking a clinic or online visit',
                      ),
                      style: Styles.text12BlackW700(sheetCtx),
                    ),
                    onChanged: (v) =>
                        setSheetState(() => suggestBooking = v ?? false),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (replyCtrl.text.trim().isEmpty) return;
                        context.read<DoctorPortalCubit>().replyToInquiry(
                              inquiryId: inquiry.id,
                              reply: replyCtrl.text.trim(),
                              suggestBooking: suggestBooking,
                            );
                        Navigator.pop(sheetCtx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.tr('تم إرسال الرد للمريض بنجاح',
                                'Reply sent to patient')),
                          ),
                        );
                      },
                      child: Text(l10n.tr('إرسال الرد', 'Send Reply')),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
