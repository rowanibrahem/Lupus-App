import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/medical_old_test_body.dart';

class MedicalOldTestView extends StatelessWidget {
  const MedicalOldTestView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.isDark(context)
          ? AppColors.navyBlue
          : AppColors.whiteSoft,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.scaffoldBg(context),
        title: Text(
          l10n.oldTestTitle,
          style: Styles.text16BlackW700(context).copyWith(
            color: AppColors.primary(context),
            fontSize: 18,
          ),
        ),
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Transform.flip(
              flipX: Directionality.of(context) == TextDirection.ltr,
              child: SvgPicture.asset(
                AssetImages.arrowLeft,
                colorFilter: ColorFilter.mode(
                  AppColors.textPrimary(context),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
      body: const SafeArea(
        child: MedicalOldTestBody(),
      ),
    );
  }
}
