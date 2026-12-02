import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/religion/presentation/view_models/religion_view_model.dart';

class FloatingTasbihView extends StatelessWidget {
  const FloatingTasbihView({super.key});

  static const List<Color> _palette = [
    Color(0xFF991B1B),
    Color(0xFF6B4E71),
    Color(0xFF1E293B),
    Color(0xFF2E6B4E),
    Color(0xFF65A30D),
    Color(0xFF2DD4BF),
    Color(0xFF38BDF8),
    Color(0xFF475569),
    Color(0xFF6518C8),
    Color(0xFFD97706),
    Color(0xFFA1785B),
    Color(0xFFE17C8C),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = ReligionViewModel.instance;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: l10n.floatingTasbihTitle),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final phrase = vm.currentTasbihPhrase;
          final countStr = vm.currentTasbihCount.toString().padLeft(4, '0');

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.chooseTasbihLabel,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 10),

                    // Dhikr Selector Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.subtleBorder(context),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.22 : 0.05,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            isAr ? phrase.ar : phrase.en,
                            textAlign: TextAlign.center,
                            style: Styles.text16BlackW700(context).copyWith(
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: vm.previousTasbihPhrase,
                                icon: Icon(
                                  Icons.chevron_left_rounded,
                                  color: primary,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                '${vm.currentTasbihCount}',
                                style: Styles.text20BlackW700(context).copyWith(
                                  color: primary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              IconButton(
                                onPressed: vm.nextTasbihPhrase,
                                icon: Icon(
                                  Icons.chevron_right_rounded,
                                  color: primary,
                                  size: 28,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.sync_rounded,
                          size: 15,
                          color: AppColors.textSecondary(context),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n.tasbihSyncedNote,
                            style: Styles.text11GrayW500(context),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Floating Overlay Switch Card
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lavenderCard(context),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: vm.floatingTasbihEnabled
                              ? primary
                              : AppColors.subtleBorder(context),
                        ),
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.enableFloatingTasbih,
                          style: Styles.text12BlackW700(context),
                        ),
                        subtitle: Text(
                          l10n.totalTasbihLabel(vm.totalTasbihCount),
                          style: Styles.text11GrayW500(context),
                        ),
                        activeThumbColor: primary,
                        value: vm.floatingTasbihEnabled,
                        onChanged: vm.setFloatingTasbihEnabled,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Digital Electronic Tally Counter (Inspired by Screenshot 2)
                    Center(
                      child: Opacity(
                        opacity: vm.tasbihOpacity,
                        child: Transform.scale(
                          scale: vm.tasbihScale,
                          child: Container(
                            width: 215,
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  vm.tasbihColor,
                                  Color.lerp(vm.tasbihColor, Colors.black, 0.22)!,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(42),
                              boxShadow: [
                                BoxShadow(
                                  color: vm.tasbihColor.withValues(alpha: 0.35),
                                  blurRadius: 22,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Digital LCD Screen
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1F242A),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.black.withValues(alpha: 0.5),
                                      width: 2,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    countStr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 4,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                // Controls Row: Phrase Switch + Main Count Button + Reset
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _SmallMetalBtn(
                                      icon: Icons.menu_rounded,
                                      onTap: vm.nextTasbihPhrase,
                                    ),
                                    GestureDetector(
                                      onTap: vm.incrementTasbih,
                                      child: Container(
                                        width: 76,
                                        height: 76,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const RadialGradient(
                                            colors: [
                                              Color(0xFFFFFFFF),
                                              Color(0xFFC5CDD8),
                                              Color(0xFF94A3B8),
                                            ],
                                          ),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.7),
                                            width: 3,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.3),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    _SmallMetalBtn(
                                      icon: Icons.refresh_rounded,
                                      onTap: vm.resetCurrentTasbih,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Color Picker Grid
                    Text(
                      l10n.tasbihColorLabel,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _palette.map((c) {
                        final selected = c.toARGB32() == vm.tasbihColor.toARGB32();
                        return GestureDetector(
                          onTap: () => vm.setTasbihColor(c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: c,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? AppColors.textPrimary(context)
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

                    const SizedBox(height: 18),

                    // Size Slider
                    Row(
                      children: [
                        SizedBox(
                          width: 72,
                          child: Text(
                            l10n.tasbihSizeLabel,
                            style: Styles.text12BlackW700(context),
                          ),
                        ),
                        Expanded(
                          child: Slider(
                            value: vm.tasbihScale,
                            min: 0.75,
                            max: 1.25,
                            activeColor: primary,
                            onChanged: vm.setTasbihScale,
                          ),
                        ),
                      ],
                    ),

                    // Opacity Slider
                    Row(
                      children: [
                        SizedBox(
                          width: 72,
                          child: Text(
                            l10n.tasbihOpacityLabel,
                            style: Styles.text12BlackW700(context),
                          ),
                        ),
                        Expanded(
                          child: Slider(
                            value: vm.tasbihOpacity,
                            min: 0.45,
                            max: 1.0,
                            activeColor: primary,
                            onChanged: vm.setTasbihOpacity,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SmallMetalBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SmallMetalBtn({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF94A3B8).withValues(alpha: 0.85),
          border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
        ),
        child: Icon(icon, color: Colors.white, size: 19),
      ),
    );
  }
}
