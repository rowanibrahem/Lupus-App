import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/localization/language_cubit.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/theme/theme_cubit.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class SettingsView extends StatelessWidget {
  final bool showBackButton;

  const SettingsView({
    super.key,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.settingsTitle,
        leading: showBackButton ? null : const SizedBox.shrink(),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPad = constraints.maxWidth >= 600 ? 28.0 : 16.0;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    12,
                    horizontalPad,
                    showBackButton ? 32 : 100,
                  ),
                  children: [
                    Text(
                      l10n.settingsTempSubtitle,
                      style: Styles.text12Gray(context),
                    ),
                    const SizedBox(height: 18),

                    // Language Card
                    Text(
                      l10n.languageSection,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 10),
                    BlocBuilder<LanguageCubit, Locale>(
                      builder: (context, locale) {
                        final isEnglish = locale.languageCode == 'en';
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(16),
                            border: isDark
                                ? Border.all(color: AppColors.indigoDark)
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.navyBlue
                                      : AppColors.whiteColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.language_rounded,
                                  color: primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${l10n.appLanguage} (${l10n.currentLanguageLabel})',
                                      style: Styles.text14BlackW700(context),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.languageSwitchSubtitle,
                                      style: Styles.text11GrayW500(context),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: isEnglish,
                                activeThumbColor: primary,
                                onChanged: (_) => context
                                    .read<LanguageCubit>()
                                    .toggleLanguage(),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Theme Card
                    Text(
                      l10n.appearanceSection,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 10),
                    BlocBuilder<ThemeCubit, ThemeMode>(
                      builder: (context, mode) {
                        final darkEnabled = mode == ThemeMode.dark;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(16),
                            border: isDark
                                ? Border.all(color: AppColors.indigoDark)
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.navyBlue
                                      : AppColors.whiteColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  darkEnabled
                                      ? Icons.dark_mode_rounded
                                      : Icons.light_mode_rounded,
                                  color: primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.darkMode,
                                      style: Styles.text14BlackW700(context),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.darkModeSubtitle,
                                      style: Styles.text11GrayW500(context),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: darkEnabled,
                                activeThumbColor: primary,
                                onChanged: (_) =>
                                    context.read<ThemeCubit>().toggleTheme(),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Temporary Account Role Switcher (Patient / Doctor)
                    Text(
                      l10n.accountRoleSection,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 10),
                    BlocBuilder<PsychologicalSupportCubit,
                        PsychologicalSupportState>(
                      builder: (context, supportState) {
                        final isDoctor = supportState.isDoctor;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(16),
                            border: isDark
                                ? Border.all(color: AppColors.indigoDark)
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.navyBlue
                                      : AppColors.whiteColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isDoctor
                                      ? Icons.medical_services_rounded
                                      : Icons.person_rounded,
                                  color: primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isDoctor
                                          ? l10n.doctorRoleLabel
                                          : l10n.patientRoleLabel,
                                      style: Styles.text14BlackW700(context),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.switchRoleSubtitle,
                                      style: Styles.text11GrayW500(context),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: isDoctor,
                                activeThumbColor: primary,
                                onChanged: (val) => context
                                    .read<PsychologicalSupportCubit>()
                                    .setUserRole(
                                      val
                                          ? AppUserRole.doctor
                                          : AppUserRole.patient,
                                    ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
