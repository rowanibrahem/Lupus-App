import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_model.dart';
import 'package:lupus_app/features/doctors/presentation/view_models/doctor_view_model.dart';

void showAddDoctorReviewSheet(
  BuildContext context, {
  required DoctorModel doctor,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AddDoctorReviewSheet(doctor: doctor),
  );
}

class _AddDoctorReviewSheet extends StatefulWidget {
  final DoctorModel doctor;

  const _AddDoctorReviewSheet({required this.doctor});

  @override
  State<_AddDoctorReviewSheet> createState() => _AddDoctorReviewSheetState();
}

class _AddDoctorReviewSheetState extends State<_AddDoctorReviewSheet> {
  int _selectedStars = 5;
  final Set<String> _selectedTags = {};
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  List<({String key, String label})> _tagOptions(AppLocalizations l10n) => [
        (key: 'good_listener', label: l10n.tagGoodListener),
        (key: 'accurate_diagnosis', label: l10n.tagAccurateDiagnosis),
        (key: 'lupus_expert', label: l10n.tagLupusExpert),
        (key: 'fair_wait', label: l10n.tagFairWait),
        (key: 'helpful_staff', label: l10n.tagHelpfulStaff),
      ];

  void _submit() {
    final l10n = context.l10n;
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      setState(() => _errorText = l10n.pleaseWriteReviewError);
      return;
    }

    final reviewer = _nameController.text.trim().isEmpty
        ? l10n.anonymousLupusPatient
        : _nameController.text.trim();

    DoctorViewModel.instance.addReview(
      doctorId: widget.doctor.id,
      rating: _selectedStars,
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
              l10n.rateYourExperienceTitle,
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 4),
            Text(
              widget.doctor.displayName(l10n.isArabic),
              style: Styles.text12GrayW400(context),
            ),
            const SizedBox(height: 16),

            // Interactive Star Picker
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.subtleBorder(context)),
              ),
              child: Column(
                children: [
                  Text(
                    l10n.selectRatingPrompt,
                    style: Styles.text11GrayW500(context),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      final filled = star <= _selectedStars;
                      return IconButton(
                        onPressed: () => setState(() => _selectedStars = star),
                        iconSize: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        icon: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: filled
                              ? AppColors.warningColor
                              : AppColors.graySoft,
                        ),
                      );
                    }),
                  ),
                  Text(
                    l10n.ratingWord(_selectedStars),
                    style: Styles.text12BlackW700(context).copyWith(
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quick Feedback Tags
            Text(
              l10n.quickTagsTitle,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tags.map((tag) {
                final selected = _selectedTags.contains(tag.key);
                return FilterChip(
                  label: Text(
                    tag.label,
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
                  side: BorderSide(
                    color: selected ? primary : AppColors.subtleBorder(context),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelected: (_) {
                    setState(() {
                      if (selected) {
                        _selectedTags.remove(tag.key);
                      } else {
                        _selectedTags.add(tag.key);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Optional Name
            Text(
              l10n.reviewerNameLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: l10n.reviewerNameHint,
              ),
            ),
            const SizedBox(height: 14),

            // Written Feedback
            Text(
              l10n.reviewCommentLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 3,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                hintText: l10n.reviewCommentHint,
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: 18),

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
