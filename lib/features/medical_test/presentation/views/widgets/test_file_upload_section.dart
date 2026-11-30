import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/data/models/medical_test_model.dart';
import 'package:lupus_app/features/medical_test/data/services/medical_file_service.dart';

class TestFileUploadSection extends StatelessWidget {
  final List<MedicalTestFile> files;
  final MedicalFileService fileService;
  final ValueChanged<List<MedicalTestFile>> onFilesAdded;
  final ValueChanged<String> onFileRemoved;
  final String? title;
  final bool showTitle;

  const TestFileUploadSection({
    super.key,
    required this.files,
    required this.fileService,
    required this.onFilesAdded,
    required this.onFileRemoved,
    this.title,
    this.showTitle = true,
  });

  void _showPickerOptions(BuildContext context) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border(sheetContext),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.chooseUploadMethod,
                  style: Styles.text14BlackW700(sheetContext),
                ),
                const SizedBox(height: 12),
                _PickerOptionTile(
                  icon: Icons.picture_as_pdf_outlined,
                  title: l10n.pickPdfOrImages,
                  subtitle: l10n.fromDeviceFiles,
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final result = await fileService.pickFiles();
                    if (!context.mounted) return;
                    _handleResult(context, result);
                  },
                ),
                _PickerOptionTile(
                  icon: Icons.photo_library_outlined,
                  title: l10n.pickFromGallery,
                  subtitle: l10n.canPickMultipleImages,
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final result = await fileService.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (!context.mounted) return;
                    _handleResult(context, result);
                  },
                ),
                _PickerOptionTile(
                  icon: Icons.camera_alt_outlined,
                  title: l10n.takePhotoCamera,
                  subtitle: l10n.captureTestPaper,
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final result = await fileService.pickImage(
                      source: ImageSource.camera,
                    );
                    if (!context.mounted) return;
                    _handleResult(context, result);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleResult(BuildContext context, FilePickResult result) {
    if (result.files.isNotEmpty) {
      onFilesAdded(result.files);
    }
    if (result.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage!),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) ...[
          Text(
            title ?? l10n.testFiles,
            style: TextStyle(
              color: AppColors.textPrimary(context),
              fontWeight: FontWeight.w600,
              fontSize: 12,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 8),
        ],
        InkWell(
          onTap: () => _showPickerOptions(context),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: primary.withValues(alpha: 0.3),
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.softSurface(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    color: primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.tapToUploadFiles,
                  style: Styles.text14BlackW700(context).copyWith(
                    color: primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.uploadFilesHint,
                  textAlign: TextAlign.center,
                  style: Styles.text11GrayW500(context).copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ),
        if (files.isNotEmpty) ...[
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: files.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final file = files[index];
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.softSurface(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _FileLeadingThumbnail(file: file),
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
                      onPressed: () => onFileRemoved(file.id),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.errorColor,
                        size: 20,
                      ),
                      tooltip: l10n.removeFile,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _FileLeadingThumbnail extends StatelessWidget {
  final MedicalTestFile file;

  const _FileLeadingThumbnail({required this.file});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    if (file.isImage && File(file.path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(file.path),
          width: 40,
          height: 40,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: file.isPdf
            ? AppColors.errorColor.withValues(alpha: 0.14)
            : primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        file.isPdf ? Icons.picture_as_pdf_rounded : Icons.image_outlined,
        color: file.isPdf ? AppColors.errorColor : primary,
        size: 22,
      ),
    );
  }
}

class _PickerOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PickerOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.softSurface(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary(context)),
      ),
      title: Text(title, style: Styles.text12BlackW700(context)),
      subtitle: Text(subtitle, style: Styles.text11GrayW500(context)),
      onTap: onTap,
    );
  }
}
