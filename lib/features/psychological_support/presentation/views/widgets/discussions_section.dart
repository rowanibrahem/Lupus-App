import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/section_header.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class DiscussionsSection extends StatelessWidget {
  const DiscussionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width * 0.68).clamp(230.0, 300.0);

    return BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
      builder: (context, state) {
        final previewDiscussions = state.discussions.take(4).toList();
        return Column(
          children: [
            const SizedBox(height: 16),
            SectionHeader(
              title: l10n.discussionsTitle,
              onViewAll: () =>
                  Navigator.of(context).pushNamed(Routes.discussions),
            ),
            SizedBox(
              height: 168,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: previewDiscussions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final item = previewDiscussions[index];
                  return _DiscussionPreviewCard(
                    discussion: item,
                    width: cardWidth,
                    onTap: () => Navigator.of(context).pushNamed(
                      Routes.discussionChat,
                      arguments: item.id,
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

class _DiscussionPreviewCard extends StatelessWidget {
  final SupportPost discussion;
  final double width;
  final VoidCallback onTap;

  const _DiscussionPreviewCard({
    required this.discussion,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? AppColors.indigoDark
                : primary.withValues(alpha: 0.08),
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.surface(context),
                  backgroundImage: AssetImage(discussion.author.avatar),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    discussion.author.name(l10n.isArabic),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Styles.text12BlackW700(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                discussion.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Styles.text12GrayW400(context).copyWith(
                  color: AppColors.textPrimary(context),
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  discussion.isLikedByMe
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 17,
                  color: discussion.isLikedByMe
                      ? primary
                      : AppColors.textSecondary(context),
                ),
                const SizedBox(width: 4),
                Text(
                  discussion.likes.length.toString(),
                  style: Styles.text11GrayW500(context),
                ),
                const SizedBox(width: 14),
                Icon(
                  Icons.mode_comment_outlined,
                  size: 16,
                  color: AppColors.textSecondary(context),
                ),
                const SizedBox(width: 4),
                Text(
                  discussion.comments.length.toString(),
                  style: Styles.text11GrayW500(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
