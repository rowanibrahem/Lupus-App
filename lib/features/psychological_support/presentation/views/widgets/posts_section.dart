import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/section_header.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class PostsSection extends StatelessWidget {
  const PostsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width * 0.68).clamp(230.0, 300.0);

    return BlocBuilder<PsychologicalSupportCubit, PsychologicalSupportState>(
      builder: (context, state) {
        final previewPosts = state.posts.take(4).toList();
        return Column(
          children: [
            const SizedBox(height: 16),
            SectionHeader(
              title: l10n.postsTitle,
              onViewAll: () => Navigator.of(context).pushNamed(Routes.posts),
            ),
            SizedBox(
              height: 146,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 4),
                scrollDirection: Axis.horizontal,
                itemCount: previewPosts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) => _PostPreviewCard(
                  post: previewPosts[index],
                  width: cardWidth,
                  onTap: () => Navigator.of(context).pushNamed(Routes.posts),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PostPreviewCard extends StatelessWidget {
  final SupportPost post;
  final double width;
  final VoidCallback onTap;

  const _PostPreviewCard({
    required this.post,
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
                  backgroundImage: AssetImage(post.author.avatar),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    post.author.name(l10n.isArabic),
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
                post.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Styles.text12GrayW400(context).copyWith(
                  color: AppColors.textPrimary(context),
                  height: 1.55,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
