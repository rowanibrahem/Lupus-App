import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/data/models/medical_test_model.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/date_picker_field.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/test_file_upload_section.dart';

class MedicalOldTestBody extends StatefulWidget {
  const MedicalOldTestBody({super.key});

  @override
  State<MedicalOldTestBody> createState() => _MedicalOldTestBodyState();
}

class _MedicalOldTestBodyState extends State<MedicalOldTestBody> {
  final _formKey = GlobalKey<FormState>();
  final _doctorNameController = TextEditingController();
  final _testNameController = TextEditingController();
  final _testDateController = TextEditingController();
  final _testNotesController = TextEditingController();

  final MedicalTestViewModel _viewModel = MedicalTestViewModel.instance;
  DateTime? _selectedDate;
  final List<MedicalTestFile> _attachedFiles = [];

  @override
  void dispose() {
    _doctorNameController.dispose();
    _testNameController.dispose();
    _testDateController.dispose();
    _testNotesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) return;

    final l10n = context.l10n;
    _viewModel.addOldTest(
      testName: _testNameController.text,
      doctorName: _doctorNameController.text,
      date: _selectedDate!,
      notes: _testNotesController.text,
      files: _attachedFiles,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.oldTestSavedSuccess),
        backgroundColor: AppColors.primary(context),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: CustomCard(
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabelTextFormField(
                        label: l10n.treatingDoctor,
                        hintText: l10n.enterTreatingDoctor,
                        controller: _doctorNameController,
                      ),
                      const SizedBox(height: 16),
                      LabelTextFormField(
                        label: l10n.yourTestName,
                        hintText: l10n.enterTestName,
                        controller: _testNameController,
                        validator: l10n.requiredValidator,
                      ),
                      const SizedBox(height: 16),
                      DatePickerField(
                        label: l10n.testDate,
                        hintText: l10n.datePlaceholder,
                        controller: _testDateController,
                        selectedDate: _selectedDate,
                        lastDate: DateTime.now(),
                        validator: l10n.requiredValidator,
                        onDateSelected: (date) {
                          setState(() => _selectedDate = date);
                        },
                      ),
                      const SizedBox(height: 18),
                      TestFileUploadSection(
                        files: _attachedFiles,
                        fileService: _viewModel.fileService,
                        onFilesAdded: (newFiles) {
                          setState(() => _attachedFiles.addAll(newFiles));
                        },
                        onFileRemoved: (fileId) {
                          setState(() {
                            _attachedFiles.removeWhere((f) => f.id == fileId);
                          });
                        },
                      ),
                      const SizedBox(height: 18),
                      Text(
                        l10n.testNotes,
                        style: TextStyle(
                          color: AppColors.textPrimary(context),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _testNotesController,
                        minLines: 4,
                        maxLines: 6,
                        decoration: InputDecoration(
                          hintText: l10n.testNotesHint,
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Bottom pinned button
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            border: AppColors.isDark(context)
                ? const Border(top: BorderSide(color: AppColors.indigoDark))
                : null,
            boxShadow: AppColors.isDark(context)
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
          ),
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add, color: AppColors.whiteColor, size: 20),
              label: Text(
                l10n.add,
                style: Styles.text16WhiteW700(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
