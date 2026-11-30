import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/data/models/medical_test_model.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/reschedule_test_sheet.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/test_file_upload_section.dart';

class MedicalTestDetailsBody extends StatelessWidget {
  final MedicalTestModel test;

  const MedicalTestDetailsBody({
    super.key,
    required this.test,
  });

  Future<void> _openFile(BuildContext context, MedicalTestFile file) async {
    if (file.isImage && File(file.path).existsSync()) {
      _showImageViewer(context, file);
      return;
    }

    final error = await MedicalTestViewModel.instance.fileService.openFile(file);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }
  }

  Future<void> _downloadFile(BuildContext context, MedicalTestFile file) async {
    final message =
        await MedicalTestViewModel.instance.fileService.downloadFile(file);
    if (message != null && context.mounted) {
      final isSuccess = message.contains('بنجاح');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isSuccess ? AppColors.primary(context) : AppColors.errorColor,
        ),
      );
    }
  }

  void _showImageViewer(BuildContext context, MedicalTestFile file) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Image.file(
                    File(file.path),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                left: 16,
                child: SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _downloadFile(context, file),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                        ),
                        tooltip: l10n.downloadImage,
                        icon: const Icon(
                          Icons.download_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editNotesDialog(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: test.notes ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface(dialogContext),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            l10n.testNotes,
            style: Styles.text16BlackW700(dialogContext),
          ),
          content: TextFormField(
            controller: controller,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: l10n.notesDialogHint,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                l10n.cancel,
                style: Styles.text12BlackW700(dialogContext).copyWith(
                  color: AppColors.textSecondary(dialogContext),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.save, style: Styles.text12WhiteW400(dialogContext)),
            ),
          ],
        );
      },
    );

    if (saved == true) {
      MedicalTestViewModel.instance.updateTestNotes(test.id, controller.text);
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = MedicalTestViewModel.instance;
    final primary = AppColors.primary(context);
    final statusText = l10n.medicalTestStatus(
      isOldTest: test.isOldTest,
      hasResults: test.hasResults,
      isCompleted: test.isCompleted,
      isDueOrPast: test.isDueOrPast,
      fileCount: test.files.length,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header gradient summary card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: Styles.primaryGradientDecoration.copyWith(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SvgPicture.asset(
                    AssetIcons.tahalil,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primaryColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        test.testName,
                        style: Styles.text16WhiteW700(context),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.whiteColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          statusText,
                          style: Styles.text12WhiteW400(context).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Scheduled test actions: Mark as completed OR Reschedule
          if (test.isScheduledTest && !test.hasResults) ...[
            if (!test.isCompleted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: test.isDueOrPast
                      ? AppColors.warningBg(context)
                      : AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: test.isDueOrPast
                        ? AppColors.warningColor.withValues(alpha: 0.5)
                        : primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          test.isDueOrPast
                              ? Icons.notifications_active_rounded
                              : Icons.schedule_rounded,
                          color: test.isDueOrPast
                              ? AppColors.warningText(context)
                              : primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            test.isDueOrPast
                                ? l10n.dueBannerText
                                : l10n.upcomingBannerText,
                            style: Styles.text12BlackW700(context).copyWith(
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              viewModel.markTestCompleted(test.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.testMarkedCompletedSnack),
                                  backgroundColor: primary,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.successColor,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                              color: AppColors.whiteColor,
                            ),
                            label: Text(
                              l10n.markTestDone,
                              style: Styles.text12WhiteW400(context).copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                showRescheduleTestSheet(context, test),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surface(context),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              side: BorderSide(color: primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: Icon(
                              Icons.schedule_rounded,
                              size: 18,
                              color: primary,
                            ),
                            label: Text(
                              l10n.rescheduleAppointment,
                              style: Styles.text12BlackW700(context).copyWith(
                                color: primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.successBg(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.successColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.successText(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.completedBannerText,
                        style: Styles.text12BlackW700(context).copyWith(
                          color: AppColors.successText(context),
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
          ],

          // Test Info Card
          CustomCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.testInfoSection,
                  style: Styles.text14BlackW700(context),
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: l10n.dateLabel,
                  value: l10n.formatDate(test.date),
                ),
                if (test.time != null)
                  _DetailRow(
                    icon: Icons.access_time_rounded,
                    label: l10n.timeLabel,
                    value: l10n.formatTime(test.time!),
                  ),
                if (test.doctorName != null)
                  _DetailRow(
                    icon: Icons.medical_services_outlined,
                    label: l10n.doctorLabel,
                    value: test.doctorName!,
                  ),
                if (test.location != null)
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: l10n.locationLabel,
                    value: test.location!,
                  ),
                if (test.recurrence != null)
                  _DetailRow(
                    icon: Icons.repeat_rounded,
                    label: l10n.recurrenceLabel,
                    value: l10n.translateRecurrence(test.recurrence!),
                  ),
                if (test.reminderBefore != null)
                  _DetailRow(
                    icon: Icons.notifications_active_outlined,
                    label: l10n.reminderLabel,
                    value: l10n.translateTestReminder(test.reminderBefore!),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Attached Files / Results Section
          CustomCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.testFilesAndResults,
                      style: Styles.text14BlackW700(context),
                    ),
                    Text(
                      l10n.filesCount(test.files.length),
                      style: Styles.text11PrimaryW600(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (test.files.isNotEmpty) ...[
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: test.files.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final file = test.files[index];
                      return _AttachedResultCard(
                        file: file,
                        onOpen: () => _openFile(context, file),
                        onDownload: () => _downloadFile(context, file),
                        onRemove: () =>
                            viewModel.removeFileFromTest(test.id, file.id),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                TestFileUploadSection(
                  files: const [],
                  showTitle: false,
                  fileService: viewModel.fileService,
                  onFilesAdded: (newFiles) {
                    viewModel.addFilesToTest(test.id, newFiles);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.resultsUploadedSuccess),
                        backgroundColor: primary,
                      ),
                    );
                  },
                  onFileRemoved: (_) {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Notes Section
          CustomCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.testNotes,
                      style: Styles.text14BlackW700(context),
                    ),
                    TextButton.icon(
                      onPressed: () => _editNotesDialog(context),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: primary,
                      ),
                      label: Text(
                        test.notes == null ? l10n.addNote : l10n.edit,
                        style: Styles.text11PrimaryW600(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  test.notes ?? l10n.noNotesYet,
                  style: Styles.textStyle14(context).copyWith(
                    color: test.notes == null
                        ? AppColors.textSecondary(context)
                        : AppColors.textHeading(context),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.softSurface(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary(context)),
          ),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: Styles.text12Gray(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Styles.text12BlackW700(context),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachedResultCard extends StatelessWidget {
  final MedicalTestFile file;
  final VoidCallback onOpen;
  final VoidCallback onDownload;
  final VoidCallback onRemove;

  const _AttachedResultCard({
    required this.file,
    required this.onOpen,
    required this.onDownload,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final fileExists = File(file.path).existsSync();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.softSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: AppColors.isDark(context)
            ? Border.all(color: AppColors.indigoDark)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (file.isImage && fileExists)
            GestureDetector(
              onTap: onOpen,
              child: Stack(
                children: [
                  Image.file(
                    File(file.path),
                    width: double.infinity,
                    height: 170,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.zoom_in_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.tapToPreview,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: file.isPdf
                            ? AppColors.errorColor.withValues(alpha: 0.14)
                            : primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        file.isPdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.image_outlined,
                        color: file.isPdf ? AppColors.errorColor : primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Styles.text12BlackW700(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${file.extension.toUpperCase()} • ${file.formattedSize}',
                            style: Styles.text11GrayW500(context),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onRemove,
                      tooltip: l10n.deleteFile,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.errorColor,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onOpen,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: Icon(
                          file.isPdf
                              ? Icons.open_in_new_rounded
                              : Icons.visibility_outlined,
                          size: 16,
                          color: AppColors.whiteColor,
                        ),
                        label: Text(
                          file.isPdf ? l10n.openPdf : l10n.viewImage,
                          style: Styles.text12WhiteW400(context).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onDownload,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          side: BorderSide(color: primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: Icon(
                          Icons.download_rounded,
                          size: 16,
                          color: primary,
                        ),
                        label: Text(
                          l10n.download,
                          style: Styles.text12BlackW700(context).copyWith(
                            color: primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
