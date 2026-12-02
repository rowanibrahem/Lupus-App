import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/doctors/presentation/view_models/doctor_view_model.dart';
import 'package:lupus_app/features/doctors/presentation/views/widgets/doctor_details_body.dart';

class DoctorDetailsView extends StatelessWidget {
  final String doctorId;

  const DoctorDetailsView({
    super.key,
    required this.doctorId,
  });

  @override
  Widget build(BuildContext context) {
    final doctor = DoctorViewModel.instance.getById(doctorId);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: doctor?.displayName(context.l10n.isArabic) ??
            context.l10n.doctorProfileTitle,
      ),
      body: DoctorDetailsBody(doctorId: doctorId),
    );
  }
}
