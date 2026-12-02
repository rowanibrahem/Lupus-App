import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/features/religion/presentation/view_models/religion_view_model.dart';

/// Global in-app overlay host rendered in MaterialApp.builder.
/// Shows:
/// 1) The animated Popup Adhkar banner at the top when triggered.
/// 2) The draggable Floating Tasbih widget when enabled by the user.
class ReligionOverlayHost extends StatefulWidget {
  final Widget child;

  const ReligionOverlayHost({
    super.key,
    required this.child,
  });

  @override
  State<ReligionOverlayHost> createState() => _ReligionOverlayHostState();
}

class _ReligionOverlayHostState extends State<ReligionOverlayHost> {
  Offset _tasbihOffset = const Offset(18, 220);
  Timer? _autoDismissTimer;
  String? _lastPopupKey;

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }

  void _scheduleAutoDismiss(String key) {
    if (_lastPopupKey == key) return;
    _lastPopupKey = key;
    _autoDismissTimer?.cancel();
    _autoDismissTimer = Timer(const Duration(seconds: 7), () {
      ReligionViewModel.instance.dismissActivePopup();
      _lastPopupKey = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = ReligionViewModel.instance;
    final size = MediaQuery.sizeOf(context);

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final activePopup = vm.activePopupDhikr;
        if (activePopup != null) {
          _scheduleAutoDismiss(activePopup.ar);
        } else {
          _lastPopupKey = null;
        }

        return Stack(
          children: [
            widget.child,

            // 1. Floating Popup Adhkar Banner (Top)
            if (activePopup != null)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 10,
                left: 14,
                right: 14,
                child: Material(
                  color: Colors.transparent,
                  child: Opacity(
                    opacity: vm.popupOpacity,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      decoration: BoxDecoration(
                        color: vm.popupColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.32),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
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
                                  context.l10n.isArabic
                                      ? 'أذكار على الشاشة'
                                      : 'Remembrance',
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
                                  context.l10n
                                      .repeatTimesLabel(activePopup.repeat),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () {
                                  Clipboard.setData(
                                    ClipboardData(text: activePopup.ar),
                                  );
                                },
                                child: const Icon(
                                  Icons.copy_rounded,
                                  color: Colors.white70,
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: vm.dismissActivePopup,
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            activePopup.ar,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TweenAnimationBuilder<double>(
                            key: ValueKey(activePopup.ar),
                            tween: Tween(begin: 1.0, end: 0.0),
                            duration: const Duration(seconds: 7),
                            builder: (_, value, __) => ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 3.5,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                color: const Color(0xFF93C5FD),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // 2. Draggable Floating Electronic Tasbih Widget
            if (vm.floatingTasbihEnabled)
              Positioned(
                left: _tasbihOffset.dx.clamp(8.0, (size.width - 82).clamp(8.0, 2000)),
                top: _tasbihOffset.dy.clamp(60.0, (size.height - 130).clamp(60.0, 2000)),
                child: GestureDetector(
                  onPanUpdate: (details) {
                    setState(() {
                      _tasbihOffset += details.delta;
                    });
                  },
                  onTap: vm.incrementTasbih,
                  onLongPress: vm.resetCurrentTasbih,
                  child: Material(
                    color: Colors.transparent,
                    child: Opacity(
                      opacity: vm.tasbihOpacity,
                      child: Transform.scale(
                        scale: vm.tasbihScale.clamp(0.8, 1.15),
                        child: Container(
                          width: 68,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: vm.tasbihColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1F242A),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${vm.currentTasbihCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.white,
                                      Color(0xFFCBD5E1),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
