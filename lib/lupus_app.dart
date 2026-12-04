import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lupus_app/core/auth/user_session_cubit.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/localization/language_cubit.dart';
import 'package:lupus_app/core/services/app_router.dart';
import 'package:lupus_app/core/services/navigation_service.dart';
import 'package:lupus_app/core/theme/app_theme.dart';
import 'package:lupus_app/core/theme/theme_cubit.dart';
import 'package:lupus_app/features/auth/presentation/views/login_view.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';
import 'package:lupus_app/features/family_portal/presentation/manager/family_portal_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/religion/presentation/views/widgets/religion_overlay_host.dart';
import 'package:lupus_app/features/splash_screen/presentation/splash_view.dart';

class LupusApp extends StatelessWidget {
  const LupusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => LanguageCubit()),
        BlocProvider(create: (_) => UserSessionCubit()),
        BlocProvider(create: (_) => DoctorPortalCubit()),
        BlocProvider(create: (_) => FamilyPortalCubit()),
        BlocProvider(create: (_) => PsychologicalSupportCubit()),
        BlocProvider(create: (_) => CommunitySupportCubit()),
      ],
      child: ScreenUtilInit(
        minTextAdapt: true,
        splitScreenMode: true,
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return BlocBuilder<LanguageCubit, Locale>(
              builder: (context, locale) {
                return MaterialApp(
                  title: 'Lupus Care',
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeMode,
                  locale: locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  debugShowCheckedModeBanner: false,
                  onGenerateRoute: AppRouter.generateRoute,
                  navigatorKey: NavigationService.navigatorKey,
                  builder: (context, child) {
                    if (child == null) return const SizedBox.shrink();
                    return ReligionOverlayHost(child: child);
                  },
                  home: const SplashView(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
