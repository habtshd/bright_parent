import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';

class ParentVideoModelingView extends StatefulWidget {
  const ParentVideoModelingView({super.key});

  @override
  State<ParentVideoModelingView> createState() => _ParentVideoModelingViewState();
}

class _ParentVideoModelingViewState extends State<ParentVideoModelingView> {
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Speech', 'Daily routines', 'Occupational'];

  final Set<String> _practicedIds = {};
  final Set<String> _bookmarkedIds = {'vid_pecs'};

  final List<Map<String, dynamic>> _guides = const [
    {
      'id': 'vid_pecs',
      'title': 'PECS Picture Exchange Routine',
      'titleAmharic': 'የምስል ልውውጥ ጥያቄ ልምምድ',
      'category': 'Speech & language',
      'filterCategory': 'Speech',
      'duration': '4:15',
      'actionText': 'Watch the guide',
      'isWatch': true,
      'careTeam': 'Care team',
      'therapist': 'Sara (Lead Clinical Therapist)',
      'description': 'Practice requesting with picture cards through a short, guided activity.',
      'icon': Icons.view_agenda_outlined,
      'thumbColor': Color(0xFF1E3A2F),
      'accentColor': Color(0xFF7ED0A1),
      'steps': [
        'Place the preferred snack or toy visibly just beyond reach.',
        'Prompt child to pick up the corresponding picture card from the communication book.',
        'Guide child to place the card firmly into your open hand.',
        'Immediately hand over the item and vocalize: "Water! You asked for water. Great job!"',
      ],
      'pitfall': 'Do not repeatedly ask "What do you want?" during early trials. Allow spontaneous reaching.',
    },
    {
      'id': 'vid_transition',
      'title': 'Smooth Transition Countdown',
      'titleAmharic': 'የሽግግር ቆጠራ ልምምድ',
      'category': 'Daily routines',
      'filterCategory': 'Daily routines',
      'duration': '2:30',
      'actionText': 'Read the guide',
      'isWatch': false,
      'careTeam': 'Care team',
      'therapist': 'Yonas M., BCBA Clinician',
      'description': 'Help your child smoothly shift between high-preference play and daily home routines without distress.',
      'icon': Icons.access_time_rounded,
      'thumbColor': Color(0xFF33271D),
      'accentColor': Color(0xFFF2C955),
      'steps': [
        'Give a gentle 2-minute notice: "Two more minutes with blocks, then lunch time."',
        'At 30 seconds, hold up open palm at child eye level and count down slowly: "5, 4, 3, 2, 1, all done!"',
        'Guide child hand to place blocks into the storage basket together.',
        'Deliver immediate enthusiastic praise and transition directly to the next activity table.',
      ],
      'pitfall': 'Never abruptly snatch objects away without the countdown cue; this triggers anxiety.',
    },
    {
      'id': 'vid_calm',
      'title': 'Calm-Down Corner & Breathing',
      'titleAmharic': 'የመረጋጋት ጥግ እና የአተነፋፈስ ልምምድ',
      'category': 'Occupational therapy',
      'filterCategory': 'Occupational',
      'duration': '3:10',
      'actionText': 'Watch the guide',
      'isWatch': true,
      'careTeam': 'Care team',
      'therapist': 'Helen G., Senior Pediatric OT',
      'description': 'Sensory self-regulation technique using rhythmic, deep breathing and grounding pressure.',
      'icon': Icons.air_rounded,
      'thumbColor': Color(0xFF2C223D),
      'accentColor': Color(0xFFC084FC),
      'steps': [
        'Guide child calmly to the quiet sensory space with a weighted cushion or cozy blanket.',
        'Model "Smell the flower, blow out the candle" breathing rhythm (4 counts in, 4 out).',
        'Apply firm, steady downward compression on shoulders while counting to five together.',
        'Remain quietly seated side-by-side until breathing slows and heart rate settles.',
      ],
      'pitfall': 'Avoid asking analytical questions ("Why are you upset?") while the child is in sensory distress.',
    },
  ];

  void _openGuideDetails(BuildContext context, Map<String, dynamic> guide) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surface2Col = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final accentCol = isDark ? AppColors.accent : AppColors.lightAccent;
    final accentInkCol = isDark ? AppColors.accentInk : AppColors.lightAccentInk;
    final greenCol = isDark ? AppColors.success : AppColors.lightSuccess;

    final guideId = guide['id'] as String;
    final steps = (guide['steps'] as List<String>);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          final isModalDone = _practicedIds.contains(guideId);
          final isModalSaved = _bookmarkedIds.contains(guideId);

          return Container(
            height: MediaQuery.of(context).size.height * 0.88,
            decoration: BoxDecoration(
              color: surfaceCol,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: borderCol),
            ),
            child: Column(
              children: [
                // Top drag bar
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: textMuted.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Modal Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      // Simulated Video Player View
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: guide['thumbColor'] as Color,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderCol),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(double.infinity, 200),
                                painter: _VideoThumbnailPainter(),
                              ),
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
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
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.access_time_rounded, size: 13, color: Colors.white),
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
                      ),
                      const SizedBox(height: 18),

                      // Title & Amharic Subtitle
                      Text(
                        guide['title'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        guide['titleAmharic'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: accentCol,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Led by ${guide['therapist']} • ${guide['category']}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: textSec,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        guide['description'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          color: textSec,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Step-by-step instructions
                      Text(
                        'STEP-BY-STEP CLINICAL GUIDE',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: textMuted,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...steps.asMap().entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: surface2Col,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: borderCol),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${entry.key + 1}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: textPrim,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: textPrim,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 16),

                      // Clinical Pitfall
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF262016) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: accentCol.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 20, color: accentCol),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CLINICAL ADVICE',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: accentCol,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    guide['pitfall'] as String,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Action Bar
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  decoration: BoxDecoration(
                    color: surfaceCol,
                    border: Border(top: BorderSide(color: borderCol)),
                  ),
                  child: Row(
                    children: [
                      // Bookmark toggle button
                      InkWell(
                        onTap: () {
                          setState(() {
                            if (_bookmarkedIds.contains(guideId)) {
                              _bookmarkedIds.remove(guideId);
                            } else {
                              _bookmarkedIds.add(guideId);
                            }
                          });
                          setModalState(() {});
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: surface2Col,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderCol),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isModalSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            size: 22,
                            color: isModalSaved ? accentCol : textSec,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Mark Practiced Button
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              if (_practicedIds.contains(guideId)) {
                                _practicedIds.remove(guideId);
                              } else {
                                _practicedIds.add(guideId);
                              }
                            });
                            setModalState(() {});
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: isModalDone ? greenCol : accentCol,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: isModalDone
                                      ? (isDark ? const Color(0xFF111418) : Colors.white)
                                      : accentInkCol,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isModalDone ? 'Completed Today' : 'Mark as Practiced',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isModalDone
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
                ),
              ],
            ),
          );
        },
      ),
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

    final featured = _guides.first;
    final isFeaturedSaved = _bookmarkedIds.contains(featured['id']);

    final filtered = _guides.where((g) {
      if (_selectedCategory == 'All') return true;
      return g['filterCategory'] == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── 1. Static Top Header ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: bgCol,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      size: 22,
                    ),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Video guides',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      _bookmarkedIds.isNotEmpty
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 22,
                    ),
                    color: _bookmarkedIds.isNotEmpty ? accentCol : textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${_bookmarkedIds.length} video guides bookmarked in your care favorites.'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: Icon(
                      isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      size: 22,
                    ),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => appState.toggleTheme(),
                  ),
                ],
              ),
            ),

            // ── 2. Scrollable Body ─────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
                children: [
                  // ── Hero Heading ─────────────────────────────────────────
                  Text(
                    'BRIGHTSIDE · HOME SUPPORT',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: accentCol,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                        letterSpacing: -0.8,
                      ),
                      children: [
                        TextSpan(
                          text: 'Learn. Practice.\n',
                          style: TextStyle(color: textPrim),
                        ),
                        TextSpan(
                          text: 'Grow together.',
                          style: TextStyle(color: accentCol),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Simple video-led activities to support your child's learning at home.",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      color: textSec,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Today's Practice Status Card ─────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: surface2Col,
                            shape: BoxShape.circle,
                            border: Border.all(color: borderCol),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.check_circle_outline_rounded,
                            size: 20,
                            color: accentCol,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Today's practice",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: textPrim,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_practicedIds.length} of ${_guides.length} guides practiced',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: textSec,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_practicedIds.length}/${_guides.length}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: accentCol,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),

                  // ── Section Header: Featured guide ───────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Featured guide',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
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
                  const SizedBox(height: 14),

                  // ── Featured Guide Card ──────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceCol,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borderCol, width: 1.2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Video Thumbnail Area
                          InkWell(
                            onTap: () => _openGuideDetails(context, featured),
                            child: Container(
                              height: 190,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF1E3A2F), Color(0xFF10231D)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Wireframe squircle graphics
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: _VideoThumbnailPainter(),
                                    ),
                                  ),

                                  // Play Button Circle
                                  Container(
                                    width: 58,
                                    height: 58,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 34,
                                      color: Color(0xFF111418),
                                    ),
                                  ),

                                  // Bottom Right Duration Pill
                                  Positioned(
                                    bottom: 12,
                                    right: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.access_time_rounded,
                                            size: 13,
                                            color: Colors.white,
                                          ),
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

                          // Card Bottom Content
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Category Tag & Care team
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: surface2Col,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: borderCol),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 5,
                                            height: 5,
                                            decoration: BoxDecoration(
                                              color: accentCol,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            featured['category'] as String,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: textPrim,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      featured['careTeam'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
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

                                // Amharic Translation in Brightside Yellow
                                Text(
                                  featured['titleAmharic'] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: accentCol,
                                  ),
                                ),
                                const SizedBox(height: 10),

                                // Description
                                Text(
                                  featured['description'] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: textSec,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Action Buttons Row: [Open guide →] ... [Bookmark]
                                Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => _openGuideDetails(context, featured),
                                        borderRadius: BorderRadius.circular(14),
                                        child: Container(
                                          height: 46,
                                          decoration: BoxDecoration(
                                            color: accentCol,
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          alignment: Alignment.center,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Open guide',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: accentInkCol,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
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
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          if (_bookmarkedIds.contains(featured['id'])) {
                                            _bookmarkedIds.remove(featured['id']);
                                          } else {
                                            _bookmarkedIds.add(featured['id'] as String);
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
                                          isFeaturedSaved
                                              ? Icons.bookmark_rounded
                                              : Icons.bookmark_border_rounded,
                                          size: 20,
                                          color: isFeaturedSaved ? accentCol : textPrim,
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
                  ),
                  const SizedBox(height: 28),

                  // ── Section Header: All guides ───────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'All guides',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        '${_guides.length} guides',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: textSec,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Filter Pills: All / Speech / Daily routines / Occupational
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedCategory = cat),
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? accentCol : surface2Col,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected ? accentCol : borderCol,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected ? accentInkCol : textSec,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // ── All Guides List Cards ────────────────────────────────
                  ...filtered.map((guide) {
                    final isWatch = guide['isWatch'] as bool;
                    final thumbCol = guide['thumbColor'] as Color;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: surfaceCol,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: borderCol, width: 1.2),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _openGuideDetails(context, guide),
                          borderRadius: BorderRadius.circular(18),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                // Left Thumbnail Squircle
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    color: thumbCol,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Icon(
                                        guide['icon'] as IconData,
                                        size: 26,
                                        color: Colors.white.withValues(alpha: 0.9),
                                      ),
                                      if (isWatch)
                                        Positioned(
                                          bottom: 5,
                                          right: 5,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(alpha: 0.7),
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            child: Text(
                                              guide['duration'] as String,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Text Column
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        guide['title'] as String,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: textPrim,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        guide['category'] as String,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: textSec,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        guide['actionText'] as String,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Right Chevron
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                  color: textMuted,
                                ),
                              ],
                            ),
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

/// Custom painter for the artistic wireframe overlapping squircle shapes
/// inside the video thumbnail background.
class _VideoThumbnailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;

    final center = Offset(size.width * 0.5, size.height * 0.5);

    // Shape 1
    canvas.save();
    canvas.translate(center.dx - 20, center.dy);
    canvas.rotate(-0.14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-75, -55, 150, 110),
        const Radius.circular(24),
      ),
      paint,
    );
    canvas.restore();

    // Shape 2
    canvas.save();
    canvas.translate(center.dx + 15, center.dy - 10);
    canvas.rotate(0.08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-70, -50, 140, 100),
        const Radius.circular(22),
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
