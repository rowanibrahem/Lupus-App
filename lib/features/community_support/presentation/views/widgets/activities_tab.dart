import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';

class ActivitiesTab extends StatelessWidget {
  const ActivitiesTab({super.key, required this.selectedTab});

  final ValueNotifier<int> selectedTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activitiesTabs = [
      l10n.tr('الدعم المادي', 'Financial'),
      l10n.tr('مساهمات', 'Contributions'),
      l10n.tr('أدوية', 'Medicines'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ValueListenableBuilder<int>(
        valueListenable: selectedTab,
        builder: (context, selected, _) {
          return Row(
            children: List.generate(
              activitiesTabs.length,
              (index) => Expanded(
                child: GestureDetector(
                  onTap: () => selectedTab.value = index,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: EdgeInsetsDirectional.only(
                      end: index == activitiesTabs.length - 1 ? 0 : 8,
                    ),
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: selected == index
                          ? AppColors.primary(context)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        activitiesTabs[index],
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected == index
                              ? Colors.white
                              : AppColors.textSecondary(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
