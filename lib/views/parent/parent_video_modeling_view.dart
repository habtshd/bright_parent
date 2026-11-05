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
  final List<String> _categories = [
    'All',
    'Sensory & OT',
    'Communication & PECS',
    'Transitions & Behavior',
    'Daily Living'
  ];

  final Set<String> _practicedVideoIds = {};
  String? _currentlyPlayingId;

  final List<Map<String, dynamic>> _videoGuides = const [
    {
      'id': 'vid_1',
      'title': 'Deep Pressure & Joint Compression Protocol',
      'titleAmharic': 'ጥልቅ የሰውነት ግፊት እና የመገጣጠሚያ መጭመቅ ዘዴ',
      'category': 'Sensory & OT',
      'duration': '3:45 min',
      'therapist': 'Helen G., Senior Pediatric OT',
      'clinicalDiscipline': 'Occupational Therapy',
      'icon': Icons.spa_outlined,
      'accentColor': Color(0xFF0284C7),
      'summary':
          'Proprioceptive calming technique to help reduce sensory overload, hyperactivity, and bedtime restlessness.',
      'steps': [
        'Place child in a seated position on a soft therapy mat or beanbag.',
        'Apply firm, steady, downward compression on both shoulders (count 1 to 5).',
        'Gently squeeze elbows and wrists with rhythmic, gentle pressure.',
        'Finish with a weighted blanket or gentle bear hug for 30 seconds.',
      ],
      'pitfalls':
          'Never tickle or apply sudden jarring movements; pressure must remain firm, predictable, and slow.',
    },
    {
      'id': 'vid_2',
      'title': '5-Count Transition Countdown Routine',
      'titleAmharic': 'የ5-ሰከንድ ሽግግር መቁጠሪያ ዘዴ',
      'category': 'Transitions & Behavior',
      'duration': '2:30 min',
      'therapist': 'Yonas M., Lead BCBA Clinician',
      'clinicalDiscipline': 'ABA Behavior Support',
      'icon': Icons.hourglass_top_outlined,
      'accentColor': AppColors.accent,
      'summary':
          'Prevents meltdowns when transitioning away from high-preference activities like tablet play or swings.',
      'steps': [
        'Give a 2-minute verbal warning: "Two more minutes with tablet, then dinner time."',
        'At 30 seconds, hold up 5 open fingers at child eye-level: "5, 4, 3, 2, 1, all done!"',
        'Guide child hand to press pause or turn off screen together.',
        'Immediately deliver high praise and guide to the next activity table.',
      ],
      'pitfalls':
          'Do not snatch the object abruptly without the countdown; this triggers defensive tantrum cycles.',
    },
    {
      'id': 'vid_3',
      'title': 'PECS Picture Exchange Manding Routine',
      'titleAmharic': 'የስዕል ልውውጥ የግንኙነት ልምምድ (PECS)',
      'category': 'Communication & PECS',
      'duration': '4:15 min',
      'therapist': 'Eden B., Clinical Speech Pathologist',
      'clinicalDiscipline': 'Speech & Language Therapy',
      'icon': Icons.forum_outlined,
      'accentColor': Color(0xFF10B981),
      'summary':
          'Teaches spontaneous requesting using visual symbol cards without requiring immediate speech.',
      'steps': [
        'Hold the desired item (e.g. snack or toy) visibly just out of reach.',
        'Prompt child to pick up the picture icon from the communication binder.',
        'Direct child hand to place the icon into your open palm.',
        'Immediately hand over the item and vocalize: "Water! You wanted water. Good asking!"',
      ],
      'pitfalls':
          'Avoid asking "What do you want?" during initial trials. Let the child reach spontaneously.',
    },
    {
      'id': 'vid_4',
      'title': 'Calm-Down Corner & "Blow Out the Candle" Breathing',
      'titleAmharic': 'የመረጋጋት ጥግ እና የትንፋሽ ልምምድ',
      'category': 'Sensory & OT',
      'duration': '3:10 min',
      'therapist': 'Helen G., Senior Pediatric OT',
      'clinicalDiscipline': 'Occupational Therapy',
      'icon': Icons.air_outlined,
      'accentColor': Color(0xFF8B5CF6),
      'summary':
          'Visual breathing routine to down-regulate heart rate and crying during high sensory overwhelm.',
      'steps': [
        'Guide child to the quiet designated corner with dim lighting and floor pillows.',
        'Hold up one finger: "Pretend my finger is a birthday candle."',
        'Breathe in deeply through nose (smell the flower for 3s).',
        'Breathe out gently through mouth to "blow out the candle". Repeat 4 times.',
      ],
      'pitfalls':
          'Never use the calm corner as a punishment or timeout; it is a safe self-regulation space.',
    },
    {
      'id': 'vid_5',
      'title': 'First-Then Board Routine for Daily Chores',
      'titleAmharic': 'መጀመሪያ-ከዚያ የማበረታቻ ሰሌዳ አሰራር',
      'category': 'Daily Living',
      'duration': '2:50 min',
      'therapist': 'Yonas M., Lead BCBA Clinician',
      'clinicalDiscipline': 'ABA Behavior Support',
      'icon': Icons.checklist_rtl_outlined,
      'accentColor': Color(0xFF06B6D4),
      'summary':
          'Simple 2-step visual contract pairing low-preference tasks with immediate preferred rewards.',
      'steps': [
        'Attach picture of low-preference task (e.g., "Shoes On") to FIRST slot.',
        'Attach picture of high-preference reward (e.g., "Bubbles") to THEN slot.',
        'Point and state clearly: "First shoes, then bubbles."',
        'Do not negotiate. As soon as shoes are on, immediately present the bubbles.',
      ],
      'pitfalls':
          'Never delay the THEN reward; immediate reinforcement builds rock-solid compliance trust.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final filtered = _videoGuides.where((v) {
      if (_selectedCategory == 'All') return true;
      return v['category'] == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Static Top Header (Does not scroll)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              color: isDark ? AppColors.darkBg : AppColors.lightBg,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 22),
                    color: textMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 14),
                  Text(
                    appState.translate('Video Guides', 'የቪዲዮ መመሪያዎች'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.badgeInactiveBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_practicedVideoIds.length}/${_videoGuides.length} Practiced',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.badgeInactiveText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                children: [
          // 1. Clinical Overview Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_circle_fill,
                    color: Color(0xFF2563EB),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appState.translate('Observational Learning', 'ተግባራዊ የእይታ ትምህርት'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textPrim,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        appState.translate(
                          'Watch our licensed therapists demonstrate exact handling, sensory pressure, and behavioral prompts step-by-step.',
                          'ፈቃድ ያላቸው ባለሙያዎቻችን የተግባር አያያዝ፣ የሰውነት ግፊት እና የባህሪ ድጋፍ ዘዴዎችን ደረጃ በደረጃ ሲያሳዩ ይመልከቱ።',
                        ),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Practice Progress Pill Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: surfaceCol,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderCol),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified, size: 18, color: Color(0xFF10B981)),
                    const SizedBox(width: 8),
                    Text(
                      appState.translate('Practiced Today', 'ዛሬ የተለማመዷቸው'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textPrim,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_practicedVideoIds.length} / ${_videoGuides.length} Complete',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. Category Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSelected = cat == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      cat,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.black : textPrim,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedCategory = cat);
                    },
                    backgroundColor: surfaceCol,
                    selectedColor: AppColors.accent,
                    side: BorderSide(
                      color: isSelected ? AppColors.accentDark : borderCol,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // 4. Video Guide Cards
          ...filtered.map((video) {
            final id = video['id'] as String;
            final isPlaying = _currentlyPlayingId == id;
            final isPracticed = _practicedVideoIds.contains(id);
            final accentColor = video['accentColor'] as Color;
            final steps = video['steps'] as List<String>;

            return Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isPlaying ? accentColor : borderCol,
                  width: isPlaying ? 1.8 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Video Simulation Header / Player Frame
                  Container(
                    height: 165,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                      gradient: LinearGradient(
                        colors: [
                          accentColor.withValues(alpha: 0.85),
                          Colors.black87,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Background pattern / Icon watermark
                        Positioned(
                          right: -10,
                          bottom: -15,
                          child: Icon(
                            video['icon'] as IconData,
                            size: 140,
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        // Play / Pause Simulation Button
                        Center(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                if (_currentlyPlayingId == id) {
                                  _currentlyPlayingId = null;
                                } else {
                                  _currentlyPlayingId = id;
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(36),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isPlaying
                                    ? AppColors.accent
                                    : Colors.black.withValues(alpha: 0.6),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white70, width: 2),
                              ),
                              child: Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                                color: isPlaying ? Colors.black : Colors.white,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                        // Top Badges
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.hd, size: 14, color: AppColors.accent),
                                const SizedBox(width: 5),
                                Text(
                                  'Brightside Clinical Demo',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Duration Tag
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.timer_outlined, size: 12, color: Colors.white70),
                                const SizedBox(width: 4),
                                Text(
                                  video['duration'] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Playing Bar Simulation
                        if (isPlaying)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: LinearProgressIndicator(
                              value: 0.45,
                              backgroundColor: Colors.white24,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                              minHeight: 3.5,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Card Content
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Discipline & Therapist Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                video['clinicalDiscipline'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: accentColor,
                                ),
                              ),
                            ),
                            Text(
                              video['therapist'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Title
                        Text(
                          video['title'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: textPrim,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          video['titleAmharic'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentDark,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Summary
                        Text(
                          video['summary'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: textMuted,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Steps Section
                        Text(
                          appState.translate('Step-by-Step Home Guide:', 'ደረጃ በደረጃ የቤት ውስጥ መመሪያ:'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: textPrim,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...steps.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final stepText = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$idx',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: accentColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    stepText,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: textPrim,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 10),

                        // Clinical Pitfall Caution
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7).withValues(alpha: isDark ? 0.1 : 0.7),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.accent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                size: 18,
                                color: Color(0xFFD97706),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  video['pitfalls'] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Action Bar: Mark as Practiced Today
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    if (isPracticed) {
                                      _practicedVideoIds.remove(id);
                                    } else {
                                      _practicedVideoIds.add(id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Marked "${video['title']}" practiced today!'),
                                          behavior: SnackBarBehavior.floating,
                                          backgroundColor: const Color(0xFF10B981),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  });
                                },
                                icon: Icon(
                                  isPracticed ? Icons.check_circle : Icons.check_circle_outline,
                                  color: isPracticed ? const Color(0xFF10B981) : textMuted,
                                  size: 18,
                                ),
                                label: Text(
                                  isPracticed
                                      ? appState.translate('Practiced Today!', 'ዛሬ ተለማምዷል!')
                                      : appState.translate('Mark Practiced Today', 'ዛሬ እንደተለማመደ ምልክት አድርግ'),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: isPracticed ? FontWeight.w700 : FontWeight.w600,
                                    color: isPracticed ? const Color(0xFF10B981) : textPrim,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: isPracticed ? const Color(0xFF10B981) : borderCol,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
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

