import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/diary/data/models/diary_entry_model.dart';

/// Horizontal, wrap-friendly mood picker used in the add/edit form.
class DiaryMoodSelector extends StatelessWidget {
  final DiaryMood? selected;
  final ValueChanged<DiaryMood> onChanged;

  const DiaryMoodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        for (final mood in DiaryMood.values)
          Expanded(
            child: _MoodTile(
              mood: mood,
              label: mood.label(l10n),
              isSelected: selected == mood,
              onTap: () => onChanged(mood),
            ),
          ),
      ],
    );
  }
}

class _MoodTile extends StatelessWidget {
  final DiaryMood mood;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodTile({
    required this.mood,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = mood.color;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: isSelected ? 58 : 50,
            height: isSelected ? 58 : 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? color.withValues(alpha: 0.18)
                  : AppColors.lavenderCard(context),
              border: Border.all(
                color: isSelected ? color : Colors.transparent,
                width: 2,
              ),
            ),
            child: Text(
              mood.emoji,
              style: TextStyle(fontSize: isSelected ? 28 : 24),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (isSelected
                    ? Styles.text11PrimaryW600(context)
                    : Styles.text11GrayW500(context))
                .copyWith(color: isSelected ? color : null),
          ),
        ],
      ),
    );
  }
}
