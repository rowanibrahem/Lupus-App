import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/home/presentation/views/widgets/hadith_banner.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/community_post_card.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/discussions_section.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/friends_section.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/new_post_config.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/posts_section.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/selectable_tab_bar.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/therapy_sessions_section.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/widgets/therapy_sessions_types_section.dart';

class PsychologicalSupportView extends StatefulWidget {
  final bool showBackButton;
  const PsychologicalSupportView({super.key, this.showBackButton = true});

  @override
  State<PsychologicalSupportView> createState() =>
      _PsychologicalSupportViewState();
}

class _PsychologicalSupportViewState extends State<PsychologicalSupportView> {
  int selectedIndex = 0;

  void _onSessionsFabPressed(
      BuildContext context, bool isDoctor, VolunteerRole role) {
    if (isDoctor) {
      _showDoctorAddSessionSheet(context);
      return;
    }
    if (role == VolunteerRole.therapist) {
      Navigator.pushNamed(context, Routes.addTherapySession);
      return;
    }
    if (role == VolunteerRole.audioCreator) {
      Navigator.pushNamed(context, Routes.addVoiceSession);
      return;
    }

    // Matches Screenshot 3: "حابب تكون صوت دعم؟"
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.volunteer_activism_rounded,
                    color: primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.volunteerPromptTitle,
                  textAlign: TextAlign.center,
                  style: Styles.text16BlackW700(context),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.volunteerPromptSub,
                  textAlign: TextAlign.center,
                  style: Styles.text12GrayW400(context).copyWith(height: 1.55),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          Navigator.pushNamed(context, Routes.volunteer);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          l10n.startVolunteeringBtn,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: primary),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          l10n.notNowBtn,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDoctorAddSessionSheet(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border(context),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.chooseSessionToAdd,
                  style: Styles.text16BlackW700(context),
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: AppColors.lavenderCard(context),
                  leading: CircleAvatar(
                    backgroundColor: primary.withValues(alpha: 0.16),
                    child: Icon(Icons.groups_rounded, color: primary),
                  ),
                  title: Text(
                    l10n.addTherapySessionTitle,
                    style: Styles.text14BlackW700(context),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.pushNamed(context, Routes.addTherapySession);
                  },
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: AppColors.lavenderCard(context),
                  leading: CircleAvatar(
                    backgroundColor: primary.withValues(alpha: 0.16),
                    child: Icon(Icons.mic_rounded, color: primary),
                  ),
                  title: Text(
                    l10n.addVoiceSessionTitle,
                    style: Styles.text14BlackW700(context),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.pushNamed(context, Routes.addVoiceSession);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;
    final bottomPadding = widget.showBackButton ? 28.0 : 104.0;
    final supportState = context.watch<PsychologicalSupportCubit>().state;
    final volunteerRole = supportState.volunteerRole;
    final isDoctor = supportState.isDoctor;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.psychSupportTitle,
        leading: widget.showBackButton ? null : const SizedBox.shrink(),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: widget.showBackButton ? 0 : 78),
        child: FloatingActionButton(
          heroTag: 'psych_support_fab',
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: const CircleBorder(),
          onPressed: () {
            if (selectedIndex == 2) {
              _onSessionsFabPressed(context, isDoctor, volunteerRole);
              return;
            }
            final config = selectedIndex == 1
                ? NewPostConfig.story(context)
                : NewPostConfig.post(context);
            Navigator.pushNamed(
              context,
              Routes.createContent,
              arguments: config,
            );
          },
          child: Icon(
            selectedIndex == 2 && !isDoctor && volunteerRole == VolunteerRole.none
                ? Icons.person_add_alt_1_rounded
                : Icons.add_rounded,
            size: 26,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          8,
          horizontalPadding,
          bottomPadding,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              children: [
                const HadithBanner(),
                const SizedBox(height: 18),
                TabsSection(
                  selectedIndex: selectedIndex,
                  onTabSelected: (index) =>
                      setState(() => selectedIndex = index),
                ),
                if (selectedIndex == 0)
                  Column(
                    children: [
                      TherapySessionsSection(
                        onViewAll: () => setState(() => selectedIndex = 2),
                      ),
                      const FriendsSection(),
                      const PostsSection(),
                      const DiscussionsSection(),
                    ],
                  ),
                if (selectedIndex == 1)
                  BlocBuilder<PsychologicalSupportCubit,
                      PsychologicalSupportState>(
                    builder: (context, state) {
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: state.stories.length,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) => CommunityPostCard(
                          post: state.stories[index],
                        ),
                      );
                    },
                  ),
                if (selectedIndex == 2) const TherapySessionsTypesSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
