import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/view_models/awareness_view_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessMythsTab extends StatelessWidget {
  const AwarenessMythsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = AwarenessViewModel.instance;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.mythsSectionIntro,
                style: Styles.text12GrayW400(context).copyWith(height: 1.5),
              ),
              const SizedBox(height: 14),
              ...vm.mythsAndFacts.map((item) {
                final revealed = vm.isMythRevealed(item.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: GestureDetector(
                    onTap: () => vm.toggleMythRevealed(item.id),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.deepBlue
                            : const Color(0xFFF7F2FF),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: primary.withValues(alpha: isDark ? 0.28 : 0.14),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isDark ? Colors.black : primary)
                                .withValues(alpha: isDark ? 0.22 : 0.07),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(21),
                        child: Stack(
                          children: [
                            // Subtle floating decorative X / Check pattern along the top
                            Positioned(
                              top: 6,
                              left: 14,
                              right: 14,
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: isDark ? 0.14 : 0.18,
                                  child: const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: AppColors.errorColor,
                                      ),
                                      Icon(
                                        Icons.check_rounded,
                                        size: 16,
                                        color: AppColors.successColor,
                                      ),
                                      Icon(
                                        Icons.close_rounded,
                                        size: 14,
                                        color: AppColors.errorColor,
                                      ),
                                      Icon(
                                        Icons.check_rounded,
                                        size: 15,
                                        color: AppColors.successColor,
                                      ),
                                      Icon(
                                        Icons.close_rounded,
                                        size: 15,
                                        color: AppColors.errorColor,
                                      ),
                                      Icon(
                                        Icons.check_rounded,
                                        size: 16,
                                        color: AppColors.successColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 26, 16, 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Red-bordered Myth Bubble (aligned start)
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.errorBgDark
                                            : const Color(0xFFFFF5F6),
                                        borderRadius:
                                            const BorderRadiusDirectional.only(
                                          topStart: Radius.circular(18),
                                          topEnd: Radius.circular(18),
                                          bottomEnd: Radius.circular(18),
                                          bottomStart: Radius.circular(4),
                                        ),
                                        border: Border.all(
                                          color: AppColors.errorColor
                                              .withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              '${item.myth(isAr)} !',
                                              style: Styles.text14BlackW700(
                                                context,
                                              ).copyWith(height: 1.4),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.error_outline_rounded,
                                            size: 18,
                                            color: AppColors.errorColor,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Animated Green-bordered Fact Bubble (aligned end)
                                  AnimatedCrossFade(
                                    duration: const Duration(milliseconds: 260),
                                    crossFadeState: revealed
                                        ? CrossFadeState.showSecond
                                        : CrossFadeState.showFirst,
                                    firstChild: Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Align(
                                        alignment:
                                            AlignmentDirectional.centerEnd,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: primary.withValues(
                                              alpha: isDark ? 0.24 : 0.12,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.touch_app_outlined,
                                                size: 14,
                                                color: primary,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                l10n.revealFactBtn,
                                                style: Styles.text11PrimaryW600(
                                                  context,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    secondChild: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        const SizedBox(height: 12),
                                        Align(
                                          alignment:
                                              AlignmentDirectional.centerEnd,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 11,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? AppColors.successBgDark
                                                  : const Color(0xFFF0FDF4),
                                              borderRadius:
                                                  const BorderRadiusDirectional
                                                      .only(
                                                topStart: Radius.circular(18),
                                                topEnd: Radius.circular(18),
                                                bottomStart:
                                                    Radius.circular(18),
                                                bottomEnd: Radius.circular(4),
                                              ),
                                              border: Border.all(
                                                color: AppColors.successColor
                                                    .withValues(alpha: 0.45),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    '${item.fact(isAr)} ✓',
                                                    style: Styles.text13GrayW400(
                                                      context,
                                                    ).copyWith(
                                                      color:
                                                          AppColors.textPrimary(
                                                        context,
                                                      ),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      height: 1.5,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                l10n.sourceLabel(
                                                  item.sourceName,
                                                ),
                                                style: Styles.text10GrayW500(
                                                  context,
                                                ),
                                              ),
                                            ),
                                            TextButton.icon(
                                              onPressed: () =>
                                                  AwarenessShareHelper
                                                      .copyAndOfferSend(
                                                context,
                                                '❌ ${item.myth(isAr)}\n✅ ${item.fact(isAr)}\n(${item.sourceName})',
                                              ),
                                              icon: const Icon(
                                                Icons.share_outlined,
                                                size: 15,
                                              ),
                                              label: Text(l10n.sendToFriendBtn),
                                              style: TextButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),
              const AwarenessDisclaimerBanner(),
            ],
          ),
        );
      },
    );
  }
}
