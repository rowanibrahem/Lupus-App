import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/on_boarding/presentation/views/onboarding_view.dart';

class SplashBody extends StatefulWidget {
  const SplashBody({super.key});

  @override
  State<SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<SplashBody> with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _ambientController;
  late final AnimationController _progressController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _bottomOpacity;

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2850),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.38, 0.82, curve: Curves.easeOut),
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.38, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _bottomOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
      ),
    );

    _entranceController.forward();
    _progressController.forward();

    _navigationTimer = Timer(const Duration(milliseconds: 3050), _goToNext);
  }

  void _goToNext() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (_, __, ___) => const OnBoardingView(),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entranceController.dispose();
    _ambientController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final loc = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);

    final bgColors = isDark
        ? const [
            Color(0xFF0A1020),
            Color(0xFF131B36),
            Color(0xFF1F163E),
          ]
        : const [
            Color(0xFFF6F1FF),
            Color(0xFFFFFFFF),
            Color(0xFFEEE6FF),
          ];

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgColors,
          stops: const [0.0, 0.52, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Soft ambient floating glow orbs
          AnimatedBuilder(
            animation: _ambientController,
            builder: (context, _) {
              final wave = math.sin(_ambientController.value * 2 * math.pi);
              return Stack(
                children: [
                  Positioned(
                    top: -size.width * 0.22 + (wave * 10),
                    right: -size.width * 0.18,
                    child: _AmbientGlowOrb(
                      diameter: size.width * 0.78,
                      color: isDark
                          ? AppColors.purple.withValues(alpha: 0.22)
                          : AppColors.primaryColor.withValues(alpha: 0.12),
                    ),
                  ),
                  Positioned(
                    bottom: -size.width * 0.25 - (wave * 12),
                    left: -size.width * 0.2,
                    child: _AmbientGlowOrb(
                      diameter: size.width * 0.85,
                      color: isDark
                          ? const Color(0xFFD946EF).withValues(alpha: 0.14)
                          : const Color(0xFFC084FC).withValues(alpha: 0.16),
                    ),
                  ),
                ],
              );
            },
          ),

          // Subtle architectural ring arcs
          Positioned.fill(
            child: CustomPaint(
              painter: _SplashRingsPainter(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : AppColors.primaryColor.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Main foreground content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                children: [
                  const Spacer(flex: 3),

                  // Hero Logo with breathing pulse aura
                  FadeTransition(
                    opacity: _logoOpacity,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: SizedBox(
                        width: 240,
                        height: 240,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Expanding calming pulse rings
                            AnimatedBuilder(
                              animation: _ambientController,
                              builder: (context, _) {
                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    _PulseRing(
                                      progress: _ambientController.value,
                                      maxSize: 236,
                                      minSize: 158,
                                      color: isDark
                                          ? AppColors.purple
                                          : AppColors.primaryColor,
                                    ),
                                    _PulseRing(
                                      progress:
                                          (_ambientController.value + 0.5) %
                                              1.0,
                                      maxSize: 236,
                                      minSize: 158,
                                      color: isDark
                                          ? const Color(0xFFD946EF)
                                          : AppColors.bgColor,
                                    ),
                                  ],
                                );
                              },
                            ),

                            // Elevated modern squircle emblem
                            Container(
                              width: 172,
                              height: 172,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(42),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.purple.withValues(alpha: 0.45)
                                      : AppColors.primaryColor
                                          .withValues(alpha: 0.14),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isDark
                                            ? AppColors.purple
                                            : AppColors.primaryColor)
                                        .withValues(alpha: isDark ? 0.32 : 0.18),
                                    blurRadius: 38,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 14),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                        alpha: isDark ? 0.25 : 0.04),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                AssetImages.logo,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Staggered tagline pill + supportive subtitle
                  FadeTransition(
                    opacity: _textOpacity,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.purple.withValues(alpha: 0.18)
                                  : AppColors.primaryColor
                                      .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.purple.withValues(alpha: 0.35)
                                    : AppColors.primaryColor
                                        .withValues(alpha: 0.16),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.favorite_rounded,
                                  size: 14,
                                  color: isDark
                                      ? const Color(0xFFD8B4FE)
                                      : AppColors.primaryColor,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  loc.tr(
                                    'رعاية متكاملة في كل خطوة',
                                    'Complete Care, Every Step',
                                  ),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? const Color(0xFFE9D5FF)
                                        : AppColors.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            loc.tr(
                              'رفيقك الذكي لمتابعة صحتك والدعم اليومي',
                              'Your smart companion for daily health & support',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14.5,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppColors.graySoft
                                  : AppColors.textColor.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Sleek animated progress bar & caption
                  FadeTransition(
                    opacity: _bottomOpacity,
                    child: Column(
                      children: [
                        SizedBox(
                          width: 156,
                          height: 5,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: Stack(
                              children: [
                                Container(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.1)
                                      : AppColors.primaryColor
                                          .withValues(alpha: 0.12),
                                ),
                                AnimatedBuilder(
                                  animation: _progressController,
                                  builder: (context, _) {
                                    final progress = Curves.easeInOutCubic
                                        .transform(_progressController.value);
                                    return FractionallySizedBox(
                                      widthFactor: progress.clamp(0.06, 1.0),
                                      alignment: AlignmentDirectional.centerStart,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppColors.primaryColor,
                                              AppColors.purple,
                                              Color(0xFFD946EF),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          loc.tr(
                            'جاري تجهيز تجربتك...',
                            'Preparing your experience...',
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.graySoft.withValues(alpha: 0.75)
                                : AppColors.secondaryColor
                                    .withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientGlowOrb extends StatelessWidget {
  const _AmbientGlowOrb({
    required this.diameter,
    required this.color,
  });

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseRing extends StatelessWidget {
  const _PulseRing({
    required this.progress,
    required this.minSize,
    required this.maxSize,
    required this.color,
  });

  final double progress;
  final double minSize;
  final double maxSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final eased = Curves.easeOut.transform(progress);
    final currentSize = minSize + (maxSize - minSize) * eased;
    final opacity = (1.0 - eased) * 0.28;

    return IgnorePointer(
      child: Container(
        width: currentSize,
        height: currentSize,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(42 + (eased * 26)),
          border: Border.all(
            color: color.withValues(alpha: opacity),
            width: 1.6,
          ),
        ),
      ),
    );
  }
}

class _SplashRingsPainter extends CustomPainter {
  const _SplashRingsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final center = Offset(size.width * 0.5, size.height * 0.44);
    canvas.drawCircle(center, size.width * 0.42, paint);
    canvas.drawCircle(center, size.width * 0.64, paint);
  }

  @override
  bool shouldRepaint(covariant _SplashRingsPainter oldDelegate) =>
      oldDelegate.color != color;
}
