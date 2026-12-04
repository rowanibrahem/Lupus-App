import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/auth/user_role.dart';
import 'package:lupus_app/core/auth/user_session_cubit.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/doctor_bottom_nav_view.dart';
import 'package:lupus_app/features/family_portal/presentation/views/family_bottom_nav_view.dart';
import 'package:lupus_app/features/home/presentation/views/bottom_nav_bar_view.dart';
import 'package:lupus_app/features/organization_portal/presentation/views/organization_bottom_nav_view.dart';
import 'package:lupus_app/features/pharmacy_portal/presentation/views/pharmacy_bottom_nav_view.dart';

class RoleHomeView extends StatelessWidget {
  const RoleHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserSessionCubit, UserSessionState>(
      builder: (context, session) {
        switch (session.role) {
          case UserRole.patient:
            return const BottomNavBarView();
          case UserRole.doctor:
            return const DoctorBottomNavView();
          case UserRole.pharmacy:
            return const PharmacyBottomNavView();
          case UserRole.organization:
            return const OrganizationBottomNavView();
          case UserRole.patientFamily:
            return const FamilyBottomNavView();
        }
      },
    );
  }
}
