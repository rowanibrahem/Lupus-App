import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

/// Opens the full-screen MemberProfileView for the tapped community member.
void showMemberProfileSheet(BuildContext context, SupportMember member) {
  final cubit = context.read<PsychologicalSupportCubit>();
  if (member.id == cubit.state.currentUser.id) return;

  Navigator.of(context).pushNamed(
    Routes.memberProfile,
    arguments: member,
  );
}
