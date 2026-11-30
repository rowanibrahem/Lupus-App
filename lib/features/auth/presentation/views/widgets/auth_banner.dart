import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/theme/styles.dart';

class AuthBanner extends StatelessWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const AuthBanner({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final canPop = Navigator.canPop(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          children: [
            Image.asset(
              AssetImages.lupusCarveLoge,
              width: size.width,
              height: size.height * 0.28,
              fit: BoxFit.cover,
            ),
            if (showBackButton && (canPop || onBackPressed != null))
              PositionedDirectional(
                top: 8,
                start: 8,
                child: IconButton(
                  onPressed: onBackPressed ?? () => Navigator.maybePop(context),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: Styles.text20BlackW700(context),
        ),
      ],
    );
  }
}
