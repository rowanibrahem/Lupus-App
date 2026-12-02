import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/view_models/awareness_view_model.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessArticlesTab extends StatefulWidget {
  const AwarenessArticlesTab({super.key});

  @override
  State<AwarenessArticlesTab> createState() => _AwarenessArticlesTabState();
}

class _AwarenessArticlesTabState extends State<AwarenessArticlesTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = AwarenessViewModel.instance.articleSearchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
        final articles = vm.filteredArticles;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search bar
              TextField(
                controller: _searchController,
                onChanged: vm.setArticleSearchQuery,
                style: Styles.textStyle14(context).copyWith(
                  color: AppColors.textPrimary(context),
                ),
                decoration: InputDecoration(
                  hintText: l10n.searchArticlesHint,
                  filled: true,
                  fillColor: isDark
                      ? AppColors.deepBlue
                      : AppColors.whiteColor,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: primary,
                    size: 20,
                  ),
                  suffixIcon: vm.articleSearchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            vm.setArticleSearchQuery('');
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textSecondary(context),
                          ),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: AppColors.subtleBorder(context),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: AppColors.subtleBorder(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // All / Saved Filter Chips
              Row(
                children: [
                  ChoiceChip(
                    label: Text(
                      l10n.allArticlesLabel,
                      style: Styles.text12W500(context).copyWith(
                        color: !vm.showSavedOnly
                            ? Colors.white
                            : AppColors.textPrimary(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: !vm.showSavedOnly,
                    showCheckmark: false,
                    selectedColor: primary,
                    backgroundColor: isDark
                        ? AppColors.deepBlue
                        : AppColors.whiteColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onSelected: (_) => vm.setShowSavedOnly(false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    avatar: Icon(
                      Icons.bookmark_rounded,
                      size: 15,
                      color: vm.showSavedOnly ? Colors.white : primary,
                    ),
                    label: Text(
                      l10n.savedOnlyLabel,
                      style: Styles.text12W500(context).copyWith(
                        color: vm.showSavedOnly
                            ? Colors.white
                            : AppColors.textPrimary(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: vm.showSavedOnly,
                    showCheckmark: false,
                    selectedColor: primary,
                    backgroundColor: isDark
                        ? AppColors.deepBlue
                        : AppColors.whiteColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onSelected: (_) => vm.setShowSavedOnly(true),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (articles.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Center(
                    child: Text(
                      l10n.noArticlesFound,
                      style: Styles.text14BlackW700(context),
                    ),
                  ),
                )
              else
                ...articles.map((article) {
                  final saved = vm.isBookmarked(article.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pushNamed(
                          Routes.awarenessArticleDetails,
                          arguments: article.id,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Ink(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.deepBlue
                                : AppColors.whiteColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: article.accentColor.withValues(
                                alpha: isDark ? 0.3 : 0.18,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isDark
                                        ? Colors.black
                                        : article.accentColor)
                                    .withValues(alpha: isDark ? 0.2 : 0.07),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: article.accentColor.withValues(
                                        alpha: isDark ? 0.22 : 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      article.icon,
                                      color: article.accentColor,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          article.category(isAr),
                                          style: Styles.text10BlackW600(context)
                                              .copyWith(
                                            color: article.accentColor,
                                          ),
                                        ),
                                        Text(
                                          l10n.readTimeMin(article.readMinutes),
                                          style: Styles.text10GrayW500(context),
                                        ),
                                      ],
                                    ),
                                  ),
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
                                          : AppColors.textSecondary(context),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                article.title(isAr),
                                style: Styles.text14BlackW700(context),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                article.summary(isAr),
                                style: Styles.text12GrayW400(context).copyWith(
                                  height: 1.45,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(
                                    Icons.verified_outlined,
                                    size: 14,
                                    color: AppColors.textSecondary(context),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      l10n.sourceLabel(article.sourceName),
                                      style: Styles.text10GrayW500(context),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 13,
                                    color: article.accentColor,
                                  ),
                                ],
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
