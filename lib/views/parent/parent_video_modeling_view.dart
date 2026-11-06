import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../../widgets/clinical_video_player.dart';

class ParentVideoModelingView extends StatefulWidget {
  const ParentVideoModelingView({super.key});

  @override
  State<ParentVideoModelingView> createState() => _ParentVideoModelingViewState();
}

class _ParentVideoModelingViewState extends State<ParentVideoModelingView> {
  String _selectedCategory = 'All';
  final List<String> _categories = const [
    'All',
    'Speech',
    'Daily routines',
    'Occupational',
  ];

  final List<Map<String, dynamic>> _guides = const [
    {
      'id': 'guide_1',
      'title': 'PECS Picture Exchange Routine',
      'titleAmharic': 'የምስል ልውውጥ ጥያቄ ልምምድ',
      'category': 'Speech',
      'discipline': 'Speech & language',
      'actionType': 'Watch the guide',
      'duration': '4:15',
      'hasVideo': true,
      'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      'isFeatured': true,
      'source': 'Care team',
      'accentColor': Color(0xFF1B382B),
      'icon': Icons.smart_display_outlined,
      'description':
          'Practice requesting with picture cards through a short, guided activity.',
      'therapist': 'Eden B., Clinical Speech Pathologist',
      'steps': [
        'Hold the desired item (e.g. favorite snack or toy) visibly just out of reach.',
        'Prompt your child to pick up the corresponding picture icon card.',
        'Guide your child\'s hand to place the icon firmly into your open palm.',
        'Immediately hand over the item and vocalize: "Water! You asked for water. Great job!"',
      ],
      'pitfalls':
          'Avoid asking "What do you want?" during initial practice; wait for the spontaneous reach.',
    },
    {
      'id': 'guide_2',
      'title': 'Smooth Transition Countdown',
      'titleAmharic': 'የሽግግር ጊዜ መቁጠሪያ ዘዴ',
      'category': 'Daily routines',
      'discipline': 'Daily routines',
      'actionType': 'Read the guide',
      'duration': '2:30',
      'hasVideo': false,
      'isFeatured': false,
      'source': 'Behavioral Team',
      'accentColor': Color(0xFF3D2E22),
      'icon': Icons.access_time_rounded,
      'description':
          'Prevents distress and tantrums when switching away from preferred screen or playtime routines.',
      'steps': [
        'Give a 2-minute verbal heads-up: "Two more minutes with tablet, then dinner time."',
        'At 30 seconds, hold up 5 open fingers at child eye-level: "5, 4, 3, 2, 1, all done!"',
        'Help child press pause or turn off the screen together.',
        'Immediately praise calm cooperation and guide smoothly to the next table or room.',
      ],
      'pitfalls':
          'Do not snatch devices abruptly without warning; consistency builds predictability and calm.',
    },
    {
      'id': 'guide_3',
      'title': 'Calm-Down Corner & Breathing',
      'titleAmharic': 'የመረጋጋት ጥግ እና የትንፋሽ ልምምድ',
      'category': 'Occupational',
      'discipline': 'Occupational therapy',
      'actionType': 'Watch the guide',
      'duration': '3:10',
      'hasVideo': true,
      'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      'isFeatured': false,
      'source': 'OT Specialist',
      'accentColor': Color(0xFF2D2140),
      'icon': Icons.air_rounded,
      'description':
          'Deep proprioceptive calming techniques to help regulate sensory overload and restlessness.',
      'steps': [
        'Seat child comfortably on a soft mat, beanbag, or weighted pillow.',
        'Model the "Blow Out the Candle" deep breath: inhale through nose for 3s, exhale gently through mouth.',
        'Apply firm, steady downward compression on both shoulders (count 1 to 5).',
        'Gently squeeze elbows and wrists with slow, rhythmic pressure for 30 seconds.',
      ],
      'pitfalls':
          'Never use sudden or tickling motions; all touch must be firm, predictable, and reassuring.',
    },
  ];

  void _openGuideDetail(BuildContext context, Map<String, dynamic> guide) {
    final appState = Provider.of<AppState>(context, listen: false);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surface2Col = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final accentCol = isDark ? AppColors.accent : AppColors.lightAccent;
    final accentInkCol = isDark ? AppColors.accentInk : AppColors.lightAccentInk;
    final greenCol = isDark ? AppColors.success : AppColors.lightSuccess;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final guideId = guide['id'] as String;
            final isPracticed = _practicedGuideIds.contains(guideId);
            final isBookmarked = _bookmarkedGuideIds.contains(guideId);
            final steps = (guide['steps'] as List<String>?) ?? [];

            return Container(
              height: MediaQuery.of(context).size.height * 0.88,
              decoration: BoxDecoration(
                color: bgCol,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: borderCol, width: 1),
              ),
              child: Column(
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: borderCol,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header with Close
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            guide['discipline'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: accentCol,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                            color: isBookmarked ? accentCol : textMuted,
                          ),
                          onPressed: () {
                            setState(() {
                              if (isBookmarked) {
                                _bookmarkedGuideIds.remove(guideId);
                              } else {
                                _bookmarkedGuideIds.add(guideId);
                              }
                            });
                            setModalState(() {});
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, color: textMuted),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: borderCol, height: 1),

                  // Scrollable Body
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      children: [
                        // Title
                        Text(
                          guide['title'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textPrim,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          guide['titleAmharic'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: accentCol,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Overview description
                        Text(
                          guide['description'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: textSec,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Video Player Simulation Container
                        Container(
                          height: 180,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              colors: [
                                (guide['accentColor'] as Color),
                                const Color(0xFF101418),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: borderCol),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(double.infinity, 180),
                                painter: _LayeredRectanglesPainter(
                                  strokeColor: Colors.white.withValues(alpha: 0.15),
                                ),
                              ),
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 34,
                                  color: Color(0xFF111418),
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.access_time_rounded,
                                          size: 12, color: Colors.white),
                                      const SizedBox(width: 4),
                                      Text(
                                        guide['duration'] as String,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Clinician note
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: surface2Col,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderCol),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.verified_user_outlined, size: 18, color: accentCol),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CLINICIAN GUIDANCE',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: accentCol,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Provided by ${guide['therapist'] ?? 'Brightside Care Team'}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: textPrim,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Step-by-Step Instructions
                        Text(
                          'Step-by-step practice',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: textPrim,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...steps.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final stepText = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: surface2Col,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: borderCol),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$idx',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: accentCol,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    stepText,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: textPrim,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 12),

                        // Pitfalls to avoid
                        if (guide['pitfalls'] != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF261D1A) : const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark ? const Color(0xFF5C3322) : const Color(0xFFFED7AA),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.info_outline, size: 16, color: Color(0xFFF97316)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    guide['pitfalls'] as String,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: isDark ? const Color(0xFFFDBA74) : const Color(0xFF9A3412),
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Bottom Action: Mark Practiced
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      border: Border(top: BorderSide(color: borderCol)),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPracticed ? greenCol : accentCol,
                          foregroundColor: isPracticed
                              ? (isDark ? const Color(0xFF111418) : Colors.white)
                              : accentInkCol,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            if (isPracticed) {
                              _practicedGuideIds.remove(guideId);
                            } else {
                              _practicedGuideIds.add(guideId);
                            }
                          });
                          setModalState(() {});
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isPracticed ? Icons.check_circle_rounded : Icons.check_rounded,
                            size: 18,
                            color: isPracticed
                                ? (isDark ? const Color(0xFF111418) : Colors.white)
                                : accentInkCol,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isPracticed ? 'Marked as Practiced' : 'Mark as Practiced Today',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isPracticed
                                  ? (isDark ? const Color(0xFF111418) : Colors.white)
                                  : accentInkCol,
                            ),
                          ),
                        ],
                      ),
                    ),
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

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgCol = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surface2Col = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final accentCol = isDark ? AppColors.accent : AppColors.lightAccent;
    final accentInkCol = isDark ? AppColors.accentInk : AppColors.lightAccentInk;

    final filtered = _guides.where((g) {
      if (_selectedCategory == 'All') return true;
      return g['category'] == _selectedCategory;
    }).toList();

    final featured = _guides.firstWhere(
      (g) => g['isFeatured'] == true,
      orElse: () => _guides.first,
    );

    final featuredId = featured['id'] as String;
    final isFeaturedBookmarked = _bookmarkedGuideIds.contains(featuredId);

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── 1. Top App Bar ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                children: [
                  // Back arrow
                  InkWell(
                    onTap: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.arrow_back,
                        size: 22,
                        color: textSec,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Title
                  Expanded(
                    child: Text(
                      'Video guides',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w800,
                        color: textPrim,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),

                  // Bookmark icon
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _bookmarkedGuideIds.isEmpty
                                ? 'No bookmarked guides yet. Tap bookmark on any guide.'
                                : '${_bookmarkedGuideIds.length} guides saved for quick review.',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.bookmark_outline_rounded,
                        size: 21,
                        color: textSec,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),

                  // Theme Toggle
                  InkWell(
                    onTap: () => appState.toggleTheme(),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(
                        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                        size: 21,
                        color: textSec,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── 2. Scrollable Body ─────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                children: [
                  // Overline Tag
                  Text(
                    'BRIGHTSIDE • HOME SUPPORT',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFE4B842),
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Headline: Learn. Practice. Grow together.
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Learn. Practice.\n',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: textPrim,
                            height: 1.15,
                            letterSpacing: -0.6,
                          ),
                        ),
                        TextSpan(
                          text: 'Grow together.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: accentCol,
                            height: 1.15,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Subtitle
                  Text(
                    'Simple video-led activities to support your child\'s learning at home.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: textSec,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── 3. Today's Practice Progress Card ─────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        // Left Check Circle Icon
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: surface2Col,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderCol),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.check_circle_outline_rounded,
                            size: 22,
                            color: accentCol,
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Title & Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Today\'s practice',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: textPrim,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${_practicedGuideIds.length} of ${_guides.length} guides practiced',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Right 0/3 Counter
                        Text(
                          '${_practicedGuideIds.length}/${_guides.length}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: accentCol,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── 4. Featured Guide Section ────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Featured guide',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'Speech & language',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: textSec,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Featured Video Card
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Video Player Graphic
                        InkWell(
                          onTap: () => _openGuideDetail(context, featured),
                          child: Container(
                            height: 190,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF1B382B), Color(0xFF112219)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Layered wireframe rectangles illustration
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _LayeredRectanglesPainter(
                                      strokeColor: Colors.white.withValues(alpha: 0.18),
                                    ),
                                  ),
                                ),

                                // Circular Play Button
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.35),
                                        blurRadius: 14,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 36,
                                    color: Color(0xFF14241B),
                                  ),
                                ),

                                // Duration Badge bottom right
                                Positioned(
                                  bottom: 12,
                                  right: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.access_time_rounded,
                                            size: 12, color: Colors.white),
                                        const SizedBox(width: 4),
                                        Text(
                                          featured['duration'] as String,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Card Body
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Discipline Pill & Care Team
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: surface2Col,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: borderCol, width: 0.8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 5,
                                          height: 5,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF7ED0A1),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          featured['discipline'] as String,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFFC0D4C2),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    featured['source'] as String,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: textSec,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Title
                              Text(
                                featured['title'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: textPrim,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 4),

                              // Amharic title
                              Text(
                                featured['titleAmharic'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: accentCol,
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Description
                              Text(
                                featured['description'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w400,
                                  color: textSec,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Action Buttons: Open guide -> + Bookmark
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 46,
                                      child: ElevatedButton(
                                        onPressed: () => _openGuideDetail(context, featured),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: accentCol,
                                          foregroundColor: accentInkCol,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Open guide',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: accentInkCol,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 16,
                                              color: accentInkCol,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),

                                  // Bookmark Button
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        if (isFeaturedBookmarked) {
                                          _bookmarkedGuideIds.remove(featuredId);
                                        } else {
                                          _bookmarkedGuideIds.add(featuredId);
                                        }
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: surface2Col,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: borderCol),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        isFeaturedBookmarked
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_outline_rounded,
                                        size: 20,
                                        color: isFeaturedBookmarked ? accentCol : textSec,
                                      ),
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
                  const SizedBox(height: 28),

                  // ── 5. All Guides Section ────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'All guides',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        '${filtered.length} guides',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map((cat) {
                        final isSel = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedCategory = cat),
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? accentCol : surface2Col,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSel ? accentCol : borderCol,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                  color: isSel ? accentInkCol : textSec,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Guide Cards List
                  ...filtered.map((guide) {
                    final guideId = guide['id'] as String;
                    final isPracticed = _practicedGuideIds.contains(guideId);
                    final iconBg = guide['accentColor'] as Color;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _openGuideDetail(context, guide),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: surfaceCol,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderCol, width: 1.2),
                          ),
                          child: Row(
                            children: [
                              // Squircle Icon Box with duration badge
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(
                                      guide['icon'] as IconData,
                                      size: 26,
                                      color: Colors.white,
                                    ),
                                    if (guide['duration'] != null && (guide['hasVideo'] == true))
                                      Positioned(
                                        bottom: 3,
                                        child: Text(
                                          guide['duration'] as String,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white.withValues(alpha: 0.9),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Title & Discipline
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      guide['title'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: textPrim,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      guide['discipline'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          guide['actionType'] as String,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                            color: isPracticed ? accentCol : textSec,
                                          ),
                                        ),
                                        if (isPracticed) ...[
                                          const SizedBox(width: 4),
                                          Icon(Icons.check_circle_rounded,
                                              size: 13, color: accentCol),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Chevron Right
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for the layered abstract rounded rectangles in the video banner
class _LayeredRectanglesPainter extends CustomPainter {
  final Color strokeColor;

  _LayeredRectanglesPainter({required this.strokeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..isAntiAlias = true;

    final center = Offset(size.width * 0.5, size.height * 0.5);

    // Rectangle 1: Slightly rotated right
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.12);
    final r1 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 140, height: 100),
      const Radius.circular(20),
    );
    canvas.drawRRect(r1, paint);
    canvas.restore();

    // Rectangle 2: Slightly rotated left
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.16);
    final r2 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 155, height: 110),
      const Radius.circular(24),
    );
    canvas.drawRRect(r2, paint);
    canvas.restore();

    // Rectangle 3: Center frame
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.02);
    final r3 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 170, height: 120),
      const Radius.circular(26),
    );
    canvas.drawRRect(r3, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LayeredRectanglesPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor;
}
