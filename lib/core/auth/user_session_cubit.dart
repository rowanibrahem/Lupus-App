import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/auth/user_role.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class UserSessionState {
  final UserRole role;
  final String userName;
  final String email;
  final bool isLoggedIn;

  const UserSessionState({
    this.role = UserRole.patient,
    this.userName = '',
    this.email = '',
    this.isLoggedIn = false,
  });

  UserSessionState copyWith({
    UserRole? role,
    String? userName,
    String? email,
    bool? isLoggedIn,
  }) {
    return UserSessionState(
      role: role ?? this.role,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }
}

class UserSessionCubit extends Cubit<UserSessionState> {
  UserSessionCubit() : super(const UserSessionState());

  void setRole(UserRole role) {
    emit(state.copyWith(role: role));
  }

  void login({
    required UserRole role,
    String? userName,
    String? email,
  }) {
    emit(
      state.copyWith(
        role: role,
        userName: userName ?? state.userName,
        email: email ?? state.email,
        isLoggedIn: true,
      ),
    );
  }

  void logout() {
    emit(const UserSessionState());
  }

  /// Syncs both UserSessionCubit and PsychologicalSupportCubit when switching roles.
  static void switchRole(BuildContext context, UserRole role) {
    context.read<UserSessionCubit>().setRole(role);
    context.read<PsychologicalSupportCubit>().setUserRole(
          role == UserRole.doctor ? AppUserRole.doctor : AppUserRole.patient,
        );
  }

  /// Logs in with [role] and syncs PsychologicalSupportCubit.
  static void loginWithRole(
    BuildContext context, {
    required UserRole role,
    String? userName,
    String? email,
  }) {
    context.read<UserSessionCubit>().login(
          role: role,
          userName: userName,
          email: email,
        );
    context.read<PsychologicalSupportCubit>().setUserRole(
          role == UserRole.doctor ? AppUserRole.doctor : AppUserRole.patient,
        );
  }
}
