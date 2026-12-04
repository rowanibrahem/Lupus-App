import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/patient_medical_profile_view.dart';

class DoctorPatientChatView extends StatefulWidget {
  final String patientId;

  const DoctorPatientChatView({super.key, required this.patientId});

  @override
  State<DoctorPatientChatView> createState() => _DoctorPatientChatViewState();
}

class _DoctorPatientChatViewState extends State<DoctorPatientChatView> {
  final TextEditingController _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    context.read<DoctorPortalCubit>().sendChatMessage(widget.patientId, text);
    _msgCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return BlocBuilder<DoctorPortalCubit, DoctorPortalState>(
      builder: (context, state) {
        final patient = state.patients[widget.patientId];
        final messages = state.chats[widget.patientId] ?? [];

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg(context),
          appBar: AppBar(
            titleSpacing: 0,
            title: Row(
              children: [
                if (patient != null)
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: AssetImage(patient.avatar),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient?.name ?? l10n.tr('المريض', 'Patient'),
                        style: Styles.text14BlackW700(context),
                      ),
                      Text(
                        l10n.tr('محادثة متابعة بعد الحجز',
                            'Post-booking follow-up chat'),
                        style: Styles.text11GrayW500(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              if (patient != null)
                IconButton(
                  tooltip: l10n.tr('الملف الطبي', 'Medical Profile'),
                  icon: const Icon(Icons.badge_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PatientMedicalProfileView(patientId: patient.id),
                      ),
                    );
                  },
                ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? Center(
                        child: Text(
                          l10n.tr(
                            'ابدأ المحادثة مع ${patient?.name ?? 'المريض'} لمتابعة الحالة بعد الحجز',
                            'Start chatting with ${patient?.name ?? 'the patient'} for post-booking follow-up',
                          ),
                          style: Styles.text12Gray(context),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          final align = msg.isFromDoctor
                              ? AlignmentDirectional.centerStart
                              : AlignmentDirectional.centerEnd;
                          return Align(
                            alignment: align,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.sizeOf(context).width * 0.76,
                              ),
                              decoration: BoxDecoration(
                                color: msg.isFromDoctor
                                    ? primary
                                    : AppColors.lavenderCard(context),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                msg.text,
                                style: TextStyle(
                                  color: msg.isFromDoctor
                                      ? Colors.white
                                      : AppColors.textPrimary(context),
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? AppColors.indigoDark
                            : AppColors.lightGrayColor,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: l10n.tr('اكتب رسالتك للمريض...',
                                'Write a message to the patient...'),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: primary,
                        child: IconButton(
                          onPressed: _send,
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
