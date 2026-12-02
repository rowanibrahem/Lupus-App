import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/doctors/presentation/view_models/doctor_view_model.dart';
import 'package:lupus_app/features/doctors/presentation/views/widgets/doctors_body.dart';
import 'package:lupus_app/features/doctors/presentation/views/widgets/my_doctor_appointments_sheet.dart';

class DoctorsView extends StatelessWidget {
  const DoctorsView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = DoctorViewModel.instance;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: context.l10n.doctorsTitle,
        actions: [
          ListenableBuilder(
            listenable: vm,
            builder: (context, _) {
              final count = vm.appointments.length;
              return IconButton(
                onPressed: () => showMyDoctorAppointmentsSheet(context),
                tooltip: context.l10n.myAppointmentsTitle,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      color: AppColors.textPrimary(context),
                      size: 24,
                    ),
                    if (count > 0)
                      PositionedDirectional(
                        end: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: const DoctorsBody(),
    );
  }
}
