import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/labs/data/models/lab_models.dart';
import 'package:lupus_app/features/labs/presentation/view_models/lab_view_model.dart';

void showAddLabReviewSheet(
  BuildContext context, {
  required LabModel lab,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AddLabReviewSheet(lab: lab),
  );
}

class _AddLabReviewSheet extends StatefulWidget {
  final LabModel lab;

  const _AddLabReviewSheet({required this.lab});

  @override
  State<_AddLabReviewSheet> createState() => _AddLabReviewSheetState();
}

class _AddLabReviewSheetState extends State<_AddLabReviewSheet> {
  int _stars = 5;
  final Set<String> _selectedTags = {};
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _commentCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  List<({String key, String label})> _tagOptions(AppLocalizations l10n) => [
        (key: 'fast_results', label: l10n.tagFastResults),
        (key: 'gentle_draw', label: l10n.tagGentleDraw),
        (key: 'honored_discount', label: l10n.tagHonoredDiscount),
        (key: 'clean_lab', label: l10n.tagCleanLab),
      ];

  void _submit() {
    final l10n = context.l10n;
    final comment = _commentCtrl.text.trim();
    if (comment.isEmpty) {
      setState(() => _error = l10n.pleaseWriteReviewError);
      return;
    }

    final reviewer = _nameCtrl.text.trim().isEmpty
        ? l10n.anonymousLupusPatient
        : _nameCtrl.text.trim();

    LabViewModel.instance.addReview(
      labId: widget.lab.id,
      rating: _stars,
      comment: comment,
      reviewerName: reviewer,
      tags: _selectedTags.toList(),
    );

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.reviewAddedSnack,
            style: const TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary(context),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final tags = _tagOptions(l10n);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.rateLabExperienceTitle,
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 4),
            Text(
              widget.lab.displayName(l10n.isArabic),
              style: Styles.text12GrayW400(context),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final s = i + 1;
                      return IconButton(
                        onPressed: () => setState(() => _stars = s),
                        iconSize: 34,
                        icon: Icon(
                          s <= _stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: s <= _stars
                              ? AppColors.warningColor
                              : AppColors.graySoft,
                        ),
                      );
                    }),
                  ),
                  Text(
                    l10n.ratingWord(_stars),
                    style: Styles.text12BlackW700(context)
                        .copyWith(color: primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tags.map((t) {
                final selected = _selectedTags.contains(t.key);
                return FilterChip(
                  label: Text(
                    t.label,
                    style: Styles.text11PrimaryW600(context).copyWith(
                      color: selected
                          ? Colors.white
                          : AppColors.textPrimary(context),
                    ),
                  ),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: primary,
                  backgroundColor: isDark
                      ? AppColors.deepBlue
                      : AppColors.lavenderCard(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelected: (_) {
                    setState(() {
                      if (selected) {
                        _selectedTags.remove(t.key);
                      } else {
                        _selectedTags.add(t.key);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.reviewerNameLabel,
                hintText: l10n.reviewerNameHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: l10n.reviewCommentLabel,
                hintText: l10n.labReviewHint,
                errorText: _error,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(l10n.submitReviewBtn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
