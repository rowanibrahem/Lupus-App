import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/religion/presentation/view_models/religion_view_model.dart';

void showPopupAdhkarSettingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _PopupAdhkarSettingsSheet(),
  );
}

class _PopupAdhkarSettingsSheet extends StatelessWidget {
  const _PopupAdhkarSettingsSheet();

  static const List<Color> _bannerColors = [
    Color(0xFF0E2346), // Royal Navy
    Color(0xFF14532D), // Emerald
    Color(0xFF1F242A), // Charcoal
    Color(0xFF4C1420), // Deep Burgundy
    Color(0xFF3B1D60), // Royal Purple
    Color(0xFF0F3D4C), // Deep Teal
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final vm = ReligionViewModel.instance;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.55,
      maxChildSize: 0.94,
      builder: (_, scrollController) {
        return ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            final opacityPct = (vm.popupOpacity * 100).round();
            final intervals = [
              (sec: 30, label: l10n.every30Sec),
              (sec: 120, label: l10n.every2Min),
              (sec: 300, label: l10n.every5Min),
              (sec: 900, label: l10n.every15Min),
            ];

            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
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

                  // Title Row
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(Icons.layers_rounded, color: primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.popupAdhkarTitle,
                              style: Styles.text16BlackW700(context),
                            ),
                            Text(
                              l10n.popupAdhkarSubtitle,
                              style: Styles.text11GrayW500(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Master Toggle
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: vm.popupAdhkarEnabled
                            ? primary
                            : AppColors.subtleBorder(context),
                      ),
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.enablePopupAdhkar,
                        style: Styles.text14BlackW700(context),
                      ),
                      subtitle: Text(
                        vm.popupAdhkarEnabled
                            ? l10n.serviceRunningLabel
                            : l10n.servicePausedLabel,
                        style: Styles.text11GrayW500(context).copyWith(
                          color: vm.popupAdhkarEnabled
                              ? AppColors.successText(context)
                              : AppColors.textSecondary(context),
                        ),
                      ),
                      activeThumbColor: primary,
                      value: vm.popupAdhkarEnabled,
                      onChanged: vm.setPopupAdhkarEnabled,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Live Preview (Inspired by Screenshot 1 & 3)
                  Text(
                    l10n.livePreviewLabel,
                    style: Styles.text12BlackW700(context),
                  ),
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: vm.popupOpacity,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      decoration: BoxDecoration(
                        color: vm.popupColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: vm.popupColor.withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.nights_stay_rounded,
                                color: Color(0xFF93C5FD),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.isArabic
                                      ? 'أذكار المسلم • ذكر اليوم'
                                      : 'Daily Remembrance',
                                  style: const TextStyle(
                                    color: Color(0xFFBFDBFE),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  l10n.repeatTimesLabel(3),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.close_rounded,
                                color: Colors.white70,
                                size: 17,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: 0.6,
                              minHeight: 3.5,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              color: const Color(0xFF93C5FD),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Color Picker
                  Text(
                    l10n.popupColorLabel,
                    style: Styles.text12BlackW700(context),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _bannerColors.map((c) {
                      final selected =
                          c.toARGB32() == vm.popupColor.toARGB32();
                      return GestureDetector(
                        onTap: () => vm.setPopupColor(c),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? AppColors.warningColor
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: selected
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  // Opacity Slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.tasbihOpacityLabel,
                        style: Styles.text12BlackW700(context),
                      ),
                      Text(
                        '$opacityPct%',
                        style: Styles.text11PrimaryW600(context),
                      ),
                    ],
                  ),
                  Slider(
                    value: vm.popupOpacity,
                    min: 0.4,
                    max: 1.0,
                    activeColor: primary,
                    onChanged: vm.setPopupOpacity,
                  ),

                  const SizedBox(height: 10),

                  // Interval Picker
                  Text(
                    l10n.popupIntervalLabel,
                    style: Styles.text12BlackW700(context),
                  ),
                  const SizedBox(height: 8),
                  ...intervals.map((item) {
                    final selected = vm.popupIntervalSeconds == item.sec;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => vm.setPopupIntervalSeconds(item.sec),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? primary.withValues(alpha: 0.12)
                                : AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? primary
                                  : AppColors.subtleBorder(context),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                                color: selected
                                    ? primary
                                    : AppColors.textSecondary(context),
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: Styles.text12BlackW700(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 10),

                  // Test Popup Now Button
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        vm.showPopupNow();
                      },
                      icon: const Icon(Icons.visibility_rounded, size: 18),
                      label: Text(l10n.testPopupNowBtn),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
