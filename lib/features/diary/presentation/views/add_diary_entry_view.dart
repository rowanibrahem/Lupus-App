import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/shared_widgets/theme_toggle_button.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/diary/data/models/diary_entry_model.dart';
import 'package:lupus_app/features/diary/presentation/view_models/diary_view_model.dart';
import 'package:lupus_app/features/diary/presentation/views/widgets/diary_mood_selector.dart';

class AddDiaryEntryView extends StatefulWidget {
  final DiaryEntryModel? existing;

  const AddDiaryEntryView({super.key, this.existing});

  @override
  State<AddDiaryEntryView> createState() => _AddDiaryEntryViewState();
}

class _AddDiaryEntryViewState extends State<AddDiaryEntryView> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  late DateTime _date;
  late TimeOfDay _time;
  DiaryMood? _mood;
  bool _showErrors = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final now = DateTime.now();
    _date = e?.normalizedDate ?? DateTime(now.year, now.month, now.day);
    _time = e?.time ?? TimeOfDay.fromDateTime(now);
    _mood = e?.mood;
    _titleCtrl.text = e?.title ?? '';
    _contentCtrl.text = e?.content ?? '';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    setState(() => _showErrors = true);
    if (_mood == null || _contentCtrl.text.trim().isEmpty) return;

    final dateTime =
        DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    final vm = DiaryViewModel.instance;
    final existing = widget.existing;

    if (existing != null) {
      final title = _titleCtrl.text.trim();
      vm.updateEntry(DiaryEntryModel(
        id: existing.id,
        dateTime: dateTime,
        mood: _mood!,
        title: title.isEmpty ? null : title,
        content: _contentCtrl.text.trim(),
      ));
    } else {
      vm.addEntry(
        dateTime: dateTime,
        mood: _mood!,
        title: _titleCtrl.text,
        content: _contentCtrl.text,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: _isEditing
            ? l10n.tr('تعديل المذكرة', 'Edit entry')
            : l10n.tr('مذكرة جديدة', 'New entry'),
        actions: const [ThemeToggleButton()],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        _SectionLabel(
                            l10n.tr('إيه إحساسك دلوقتي؟', 'How are you feeling?')),
                        const SizedBox(height: 14),
                        DiaryMoodSelector(
                          selected: _mood,
                          onChanged: (m) => setState(() => _mood = m),
                        ),
                        if (_showErrors && _mood == null)
                          _Error(l10n.tr('اختاري إحساسك', 'Pick a mood')),
                        const SizedBox(height: 24),
                        _SectionLabel(l10n.tr('عنوان (اختياري)', 'Title (optional)')),
                        const SizedBox(height: 8),
                        _field(
                          controller: _titleCtrl,
                          hint: l10n.tr('مثلاً: يوم هادي', 'e.g. A calm day'),
                          maxLines: 1,
                        ),
                        const SizedBox(height: 20),
                        _SectionLabel(
                            l10n.tr('عايزة تكتبي إيه عن يومك؟', 'Write about your day')),
                        const SizedBox(height: 8),
                        _field(
                          controller: _contentCtrl,
                          hint: l10n.tr('اكتبي هنا...', 'Write here...'),
                          maxLines: 8,
                          minLines: 6,
                          error: _showErrors && _contentCtrl.text.trim().isEmpty
                              ? l10n.tr('اكتبي حاجة الأول', 'Please write something')
                              : null,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _PickerTile(
                                icon: Icons.calendar_today_rounded,
                                text: l10n.formatDate(_date),
                                onTap: _pickDate,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _PickerTile(
                                icon: Icons.access_time_rounded,
                                text: l10n.formatTime(_time),
                                onTap: _pickTime,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        _isEditing
                            ? l10n.tr('حفظ التعديلات', 'Save changes')
                            : l10n.tr('إضافة', 'Add'),
                        style: Styles.text13WhiteW600(context)
                            .copyWith(fontSize: 15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required int maxLines,
    int? minLines,
    String? error,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: minLines,
      onChanged: (_) {
        if (_showErrors) setState(() {});
      },
      style: Styles.textStyle14(context)
          .copyWith(color: AppColors.textPrimary(context)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: Styles.textStyle14(context),
        errorText: error,
        filled: true,
        fillColor: AppColors.lavenderCard(context),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.primary(context), width: 1.2),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Styles.text14BlackW700(context));
}

class _Error extends StatelessWidget {
  final String text;
  const _Error(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          text,
          style: Styles.text12Gray(context).copyWith(color: AppColors.errorColor),
        ),
      );
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lavenderCard(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary(context)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Styles.text12BlackW700(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
