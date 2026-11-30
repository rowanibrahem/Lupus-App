import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class AddVoiceSessionView extends StatefulWidget {
  const AddVoiceSessionView({super.key});

  @override
  State<AddVoiceSessionView> createState() => _AddVoiceSessionViewState();
}

class _AddVoiceSessionViewState extends State<AddVoiceSessionView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _categoryController = TextEditingController();
  int _durationMinutes = 10;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    final cubit = context.read<PsychologicalSupportCubit>();

    cubit.addRecordedAudioSession(
      title: _titleController.text.trim(),
      duration: l10n.minutesLabel(_durationMinutes),
      speaker: cubit.state.currentUser.name(l10n.isArabic),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.audioAddedSnack),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDoctor = context.watch<PsychologicalSupportCubit>().state.isDoctor;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;
    const durations = [5, 10, 15, 20];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: l10n.addVoiceSessionTitle),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isDoctor) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.lavenderCard(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.favorite_outline_rounded,
                              color: primary, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.encouragingAudioNote,
                              style: Styles.text11GrayW500(context).copyWith(
                                color: AppColors.textPrimary(context),
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(l10n.voiceTitleLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    validator: l10n.requiredValidator,
                    decoration: InputDecoration(
                      hintText: l10n.voiceTitleHint,
                      prefixIcon: const Icon(Icons.edit_outlined),
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(l10n.shortDescLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.shortDescHint,
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(l10n.sessionTypeLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      hintText: l10n.sessionTypeOptionalHint,
                      prefixIcon: const Icon(Icons.category_outlined),
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Text(l10n.sessionDurationLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: durations.map((mins) {
                      final selected = _durationMinutes == mins;
                      return ChoiceChip(
                        label: Text(l10n.minutesLabel(mins)),
                        selected: selected,
                        selectedColor: primary,
                        backgroundColor: AppColors.lavenderCard(context),
                        labelStyle: Styles.text12W500(context).copyWith(
                          color: selected
                              ? Colors.white
                              : AppColors.textPrimary(context),
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide.none,
                        onSelected: (_) =>
                            setState(() => _durationMinutes = mins),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.mic_rounded, size: 20),
                      label: Text(
                        l10n.addAudioBtn,
                        style: Styles.text13WhiteW600(context).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
