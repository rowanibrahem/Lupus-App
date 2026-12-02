import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';
import 'package:lupus_app/features/religion/presentation/view_models/religion_view_model.dart';
import 'package:url_launcher/url_launcher.dart';

enum _TalkFilter { all, videos, podcasts }

class ScholarTalksAllView extends StatefulWidget {
  const ScholarTalksAllView({super.key});

  @override
  State<ScholarTalksAllView> createState() => _ScholarTalksAllViewState();
}

class _ScholarTalksAllViewState extends State<ScholarTalksAllView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _TalkFilter _filter = _TalkFilter.all;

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

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.scholarsSectionTitle,
        actions: [
          IconButton(
            onPressed: () => _showAddTalkSheet(context),
            tooltip: l10n.addYoutubeLinkBtn,
            icon: Icon(
              Icons.add_circle_outline_rounded,
              color: primary,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final q = _query.trim().toLowerCase();
          final filtered = vm.talks.where((t) {
            if (_filter == _TalkFilter.videos && t.isPodcast) return false;
            if (_filter == _TalkFilter.podcasts && !t.isPodcast) return false;
            if (q.isEmpty) return true;
            return t.scholarAr.toLowerCase().contains(q) ||
                t.scholarEn.toLowerCase().contains(q) ||
                t.titleAr.toLowerCase().contains(q) ||
                t.titleEn.toLowerCase().contains(q) ||
                t.topicAr.toLowerCase().contains(q) ||
                t.topicEn.toLowerCase().contains(q);
          }).toList();

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _query = v),
                          style: Styles.textStyle14(context).copyWith(
                            color: AppColors.textPrimary(context),
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.isArabic
                                ? 'ابحثي باسم الشيخ أو الموضوع...'
                                : 'Search by scholar or topic...',
                            filled: true,
                            fillColor: isDark
                                ? AppColors.deepBlue
                                : AppColors.lavenderCard(context),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: primary,
                              size: 20,
                            ),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.textSecondary(context),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _FilterPill(
                              label: l10n.filterAll,
                              selected: _filter == _TalkFilter.all,
                              onTap: () =>
                                  setState(() => _filter = _TalkFilter.all),
                            ),
                            const SizedBox(width: 8),
                            _FilterPill(
                              label: l10n.videoBadge,
                              selected: _filter == _TalkFilter.videos,
                              onTap: () =>
                                  setState(() => _filter = _TalkFilter.videos),
                            ),
                            const SizedBox(width: 8),
                            _FilterPill(
                              label: l10n.podcastBadge,
                              selected: _filter == _TalkFilter.podcasts,
                              onTap: () => setState(
                                () => _filter = _TalkFilter.podcasts,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final talk = filtered[index];
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _openYoutube(talk.youtubeUrl),
                            borderRadius: BorderRadius.circular(20),
                            child: Ink(
                              padding: const EdgeInsets.all(15),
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
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.2 : 0.05,
                                    ),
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
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: talk.accentColor.withValues(
                                            alpha: isDark ? 0.24 : 0.14,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(13),
                                        ),
                                        child: Icon(
                                          talk.isPodcast
                                              ? Icons.podcasts_rounded
                                              : Icons.play_circle_fill_rounded,
                                          color: talk.accentColor,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              talk.scholar(isAr),
                                              style:
                                                  Styles.text14BlackW700(context),
                                            ),
                                            Text(
                                              '${talk.isPodcast ? l10n.podcastBadge : l10n.videoBadge} • ${talk.topic(isAr)}',
                                              style:
                                                  Styles.text11GrayW500(context)
                                                      .copyWith(
                                                color: talk.accentColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            AwarenessShareHelper
                                                .copyAndOfferSend(
                                          context,
                                          '${talk.scholar(isAr)} - ${talk.title(isAr)}\n${talk.youtubeUrl}',
                                        ),
                                        icon: Icon(
                                          Icons.share_outlined,
                                          size: 19,
                                          color:
                                              AppColors.textSecondary(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    talk.title(isAr),
                                    style: Styles.text14BlackW700(context)
                                        .copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 1.45,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.ondemand_video_rounded,
                                        size: 16,
                                        color: Color(0xFFFF0000),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        l10n.watchOnYoutubeBtn,
                                        style: Styles.text11PrimaryW600(context)
                                            .copyWith(color: talk.accentColor),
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return ChoiceChip(
      label: Text(
        label,
        style: Styles.text12W500(context).copyWith(
          color: selected ? Colors.white : AppColors.textPrimary(context),
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: primary,
      backgroundColor: AppColors.lavenderCard(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      onSelected: (_) => onTap(),
    );
  }
}
