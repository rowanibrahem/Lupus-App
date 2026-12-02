import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/religion/presentation/view_models/religion_view_model.dart';
import 'package:lupus_app/features/religion/presentation/views/widgets/popup_adhkar_settings_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

class ReligionView extends StatefulWidget {
  const ReligionView({super.key});

  @override
  State<ReligionView> createState() => _ReligionViewState();
}

class _ReligionViewState extends State<ReligionView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ReligionViewModel.instance.adhkarSearchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openYoutube(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showAddTalkSheet(BuildContext context) {
    final l10n = context.l10n;
    final scholarCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    bool isPodcast = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.scaffoldBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border(sheetContext),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.addYoutubeLinkTitle,
                      style: Styles.text16BlackW700(sheetContext),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: scholarCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.scholarNameLabel,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.videoTitleLabel,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: urlCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.youtubeUrlLabel,
                        hintText: 'https://www.youtube.com/watch?v=...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.podcastBadge,
                        style: Styles.text12BlackW700(sheetContext),
                      ),
                      value: isPodcast,
                      onChanged: (v) => setSheetState(() => isPodcast = v),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          if (scholarCtrl.text.trim().isEmpty ||
                              titleCtrl.text.trim().isEmpty ||
                              urlCtrl.text.trim().isEmpty) {
                            return;
                          }
                          ReligionViewModel.instance.addCustomTalk(
                            scholar: scholarCtrl.text,
                            title: titleCtrl.text,
                            youtubeUrl: urlCtrl.text,
                            isPodcast: isPodcast,
                          );
                          Navigator.of(sheetContext).pop();
                        },
                        child: Text(l10n.add),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = ReligionViewModel.instance;
    final isMorning = DateTime.now().hour < 15;
    final featuredCatId = isMorning ? 'morning' : 'evening';
    final featuredCat = vm.getCategoryById(featuredCatId)!;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.religionTitle,
        actions: [
          IconButton(
            onPressed: () => showPopupAdhkarSettingsSheet(context),
            tooltip: l10n.popupAdhkarTitle,
            icon: Icon(
              Icons.layers_outlined,
              color: AppColors.textPrimary(context),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final categories = vm.filteredCategories;
          final talks = vm.talks;

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [Color(0xFF0E1E32), Color(0xFF131936)]
                    : const [Color(0xFFFDFBFF), Color(0xFFF5F0FF)],
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        onChanged: vm.setAdhkarSearchQuery,
                        style: Styles.textStyle14(context).copyWith(
                          color: AppColors.textPrimary(context),
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.religionSearchHint,
                          filled: true,
                          fillColor:
                              isDark ? AppColors.deepBlue : AppColors.whiteColor,
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: primary,
                            size: 21,
                          ),
                          suffixIcon: vm.adhkarSearchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    vm.setAdhkarSearchQuery('');
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.textSecondary(context),
                                  ),
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: AppColors.subtleBorder(context),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: AppColors.subtleBorder(context),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Arch-Topped Morning/Evening Hero Banner
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushNamed(
                          Routes.adhkarCategory,
                          arguments: featuredCat.id,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isMorning
                                  ? const [
                                      Color(0xFF4F46E5),
                                      Color(0xFF8B5CF6),
                                      Color(0xFFF59E0B),
                                    ]
                                  : const [
                                      Color(0xFF3B1D7A),
                                      Color(0xFF8B5CF6),
                                      Color(0xFFEA8C55),
                                    ],
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(110),
                              topRight: Radius.circular(110),
                              bottomLeft: Radius.circular(22),
                              bottomRight: Radius.circular(22),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primary.withValues(alpha: 0.25),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                isMorning
                                    ? Icons.wb_sunny_rounded
                                    : Icons.nights_stay_rounded,
                                color: const Color(0xFFFDE68A),
                                size: 32,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isMorning
                                    ? l10n.morningAdhkarTime
                                    : l10n.eveningAdhkarTime,
                                style: Styles.text12WhiteW400(context).copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isMorning
                                    ? l10n.morningAdhkarTitle
                                    : l10n.eveningAdhkarTitle,
                                style: Styles.text20BlackW700(context).copyWith(
                                  color: Colors.white,
                                  fontSize: 22,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.34),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Text(
                                  l10n.adhkarCountLabel(
                                    featuredCat.items.length,
                                  ),
                                  style: Styles.text12WhiteW400(context)
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Quran Calm Verse
                      Center(
                        child: Text(
                          l10n.quranCalmVerse,
                          style: Styles.text14BlackW700(context).copyWith(
                            color: primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Quick Interactive Tools Grid (Tasbih, Popup Adhkar, Hijri Events, Quran Soon)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 640 ? 4 : 2;
                          return GridView(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 106,
                            ),
                            children: [
                              _QuickToolCard(
                                icon: Icons.touch_app_rounded,
                                accent: const Color(0xFF059669),
                                title: l10n.floatingTasbihTitle,
                                subtitle: vm.floatingTasbihEnabled
                                    ? l10n.serviceRunningLabel
                                    : l10n.totalTasbihLabel(
                                        vm.totalTasbihCount,
                                      ),
                                isActive: vm.floatingTasbihEnabled,
                                onTap: () => Navigator.of(context)
                                    .pushNamed(Routes.floatingTasbih),
                              ),
                              _QuickToolCard(
                                icon: Icons.layers_rounded,
                                accent: const Color(0xFF0E2346),
                                title: l10n.popupAdhkarTitle,
                                subtitle: vm.popupAdhkarEnabled
                                    ? l10n.serviceRunningLabel
                                    : l10n.servicePausedLabel,
                                isActive: vm.popupAdhkarEnabled,
                                onTap: () =>
                                    showPopupAdhkarSettingsSheet(context),
                              ),
                              _QuickToolCard(
                                icon: Icons.history_edu_rounded,
                                accent: const Color(0xFFD97706),
                                title: l10n.hijriEventsTitle,
                                subtitle: vm.todayHijri.formatted(isAr),
                                onTap: () => Navigator.of(context)
                                    .pushNamed(Routes.hijriEvents),
                              ),
                              _QuickToolCard(
                                icon: Icons.menu_book_rounded,
                                accent: const Color(0xFF7C3AED),
                                title: l10n.quranSoonTitle,
                                subtitle: l10n.soonBadge,
                                onTap: () {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.serviceComingSoonSnack(
                                            l10n.quranSoonTitle,
                                          ),
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                },
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 22),

                      // Scholars & YouTube Talks Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              l10n.scholarsSectionTitle,
                              style: Styles.text16BlackW700(context),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(Routes.scholarTalksAll),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l10n.viewAll,
                              style: Styles.text11PrimaryW600(context),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _showAddTalkSheet(context),
                            tooltip: l10n.addYoutubeLinkBtn,
                            icon: Icon(
                              Icons.add_circle_outline_rounded,
                              size: 20,
                              color: primary,
                            ),
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 158,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: talks.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final talk = talks[index];
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _openYoutube(talk.youtubeUrl),
                                borderRadius: BorderRadius.circular(20),
                                child: Ink(
                                  width: 248,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.deepBlue
                                        : AppColors.whiteColor,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: talk.accentColor.withValues(
                                        alpha: isDark ? 0.35 : 0.2,
                                      ),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (isDark
                                                ? Colors.black
                                                : talk.accentColor)
                                            .withValues(
                                          alpha: isDark ? 0.2 : 0.08,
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
                                      Row(
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: talk.accentColor
                                                  .withValues(
                                                alpha: isDark ? 0.24 : 0.14,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                            ),
                                            child: Icon(
                                              talk.isPodcast
                                                  ? Icons.podcasts_rounded
                                                  : Icons
                                                      .play_circle_fill_rounded,
                                              color: talk.accentColor,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  talk.scholar(isAr),
                                                  style: Styles.text12BlackW700(
                                                    context,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                Text(
                                                  talk.isPodcast
                                                      ? l10n.podcastBadge
                                                      : l10n.videoBadge,
                                                  style: Styles.text10GrayW500(
                                                    context,
                                                  ).copyWith(
                                                    color: talk.accentColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        talk.title(isAr),
                                        style: Styles.text12W500(context)
                                            .copyWith(
                                          fontWeight: FontWeight.w600,
                                          height: 1.4,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const Spacer(),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.ondemand_video_rounded,
                                            size: 14,
                                            color: Color(0xFFFF0000),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            l10n.watchOnYoutubeBtn,
                                            style: Styles.text10BlackW600(
                                              context,
                                            ).copyWith(
                                              color: talk.accentColor,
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
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Section Divider: ✦ أبواب الذكر والأدعية ✦
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: primary.withValues(alpha: 0.25),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '✦  ${l10n.adhkarSectionTitle}  ✦',
                              style: Styles.text14BlackW700(context).copyWith(
                                color: primary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: primary.withValues(alpha: 0.25),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Arch-Topped Adhkar Categories Grid (15 Categories!)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          int cols = 3;
                          if (constraints.maxWidth >= 760) {
                            cols = 5;
                          } else if (constraints.maxWidth >= 520) {
                            cols = 4;
                          }
                          return GridView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: categories.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 10,
                              mainAxisExtent: 124,
                            ),
                            itemBuilder: (context, index) {
                              final cat = categories[index];
                              return Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Navigator.of(context).pushNamed(
                                    Routes.adhkarCategory,
                                    arguments: cat.id,
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(56),
                                    topRight: Radius.circular(56),
                                    bottomLeft: Radius.circular(18),
                                    bottomRight: Radius.circular(18),
                                  ),
                                  child: Ink(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.deepBlue
                                          : AppColors.whiteColor,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(56),
                                        topRight: Radius.circular(56),
                                        bottomLeft: Radius.circular(18),
                                        bottomRight: Radius.circular(18),
                                      ),
                                      border: Border.all(
                                        color: cat.accentColor.withValues(
                                          alpha: isDark ? 0.35 : 0.22,
                                        ),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: isDark ? 0.2 : 0.04,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: cat.accentColor.withValues(
                                              alpha: isDark ? 0.22 : 0.12,
                                            ),
                                            border: Border.all(
                                              color: cat.accentColor.withValues(
                                                alpha: 0.28,
                                              ),
                                            ),
                                          ),
                                          child: Icon(
                                            cat.icon,
                                            color: cat.accentColor,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          cat.title(isAr),
                                          style: Styles.text10BlackW600(context)
                                              .copyWith(
                                            fontSize: 11,
                                            height: 1.25,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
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
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuickToolCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final bool isActive;
  final VoidCallback onTap;

  const _QuickToolCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isActive
                  ? AppColors.successColor
                  : accent.withValues(alpha: isDark ? 0.35 : 0.2),
              width: isActive ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: accent, size: 19),
                  ),
                  if (isActive)
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.successColor,
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                style: Styles.text12BlackW700(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Styles.text10GrayW500(context).copyWith(
                  color: isActive
                      ? AppColors.successText(context)
                      : AppColors.textSecondary(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
