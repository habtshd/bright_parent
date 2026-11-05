import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../main_shell.dart';
import '../auth/parent_login_view.dart';

class ParentSlideshowView extends StatefulWidget {
  const ParentSlideshowView({super.key});

  @override
  State<ParentSlideshowView> createState() => _ParentSlideshowViewState();
}

class _ParentSlideshowViewState extends State<ParentSlideshowView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_SlideContent> _slides = const [
    _SlideContent(
      icon: Icons.wb_sunny_rounded,
      badgeText: 'Brightside Foundation',
      title: 'Helping Your Children Grow',
      description:
          'At Brightside, we dedicate ourselves to nurturing each child’s unique abilities. Our specialized clinical care empowers developmental growth, confidence, and independence.',
      highlight: 'Every small achievement is a milestone worth celebrating.',
    ),
    _SlideContent(
      icon: Icons.auto_awesome_rounded,
      badgeText: 'Four Therapy Domains',
      title: 'Comprehensive & Tailored Therapy',
      description:
          'We integrate Speech, Behavioral, Academic, and Maintenance therapy to support communication, sensory balance, motor coordination, and school readiness.',
      highlight: 'Speech • Behavioral • Academic • Maintenance',
    ),
    _SlideContent(
      icon: Icons.verified_rounded,
      badgeText: 'Parent Companion',
      title: 'Real-Time Milestones & Direct Notes',
      description:
          'Follow your child’s therapy journey directly on your phone. See completed milestones, upcoming goals, and personalized clinical feedback from therapists.',
      highlight: 'Stay closely connected with your child’s progress.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showLanguageSelector(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    AppLanguage selectedLang = appState.language;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
        final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
        final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
        final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Material(
              color: surfaceCol,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: borderCol,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Choose Your Language\nቋንቋዎን ይምረጡ',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Select the language you want to experience Brightside with.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Language Option: English
                    _buildLanguageCard(
                      title: 'English',
                      subtitle: 'Continue in English',
                      badge: 'EN',
                      isSelected: selectedLang == AppLanguage.english,
                      surfaceCol: surfaceCol,
                      borderCol: borderCol,
                      textPrim: textPrim,
                      textMuted: textMuted,
                      onTap: () {
                        setModalState(() {
                          selectedLang = AppLanguage.english;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    // Language Option: Amharic
                    _buildLanguageCard(
                      title: 'አማርኛ (Amharic)',
                      subtitle: 'በአማርኛ ቋንቋ ይቀጥሉ',
                      badge: 'አማ',
                      isSelected: selectedLang == AppLanguage.amharic,
                      surfaceCol: surfaceCol,
                      borderCol: borderCol,
                      textPrim: textPrim,
                      textMuted: textMuted,
                      onTap: () {
                        setModalState(() {
                          selectedLang = AppLanguage.amharic;
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          appState.setLanguage(selectedLang);
                          Navigator.pop(ctx);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => appState.isAuthenticated
                                  ? const MainShell()
                                  : const ParentLoginView(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          selectedLang == AppLanguage.amharic
                              ? 'አረጋግጥ እና መተግበሪያውን ክፈት'
                              : 'Confirm & Open App',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLanguageCard({
    required String title,
    required String subtitle,
    required String badge,
    required bool isSelected,
    required Color surfaceCol,
    required Color borderCol,
    required Color textPrim,
    required Color textMuted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accent.withValues(alpha: 0.12)
              : surfaceCol,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.accent : borderCol,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.accent
                    : borderCol.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  badge,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.black : textPrim,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textPrim,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.accent, size: 22)
            else
              Icon(Icons.radio_button_unchecked, color: textMuted, size: 22),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Skip Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 24,
                          height: 24,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 20),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Brightside',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => _showLanguageSelector(context),
                    child: Text(
                      'Skip',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Carousel Slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (idx) {
                  setState(() {
                    _currentPage = idx;
                  });
                },
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Hero Icon Card
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.accent.withValues(alpha: 0.4),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Icon(slide.icon, size: 48, color: AppColors.accentDark),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Badge Pill
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: borderCol, width: 1),
                              ),
                              child: Text(
                                slide.badgeText,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accentDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Title
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: textPrim,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Description
                            Text(
                              slide.description,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w400,
                                color: textMuted,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Highlight pill
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: surfaceCol,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: borderCol, width: 1),
                              ),
                              child: Text(
                                slide.highlight,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textPrim,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Navigation & Controls
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  // Page Dots Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (idx) {
                      final isActive = idx == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: isActive ? 24 : 8,
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.accent : borderCol,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // Get Started / Next Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentPage < _slides.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          _showLanguageSelector(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentPage == _slides.length - 1 ? 'Get Started' : 'Next',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.black, size: 20),
                        ],
                      ),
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

class _SlideContent {
  final IconData icon;
  final String badgeText;
  final String title;
  final String description;
  final String highlight;

  const _SlideContent({
    required this.icon,
    required this.badgeText,
    required this.title,
    required this.description,
    required this.highlight,
  });
}
