import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/app_text.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';

class AlreadyHaveAccountText extends StatelessWidget {
  final VoidCallback? onTap;

  const AlreadyHaveAccountText({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Text.rich(
        TextSpan(
          style: Styles.text12W500(context),
          children: [
            TextSpan(
              text: AppText.alreadyHaveAccountPrompt,
              style: TextStyle(color: AppColors.textPrimary(context)),
            ),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: GestureDetector(
                onTap: onTap ??
                    () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        Routes.login,
                        (route) => false,
                      );
                    },
                child: Text(
                  AppText.loginNow,
                  style: Styles.text12W500(context).copyWith(
                    color: AppColors.primary(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
