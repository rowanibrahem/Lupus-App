import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/section_header.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/member_profile_sheet.dart';

class FriendsSection extends StatelessWidget {
  const FriendsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
      builder: (context, state) {
        final friends = state.friends;
        if (friends.isEmpty) return const SizedBox.shrink();

        return Column(
          children: [
            const SizedBox(height: 18),
            SectionHeader(
              title: l10n.yourFriendsTitle,
              onViewAll: () => Navigator.of(context).pushNamed(Routes.friends),
            ),
            SizedBox(
              height: 98,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: friends.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final friend = friends[index];
                  final shortName = friend.name(l10n.isArabic).split(' ').first;
                  return GestureDetector(
                    onTap: () => showMemberProfileSheet(context, friend),
                    child: SizedBox(
                      width: 68,
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      primary,
                                      AppColors.purple,
                                    ],
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 28,
                                  backgroundColor: AppColors.surface(context),
                                  backgroundImage: AssetImage(friend.avatar),
                                ),
                              ),
                              if (friend.isOnline)
                                PositionedDirectional(
                                  bottom: 2,
                                  end: 2,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: AppColors.successColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.scaffoldBg(context),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            shortName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Styles.text12BlackW700(context),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
