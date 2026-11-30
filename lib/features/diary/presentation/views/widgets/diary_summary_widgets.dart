import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/diary/data/models/diary_entry_model.dart';
import 'package:lupus_app/features/diary/presentation/view_models/diary_view_model.dart';

/// Gradient summary card (same purple gradient language as the rest of the app)
/// with streak / monthly count / dominant mood.
class DiaryStatsCard extends StatelessWidget {
  final DiaryViewModel viewModel;

  const DiaryStatsCard({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dominant = viewModel.dominantMood;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [Color(0xFF5405BA), Color(0xFF9F69F7)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.tr('رحلتك مع مذكراتك ✨', 'Your journaling journey ✨'),
            style: Styles.text16WhiteW700(context),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.tr(
              'كتابة يومك بتساعدك تفهمي نفسك وتتابعي حالتك.',
              'Writing about your day helps you understand yourself.',
            ),
            style: Styles.text12WhiteW400(context),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(
                value: '${viewModel.streak}',
                label: l10n.tr('أيام متتالية', 'Day streak'),
                icon: Icons.local_fire_department_rounded,
              ),
              _divider(),
              _Stat(
                value: '${viewModel.thisMonthCount}',
                label: l10n.tr('هذا الشهر', 'This month'),
                icon: Icons.calendar_month_rounded,
              ),
              _divider(),
              _Stat(
                value: dominant?.emoji ?? '—',
                label: l10n.tr('الأكثر تكراراً', 'Top mood'),
                icon: null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 36,
        color: Colors.white.withValues(alpha: 0.25),
      );
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;

  const _Stat({required this.value, required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 4),
              ],
              Text(
                value,
                style: Styles.text20BlackW700(context)
                    .copyWith(color: Colors.white, height: 1.2),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Styles.text12WhiteW400(context).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Search + mood filter chips.
class DiaryFilterBar extends StatelessWidget {
  final DiaryViewModel viewModel;

  const DiaryFilterBar({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Column(
      children: [
        TextField(
          onChanged: viewModel.setQuery,
          style: Styles.textStyle14(context)
              .copyWith(color: AppColors.textPrimary(context)),
          decoration: InputDecoration(
            hintText: l10n.tr('ابحث في مذكراتك...', 'Search your journal...'),
            hintStyle: Styles.textStyle14(context),
            prefixIcon: Icon(Icons.search_rounded,
                color: AppColors.textSecondary(context)),
            filled: true,
            fillColor: AppColors.lavenderCard(context),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: primary, width: 1.2),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: l10n.tr('الكل', 'All'),
                selected: viewModel.moodFilter == null,
                color: primary,
                onTap: () {
                  if (viewModel.moodFilter != null) {
                    viewModel.setMoodFilter(viewModel.moodFilter);
                  }
                },
              ),
              for (final mood in DiaryMood.values)
                _FilterChip(
                  label: '${mood.emoji} ${mood.label(l10n)}',
                  selected: viewModel.moodFilter == mood,
                  color: mood.color,
                  onTap: () => viewModel.setMoodFilter(mood),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? color : AppColors.lavenderCard(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: Styles.text12W500(context).copyWith(
              color: selected ? Colors.white : AppColors.textPrimary(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class DiaryEmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  final bool isFiltered;

  const DiaryEmptyState({
    super.key,
    required this.onAdd,
    this.isFiltered = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withValues(alpha: 0.10),
              ),
              child: Icon(
                isFiltered
                    ? Icons.search_off_rounded
                    : Icons.auto_stories_rounded,
                size: 56,
                color: primary,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              isFiltered
                  ? l10n.tr('مفيش نتائج', 'No results')
                  : l10n.tr('مذكراتك فاضية', 'Your journal is empty'),
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 10),
            Text(
              isFiltered
                  ? l10n.tr('جرّبي تغيير البحث أو الفلتر.',
                      'Try changing your search or filter.')
                  : l10n.tr(
                      'اكتبي أول مذكرة وشاركي إحساسك النهاردة. كل يوم بيفرق.',
                      'Write your first entry and capture how you feel today.',
                    ),
              textAlign: TextAlign.center,
              style: Styles.text13GrayW400(context),
            ),
            if (!isFiltered) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.tr('أضف مذكرة', 'Add entry')),
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 14),
                  shape: const StadiumBorder(),
                  textStyle: Styles.text13WhiteW600(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
