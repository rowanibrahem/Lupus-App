import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';

class CommunityDetailsHeader extends StatelessWidget {
  const CommunityDetailsHeader(this.community, {super.key});
  final CommunityModel community;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        bottom: 24,
        left: 16,
        right: 16,
      ),
      decoration: Styles.primaryGradientDecoration,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            end: -24,
            top: -12,
            child: Opacity(
              opacity: 0.14,
              child: Image.asset(
                'assets/images/awareness_ribbon.png',
                width: 170,
                height: 170,
                fit: BoxFit.contain,
              ),
            ),
          ),
          _buildBackArrow(context),
          Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    community.logoAsset,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                community.name,
                textAlign: TextAlign.center,
                style: Styles.text16WhiteW700(context),
              ),
              const SizedBox(height: 8),
              Text(
                community.description,
                textAlign: TextAlign.center,
                style: Styles.text12WhiteW400(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackArrow(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return PositionedDirectional(
      start: 0,
      top: 0,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Transform.flip(
            flipX: !isRtl,
            child: SvgPicture.asset(
              AssetImages.arrowLeft,
              colorFilter: const ColorFilter.mode(
                AppColors.whiteColor,
                BlendMode.srcIn,
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
