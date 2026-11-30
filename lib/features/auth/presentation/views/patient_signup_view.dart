import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';
import 'package:lupus_app/core/constants/app_constants.dart';
import 'package:lupus_app/core/constants/app_text.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/body_view.dart';
import 'package:lupus_app/core/shared_widgets/label_dropdown_menu.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/auth/data/modals/patient_signup_model.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/already_have_account_text.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/auth_banner.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/patient_signup_step_one_actions.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/patient_signup_step_one_fields.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/step_indicator.dart';

class PatientSignupView extends StatefulWidget {
  const PatientSignupView({super.key});

  @override
  State<PatientSignupView> createState() => _PatientSignupViewState();
}

class _PatientSignupViewState extends State<PatientSignupView> {
  final PageController _controller = PageController();
  PatientSignupModel model = const PatientSignupModel();

  void nextPage() => _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

  void previousPage() => _controller.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

  final selectedDose = ValueNotifier<String?>(AppConstants.doses[1]);
  final selectedFrequency = ValueNotifier<String?>(AppConstants.frequencyOptions[2]);
  final selectedLupusType = ValueNotifier<String?>(AppConstants.lupusTypes.first);

  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> step2FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> step3FormKey = GlobalKey<FormState>();

  final TextEditingController _medicationsController = TextEditingController();
  final TextEditingController _diagnosisDateController = TextEditingController();
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _otherDiseasesController = TextEditingController();
  final TextEditingController _drugAllergiesController = TextEditingController();
  final TextEditingController _specialNeedsController = TextEditingController();
  final TextEditingController _reportsController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    selectedDose.dispose();
    selectedFrequency.dispose();
    selectedLupusType.dispose();
    _medicationsController.dispose();
    _diagnosisDateController.dispose();
    _symptomsController.dispose();
    _otherDiseasesController.dispose();
    _drugAllergiesController.dispose();
    _specialNeedsController.dispose();
    _reportsController.dispose();
    super.dispose();
  }

  Future<void> _pickDiagnosisDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      locale: const Locale('ar'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _diagnosisDateController.text =
          '${picked.year}/${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _pickReportFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null && result.files.isNotEmpty) {
        _reportsController.text = result.files.first.name;
      }
    } catch (_) {
      // Ignore picker errors on unsupported platforms
    }
  }

  void _completeSignup() {
    context.read<PsychologicalSupportCubit>().setUserRole(AppUserRole.patient);
    Navigator.of(context).pushNamedAndRemoveUntil(
      Routes.bottomNavBar,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BodyView(
      PageView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        children: [_buildStep1(), _buildStep2(), _buildStep3()],
      ),
    );
  }

  Widget _buildStepHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconButton(
              onPressed: previousPage,
              icon: Icon(
                Icons.arrow_back,
                color: AppColors.textPrimary(context),
              ),
            ),
          ),
          Text(
            title,
            style: Styles.text20BlackW700(context),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      child: Form(
        key: step1FormKey,
        child: Column(
          spacing: 16,
          children: [
            const AuthBanner(title: AppText.patientSignupTitle),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                spacing: 18,
                children: [
                  const PatientSignupStepOneFields(),
                  PatientSignupStepOneActions(
                    onPressed: () {
                      if (step1FormKey.currentState?.validate() ?? true) {
                        step1FormKey.currentState?.save();
                        nextPage();
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      child: Form(
        key: step2FormKey,
        child: Column(
          children: [
            _buildStepHeader(AppText.patientSignupTitle),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                spacing: 18,
                children: [
                  LabelTextFormField(
                    controller: _medicationsController,
                    label: AppText.currentMedications,
                    hintText: AppText.enterMedications,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<String?>(
                          valueListenable: selectedDose,
                          builder: (context, value, _) {
                            return LabelDropdownMenu<String>(
                              label: AppText.dose,
                              initialSelection: value,
                              onSelected: (v) => selectedDose.value = v,
                              dropdownMenuEntries: AppConstants.doses
                                  .map((e) => DropdownMenuEntry(value: e, label: e))
                                  .toList(),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ValueListenableBuilder<String?>(
                          valueListenable: selectedFrequency,
                          builder: (context, value, _) {
                            return LabelDropdownMenu<String>(
                              label: AppText.frequency,
                              initialSelection: value,
                              onSelected: (v) => selectedFrequency.value = v,
                              dropdownMenuEntries: AppConstants.frequencyOptions
                                  .map((e) => DropdownMenuEntry(value: e, label: e))
                                  .toList(),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  LabelTextFormField(
                    controller: _diagnosisDateController,
                    label: AppText.diagnosisDate,
                    hintText: AppText.birthDateHint,
                    prefixIcon: const Icon(Icons.calendar_month_outlined),
                    suffixIcon: const Icon(Icons.keyboard_arrow_down),
                    readOnly: true,
                    onTap: _pickDiagnosisDate,
                  ),
                  ValueListenableBuilder<String?>(
                    valueListenable: selectedLupusType,
                    builder: (context, value, _) {
                      return LabelDropdownMenu<String>(
                        label: AppText.lupusType,
                        initialSelection: value,
                        onSelected: (v) => selectedLupusType.value = v,
                        dropdownMenuEntries: AppConstants.lupusTypes
                            .map((e) => DropdownMenuEntry(value: e, label: e))
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const StepIndicator(
                        stepText: AppText.page2Of2,
                        latestStep: true,
                      ),
                      ElevatedButton(
                        onPressed: () {
                          if (step2FormKey.currentState?.validate() ?? true) {
                            step2FormKey.currentState?.save();
                            nextPage();
                          }
                        },
                        child: const Text(AppText.confirm),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const AlreadyHaveAccountText(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      child: Form(
        key: step3FormKey,
        child: Column(
          children: [
            _buildStepHeader(AppText.completeProfile),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                spacing: 18,
                children: [
                  LabelTextFormField(
                    controller: _symptomsController,
                    label: AppText.symptoms,
                    hintText: AppText.enterSymptoms,
                  ),
                  LabelTextFormField(
                    controller: _otherDiseasesController,
                    label: AppText.otherDiseases,
                    hintText: AppText.enterOtherDiseases,
                  ),
                  LabelTextFormField(
                    controller: _drugAllergiesController,
                    label: AppText.drugAllergies,
                    hintText: AppText.enterDrugAllergies,
                  ),
                  LabelTextFormField(
                    controller: _specialNeedsController,
                    label: AppText.specialNeeds,
                    hintText: AppText.enterSpecialNeeds,
                  ),
                  LabelTextFormField(
                    controller: _reportsController,
                    label: AppText.uploadReports,
                    hintText: AppText.addLinkOrUpload,
                    prefixIcon: const Icon(Icons.attach_file_rounded),
                    readOnly: true,
                    onTap: _pickReportFile,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _completeSignup,
                      child: const Text(AppText.confirm),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
