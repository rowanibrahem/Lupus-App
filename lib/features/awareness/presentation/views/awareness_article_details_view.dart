import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/view_models/awareness_view_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessArticleDetailsView extends StatelessWidget {
  final String articleId;

  const AwarenessArticleDetailsView({
    super.key,
    required this.articleId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = AwarenessViewModel.instance;
    final article = vm.getArticleById(articleId);

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final saved = article != null && vm.isBookmarked(article.id);
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg(context),
          appBar: CustomAppBar(
            title: article?.category(isAr) ?? l10n.tabArticles,
            actions: article == null
                ? null
                : [
                    IconButton(
                      onPressed: () {
                        vm.toggleBookmark(article.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                saved
                                    ? l10n.articleRemovedSnack
                                    : l10n.articleSavedSnack,
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
                      icon: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        color: saved
                            ? primary
                            : AppColors.textPrimary(context),
                      ),
                    ),
                    IconButton(
                      onPressed: () => AwarenessShareHelper.copyAndOfferSend(
                        context,
                        '${article.title(isAr)}\n\n${article.summary(isAr)}\n(${article.sourceName} - ${article.sourceUrl})',
                      ),
                      icon: Icon(
                        Icons.share_outlined,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                  ],
          ),
          body: article == null
              ? Center(child: Text(l10n.noArticlesFound))
              : Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: isDark
                          ? const [Color(0xFF0E1E32), Color(0xFF131936)]
                          : const [Color(0xFFFDFBFF), Color(0xFFF4EEFF)],
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Article Header Banner
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: AlignmentDirectional.topStart,
                                  end: AlignmentDirectional.bottomEnd,
                                  colors: [
                                    article.accentColor
                                        .withValues(alpha: isDark ? 0.4 : 0.18),
                                    article.accentColor
                                        .withValues(alpha: isDark ? 0.16 : 0.06),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: article.accentColor
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: article.accentColor,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Text(
                                          article.category(isAr),
                                          style: Styles.text10BlackW600(context)
                                              .copyWith(color: Colors.white),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l10n.readTimeMin(article.readMinutes),
                                        style: Styles.text11GrayW500(context),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    article.title(isAr),
                                    style: Styles.text16BlackW700(context)
                                        .copyWith(height: 1.4),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Article Paragraphs
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.deepBlue
                                    : AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.subtleBorder(context),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: article
                                    .paragraphs(isAr)
                                    .map(
                                      (p) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12),
                                        child: Text(
                                          p,
                                          style: Styles.text13GrayW400(context)
                                              .copyWith(
                                            color: AppColors.textPrimary(context)
                                                .withValues(alpha: 0.92),
                                            height: 1.75,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Key Takeaways
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.lavenderCard(context),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: primary.withValues(alpha: 0.22),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.tips_and_updates_outlined,
                                        color: primary,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l10n.keyTakeawaysTitle,
                                        style: Styles.text14BlackW700(context),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ...article.takeaways(isAr).map(
                                        (point) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 8),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.check_circle_rounded,
                                                size: 16,
                                                color: primary,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  point,
                                                  style: Styles.text12W500(
                                                    context,
                                                  ).copyWith(height: 1.5),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Source Citation Box
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.deepBlue
                                    : AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.subtleBorder(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.successColor,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.sourceLabel(article.sourceName),
                                          style: Styles.text12BlackW700(context),
                                        ),
                                        Text(
                                          article.sourceUrl,
                                          style: Styles.text10GrayW500(context),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),
                            const AwarenessDisclaimerBanner(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
