import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/localization/language_cubit.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/auth/presentation/views/users_view.dart';

class OnboardingBody extends StatefulWidget {
  const OnboardingBody({super.key});

  @override
  State<OnboardingBody> createState() => _OnboardingBodyState();
}

class _OnboardingBodyState extends State<OnboardingBody>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _floatController;

  int _currentIndex = 0;
  double _pageOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController()
      ..addListener(() {
        if (_pageController.hasClients) {
          setState(() {
            _pageOffset = _pageController.page ?? _currentIndex.toDouble();
          });
        }
      });

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  List<_OnboardingSlideData> _buildSlides(AppLocalizations l10n) {
    return [
      _OnboardingSlideData(
        image: AssetImages.onboard1,
        badge: l10n.onboardingBadge1,
        badgeIcon: Icons.favorite_rounded,
        title: l10n.onboardingTitle1,
        subtitle: l10n.onboardingSubtitle1,
        primaryAccent: const Color(0xFF6518C8),
        secondaryAccent: const Color(0xFFD946EF),
        lightTint: const Color(0xFFF5EEFF),
        darkTint: const Color(0xFF1F163B),
      ),
      _OnboardingSlideData(
        image: AssetImages.onboard2,
        badge: l10n.onboardingBadge2,
        badgeIcon: Icons.auto_graph_rounded,
        title: l10n.onboardingTitle2,
        subtitle: l10n.onboardingSubtitle2,
        primaryAccent: const Color(0xFF7C3AED),
        secondaryAccent: const Color(0xFF06B5D2),
        lightTint: const Color(0xFFEDF9FC),
        darkTint: const Color(0xFF10253A),
      ),
      _OnboardingSlideData(
        image: AssetImages.onboard3,
        badge: l10n.onboardingBadge3,
        badgeIcon: Icons.notifications_active_rounded,
        title: l10n.onboardingTitle3,
        subtitle: l10n.onboardingSubtitle3,
        primaryAccent: const Color(0xFF6518C8),
        secondaryAccent: const Color(0xFF10B981),
        lightTint: const Color(0xFFECFDF5),
        darkTint: const Color(0xFF102A2C),
      ),
    ];
  }

  void _goToUsers() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const UsersView(),
        transitionDuration: const Duration(milliseconds: 420),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
      ),
    );
  }

  void _nextPage(int total) {
    if (_currentIndex < total - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeOutCubic,
      );
    } else {
      _goToUsers();
    }
  }

  void _previousPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final slides = _buildSlides(l10n);
    final activeSlide = slides[_currentIndex];
    final isLastPage = _currentIndex == slides.length - 1;

    final baseBg = isDark ? AppColors.navyBlue : Colors.white;
    final topTint = isDark ? activeSlide.darkTint : activeSlide.lightTint;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topTint, baseBg, baseBg],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Decorative ambient gradient orbs
          _AmbientBackgroundOrbs(
            primary: activeSlide.primaryAccent,
            secondary: activeSlide.secondaryAccent,
            isDark: isDark,
            pageOffset: _pageOffset,
          ),

          SafeArea(
            child: Column(
              children: [
                // Top bar: Language chip & Skip pill
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _LanguageChip(
                        isDark: isDark,
                        accent: activeSlide.primaryAccent,
                      ),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 250),
                        opacity: isLastPage ? 0.0 : 1.0,
                        child: IgnorePointer(
                          ignoring: isLastPage,
                          child: _SkipPillButton(
                            label: l10n.onboardingSkip,
                            isDark: isDark,
                            accent: activeSlide.primaryAccent,
                            onTap: _goToUsers,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Main PageView
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: slides.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final slide = slides[index];
                      final delta = (index - _pageOffset).clamp(-1.0, 1.0);
                      return _OnboardingSlidePage(
                        slide: slide,
                        delta: delta,
                        floatAnimation: _floatController,
                        isDark: isDark,
                      );
                    },
                  ),
                ),

                // Bottom controls: Animated dots + vibrant CTA bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Interactive pill indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(slides.length, (index) {
                          final isActive = index == _currentIndex;
                          return GestureDetector(
                            onTap: () {
                              _pageController.animateToPage(
                                index,
                                duration: const Duration(milliseconds: 420),
                                curve: Curves.easeOutCubic,
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              height: 9,
                              width: isActive ? 32 : 9,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                gradient: isActive
                                    ? LinearGradient(
                                        colors: [
                                          activeSlide.primaryAccent,
                                          activeSlide.secondaryAccent,
                                        ],
                                      )
                                    : null,
                                color: isActive
                                    ? null
                                    : (isDark
                                        ? AppColors.graySoft
                                            .withValues(alpha: 0.35)
                                        : activeSlide.primaryAccent
                                            .withValues(alpha: 0.2)),
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 24),

                      // Navigation Row (Optional Back button + Vibrant CTA button)
                      Row(
                        children: [
                          AnimatedSize(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            child: _currentIndex > 0
                                ? Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      end: 12,
                                    ),
                                    child: _BackIconButton(
                                      isDark: isDark,
                                      accent: activeSlide.primaryAccent,
                                      isRtl: isRtl,
                                      onTap: _previousPage,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          Expanded(
                            child: _VibrantCtaButton(
                              label: isLastPage
                                  ? l10n.onboardingGetStarted
                                  : l10n.onboardingNext,
                              primaryAccent: activeSlide.primaryAccent,
                              secondaryAccent: activeSlide.secondaryAccent,
                              isLastPage: isLastPage,
                              isRtl: isRtl,
                              onTap: () => _nextPage(slides.length),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlideData {
  final String image;
  final String badge;
  final IconData badgeIcon;
  final String title;
  final String subtitle;
  final Color primaryAccent;
  final Color secondaryAccent;
  final Color lightTint;
  final Color darkTint;

  const _OnboardingSlideData({
    required this.image,
    required this.badge,
    required this.badgeIcon,
    required this.title,
    required this.subtitle,
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.lightTint,
    required this.darkTint,
  });
}

class _AmbientBackgroundOrbs extends StatelessWidget {
  final Color primary;
  final Color secondary;
  final bool isDark;
  final double pageOffset;

  const _AmbientBackgroundOrbs({
    required this.primary,
    required this.secondary,
    required this.isDark,
    required this.pageOffset,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final shift = math.sin(pageOffset * math.pi * 0.7) * 28;

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -70 + shift * 0.4,
            right: -60 - shift,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 550),
              width: size.width * 0.65,
              height: size.width * 0.65,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    secondary.withValues(alpha: isDark ? 0.28 : 0.22),
                    secondary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: size.height * 0.24 - shift * 0.5,
            left: -80 + shift,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 550),
              width: size.width * 0.6,
              height: size.width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primary.withValues(alpha: isDark ? 0.26 : 0.16),
                    primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlidePage extends StatelessWidget {
  final _OnboardingSlideData slide;
  final double delta;
  final Animation<double> floatAnimation;
  final bool isDark;

  const _OnboardingSlidePage({
    required this.slide,
    required this.delta,
    required this.floatAnimation,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroSize = (screenHeight * 0.37).clamp(220.0, 320.0);
    final scale = (1.0 - (delta.abs() * 0.09)).clamp(0.88, 1.0);
    final opacity = (1.0 - (delta.abs() * 0.45)).clamp(0.35, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Floating Hero Illustration Card
                  AnimatedBuilder(
                    animation: floatAnimation,
                    builder: (context, child) {
                      final bob = math.sin(floatAnimation.value * math.pi) * 8;
                      return Transform.translate(
                        offset: Offset(delta * 26, -bob),
                        child: Transform.scale(
                          scale: scale,
                          child: Opacity(opacity: opacity, child: child),
                        ),
                      );
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        // Soft glowing halo behind card
                        Container(
                          width: heroSize * 0.92,
                          height: heroSize * 0.92,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(42),
                            boxShadow: [
                              BoxShadow(
                                color: slide.primaryAccent.withValues(
                                  alpha: isDark ? 0.35 : 0.22,
                                ),
                                blurRadius: 42,
                                spreadRadius: 2,
                                offset: const Offset(0, 18),
                              ),
                              BoxShadow(
                                color: slide.secondaryAccent.withValues(
                                  alpha: isDark ? 0.22 : 0.14,
                                ),
                                blurRadius: 28,
                                offset: const Offset(0, -6),
                              ),
                            ],
                          ),
                        ),

                        // Framed Illustration
                        Container(
                          width: heroSize,
                          height: heroSize,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(36),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                slide.primaryAccent.withValues(
                                  alpha: isDark ? 0.55 : 0.28,
                                ),
                                slide.secondaryAccent.withValues(
                                  alpha: isDark ? 0.55 : 0.28,
                                ),
                              ],
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(31),
                            child: Image.asset(
                              slide.image,
                              fit: BoxFit.cover,
                              width: heroSize,
                              height: heroSize,
                            ),
                          ),
                        ),

                        // Floating topic badge pill
                        Positioned(
                          bottom: -16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.deepBlue : Colors.white,
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(
                                color: slide.primaryAccent.withValues(
                                  alpha: isDark ? 0.45 : 0.18,
                                ),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: slide.primaryAccent.withValues(
                                    alpha: isDark ? 0.3 : 0.14,
                                  ),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        slide.primaryAccent,
                                        slide.secondaryAccent,
                                      ],
                                    ),
                                  ),
                                  child: Icon(
                                    slide.badgeIcon,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  slide.badge,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.whiteSoft
                                        : slide.primaryAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 44),

                  // Title
                  Transform.translate(
                    offset: Offset(delta * 40, 0),
                    child: Opacity(
                      opacity: opacity,
                      child: Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                          color: AppColors.textHeading(context),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Subtitle
                  Transform.translate(
                    offset: Offset(delta * 56, 0),
                    child: Opacity(
                      opacity: opacity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            height: 1.65,
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final bool isDark;
  final Color accent;

  const _LanguageChip({
    required this.isDark,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, Locale>(
      builder: (context, locale) {
        final isArabic = locale.languageCode == 'ar';
        return InkWell(
          onTap: () => context.read<LanguageCubit>().toggleLanguage(),
          borderRadius: BorderRadius.circular(100),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.deepBlue.withValues(alpha: 0.75)
                  : Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.35 : 0.16),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.language_rounded,
                  size: 16,
                  color: isDark ? AppColors.purple : accent,
                ),
                const SizedBox(width: 6),
                Text(
                  isArabic ? 'EN' : 'عربي',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHeading(context),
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

class _SkipPillButton extends StatelessWidget {
  final String label;
  final bool isDark;
  final Color accent;
  final VoidCallback onTap;

  const _SkipPillButton({
    required this.label,
    required this.isDark,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.deepBlue.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.35 : 0.16),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.whiteSoft : accent,
          ),
        ),
      ),
    );
  }
}

class _BackIconButton extends StatelessWidget {
  final bool isDark;
  final Color accent;
  final bool isRtl;
  final VoidCallback onTap;

  const _BackIconButton({
    required this.isDark,
    required this.accent,
    required this.isRtl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          color: isDark ? AppColors.deepBlue : AppColors.whiteSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.35 : 0.2),
            width: 1.3,
          ),
        ),
        child: Icon(
          isRtl
              ? Icons.arrow_forward_ios_rounded
              : Icons.arrow_back_ios_new_rounded,
          size: 20,
          color: isDark ? AppColors.whiteSoft : accent,
        ),
      ),
    );
  }
}

class _VibrantCtaButton extends StatefulWidget {
  final String label;
  final Color primaryAccent;
  final Color secondaryAccent;
  final bool isLastPage;
  final bool isRtl;
  final VoidCallback onTap;

  const _VibrantCtaButton({
    required this.label,
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.isLastPage,
    required this.isRtl,
    required this.onTap,
  });

  @override
  State<_VibrantCtaButton> createState() => _VibrantCtaButtonState();
}

class _VibrantCtaButtonState extends State<_VibrantCtaButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                widget.primaryAccent,
                widget.secondaryAccent,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: widget.primaryAccent.withValues(alpha: 0.36),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: Row(
                key: ValueKey(widget.label),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    widget.isLastPage
                        ? Icons.auto_awesome_rounded
                        : (widget.isRtl
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded),
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
