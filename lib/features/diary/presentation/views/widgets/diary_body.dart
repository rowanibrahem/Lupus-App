import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/diary/data/models/diary_entry_model.dart';
import 'package:lupus_app/features/diary/presentation/view_models/diary_view_model.dart';
import 'package:lupus_app/features/diary/presentation/views/widgets/diary_entry_card.dart';
import 'package:lupus_app/features/diary/presentation/views/widgets/diary_summary_widgets.dart';

class DiaryBody extends StatelessWidget {
  const DiaryBody({super.key});

  void _add(BuildContext context) =>
      Navigator.of(context).pushNamed(Routes.addDiaryEntry);

  Future<void> _confirmDelete(
    BuildContext context,
    DiaryViewModel vm,
    DiaryEntryModel entry,
  ) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.tr('حذف المذكرة؟', 'Delete entry?'),
            style: Styles.text16BlackW700(ctx)),
        content: Text(
          l10n.tr('هل أنتِ متأكدة إنك عايزة تحذفي المذكرة دي؟',
              'Are you sure you want to delete this entry?'),
          style: Styles.textStyle14(ctx),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.tr('إلغاء', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                TextButton.styleFrom(foregroundColor: AppColors.errorColor),
            child: Text(l10n.tr('حذف', 'Delete')),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final removed = vm.deleteEntry(entry.id);
    if (removed == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(l10n.tr('تم حذف المذكرة', 'Entry deleted')),
        action: SnackBarAction(
          label: l10n.tr('تراجع', 'Undo'),
          onPressed: () => vm.restoreEntry(removed),
        ),
      ),
    );
  }

  String _dayLabel(BuildContext context, DateTime day) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return l10n.tr('اليوم', 'Today');
    if (diff == 1) return l10n.tr('أمس', 'Yesterday');
    return l10n.formatDate(day);
  }

  @override
  Widget build(BuildContext context) {
    final vm = DiaryViewModel.instance;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        if (vm.isEmpty) {
          return DiaryEmptyState(onAdd: () => _add(context));
        }

        final entries = vm.filteredEntries;

        // Flatten into header + entry rows.
        final rows = <Object>[];
        DateTime? lastDay;
        for (final e in entries) {
          if (lastDay != e.normalizedDate) {
            lastDay = e.normalizedDate;
            rows.add(lastDay);
          }
          rows.add(e);
        }

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      DiaryStatsCard(viewModel: vm),
                      const SizedBox(height: 16),
                      DiaryFilterBar(viewModel: vm),
                      const SizedBox(height: 8),
                    ]),
                  ),
                ),
                if (entries.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: DiaryEmptyState(
                      onAdd: () => _add(context),
                      isFiltered: true,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                    sliver: SliverList.builder(
                      itemCount: rows.length,
                      itemBuilder: (context, i) {
                        final row = rows[i];
                        if (row is DateTime) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 14, bottom: 8),
                            child: Text(
                              _dayLabel(context, row),
                              style: Styles.text14BlackW700(context),
                            ),
                          );
                        }
                        final entry = row as DiaryEntryModel;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DiaryEntryCard(
                            entry: entry,
                            onTap: () => Navigator.of(context).pushNamed(
                              Routes.addDiaryEntry,
                              arguments: entry,
                            ),
                            onDelete: () => _confirmDelete(context, vm, entry),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
