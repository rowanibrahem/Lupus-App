import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';
import 'package:lupus_app/features/religion/data/services/dhikr_tts_service.dart';
import 'package:lupus_app/features/religion/presentation/view_models/religion_view_model.dart';

class AdhkarCategoryView extends StatefulWidget {
  final String categoryId;

  const AdhkarCategoryView({
    super.key,
    required this.categoryId,
  });

  @override
  State<AdhkarCategoryView> createState() => _AdhkarCategoryViewState();
}

class _AdhkarCategoryViewState extends State<AdhkarCategoryView> {
  @override
  void dispose() {
    DhikrTtsService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final vm = ReligionViewModel.instance;
    final category = vm.getCategoryById(widget.categoryId);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: category?.title(isAr) ?? l10n.adhkarSectionTitle,
        actions: category == null
            ? null
            : [
                IconButton(
                  onPressed: () => vm.resetCategory(category),
                  tooltip: l10n.resetCategoryCounter,
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: AppColors.textPrimary(context),
                  ),
                ),
              ],
      ),
      body: category == null
          ? Center(child: Text(l10n.noArticlesFound))
          : ListenableBuilder(
              listenable: vm,
              builder: (context, _) {
                final completedItems = category.items
                    .where((item) => vm.progressFor(item.id) >= item.repeatCount)
                    .length;
                final totalItems = category.items.length;
                final overallFraction =
                    totalItems == 0 ? 0.0 : completedItems / totalItems;

                return Container(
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
                      constraints: const BoxConstraints(maxWidth: 880),
                      child: Column(
                        children: [
                          // Overall Progress Header
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      category.title(isAr),
                                      style: Styles.text14BlackW700(context),
                                    ),
                                    Text(
                                      '$completedItems / $totalItems',
                                      style: Styles.text12BlackW700(context)
                                          .copyWith(color: category.accentColor),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: overallFraction,
                                    minHeight: 6,
                                    backgroundColor:
                                        AppColors.subtleBorder(context),
                                    color: category.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                              itemCount: category.items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                final item = category.items[index];
                                final count = vm.progressFor(item.id);
                                final done = count >= item.repeatCount;
                                final fraction = item.repeatCount == 0
                                    ? 1.0
                                    : (count / item.repeatCount)
                                        .clamp(0.0, 1.0);
                                final benefit = item.benefit(isAr);

                                return ValueListenableBuilder<String?>(
                                  valueListenable:
                                      DhikrTtsService.instance.speakingId,
                                  builder: (context, speakingId, _) {
                                    final isSpeaking = speakingId == item.id;
                                    return Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () => vm.incrementDhikr(item),
                                        borderRadius: BorderRadius.circular(22),
                                        child: Ink(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: done
                                                ? AppColors.successBg(context)
                                                : (isDark
                                                    ? AppColors.deepBlue
                                                    : AppColors.whiteColor),
                                            borderRadius:
                                                BorderRadius.circular(22),
                                            border: Border.all(
                                              color: done
                                                  ? AppColors.successColor
                                                      .withValues(alpha: 0.45)
                                                  : category.accentColor
                                                      .withValues(
                                                      alpha:
                                                          isDark ? 0.3 : 0.18,
                                                    ),
                                              width: 1.2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: isDark ? 0.22 : 0.05,
                                                ),
                                                blurRadius: 12,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Arabic Dhikr Text
                                              Text(
                                                item.textAr,
                                                textDirection:
                                                    TextDirection.rtl,
                                                style: Styles.text16BlackW700(
                                                  context,
                                                ).copyWith(
                                                  height: 1.85,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              if (!isAr) ...[
                                                const SizedBox(height: 8),
                                                Text(
                                                  item.translationEn,
                                                  style: Styles.text12GrayW400(
                                                    context,
                                                  ).copyWith(height: 1.5),
                                                ),
                                              ],
                                              if (benefit != null) ...[
                                                const SizedBox(height: 8),
                                                Text(
                                                  benefit,
                                                  style: Styles.text11GrayW500(
                                                    context,
                                                  ).copyWith(
                                                    color: category.accentColor,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              ],
                                              const SizedBox(height: 12),
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                child: LinearProgressIndicator(
                                                  value: fraction,
                                                  minHeight: 5,
                                                  backgroundColor:
                                                      AppColors.subtleBorder(
                                                    context,
                                                  ),
                                                  color: done
                                                      ? AppColors.successColor
                                                      : category.accentColor,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              // Bottom Controls: Counter + TTS Listen + Share
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 12,
                                                      vertical: 6,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: done
                                                          ? AppColors
                                                              .successColor
                                                          : category.accentColor
                                                              .withValues(
                                                              alpha: isDark
                                                                  ? 0.25
                                                                  : 0.14,
                                                            ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        14,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      done
                                                          ? l10n.dhikrDoneBadge
                                                          : '$count / ${item.repeatCount}',
                                                      style: Styles
                                                          .text12BlackW700(
                                                        context,
                                                      ).copyWith(
                                                        color: done
                                                            ? Colors.white
                                                            : category
                                                                .accentColor,
                                                      ),
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  // TTS Audio Read Button
                                                  OutlinedButton.icon(
                                                    onPressed: () =>
                                                        DhikrTtsService.instance
                                                            .toggleSpeak(
                                                      id: item.id,
                                                      text: item.textAr,
                                                      languageCode: 'ar-SA',
                                                    ),
                                                    icon: Icon(
                                                      isSpeaking
                                                          ? Icons
                                                              .stop_circle_outlined
                                                          : Icons
                                                              .volume_up_rounded,
                                                      size: 17,
                                                    ),
                                                    label: Text(
                                                      isSpeaking
                                                          ? l10n.stopListenBtn
                                                          : l10n.listenDhikrBtn,
                                                    ),
                                                    style: OutlinedButton
                                                        .styleFrom(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 10,
                                                        vertical: 6,
                                                      ),
                                                      minimumSize: Size.zero,
                                                      tapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  IconButton(
                                                    onPressed: () =>
                                                        AwarenessShareHelper
                                                            .copyAndOfferSend(
                                                      context,
                                                      item.textAr,
                                                    ),
                                                    icon: Icon(
                                                      Icons.share_outlined,
                                                      size: 19,
                                                      color: AppColors
                                                          .textSecondary(
                                                        context,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
