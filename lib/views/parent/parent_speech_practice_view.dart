import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';
import '../../services/speech_audio_service.dart';

class ParentSpeechPracticeView extends StatefulWidget {
  const ParentSpeechPracticeView({super.key});

  @override
  State<ParentSpeechPracticeView> createState() => _ParentSpeechPracticeViewState();
}

class _ParentSpeechPracticeViewState extends State<ParentSpeechPracticeView> {
  String _selectedCategory = 'All words';
  final List<String> _categories = ['All words', 'Toys & play', 'Mealtime', 'Everyday'];
  final Set<String> _expandedCards = {};
  StreamSubscription<AudioPlaybackState>? _audioSub;

  @override
  void initState() {
    super.initState();
    _audioSub = SpeechAudioService().onPlaybackStateChanged.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _audioSub?.cancel();
    SpeechAudioService().stop();
    super.dispose();
  }

  final List<Map<String, dynamic>> _vocabCards = const [
    {
      'id': 'v_1',
      'word': 'Train',
      'wordAmharic': 'ባቡር',
      'phonetic': '[ treɪn ] · “TRAYN”',
      'category': 'Toys & play',
      'icon': Icons.train_outlined,
      'iconBgDark': Color(0xFF2C2D24),
      'iconBgLight': Color(0xFFF1EEDC),
      'iconColor': Color(0xFFE4C368),
      'tip': 'Hold preferred toy train at eye level. Pause 4-5 seconds to encourage child to vocalize "Train" or point before handing it over.',
    },
    {
      'id': 'v_2',
      'word': 'More',
      'wordAmharic': 'ተጨማሪ',
      'phonetic': '[ mɔːr ] · “MOR”',
      'category': 'Mealtime',
      'icon': Icons.add_circle_outline_rounded,
      'iconBgDark': Color(0xFF1E2C2A),
      'iconBgLight': Color(0xFFDCECE7),
      'iconColor': Color(0xFF7ED0A1),
      'tip': 'Model the "More" hand sign (fingertips tapped together) alongside saying the verbal prompt during snack or juice time.',
    },
    {
      'id': 'v_3',
      'word': 'Help',
      'wordAmharic': 'እርዳታ',
      'phonetic': '[ help ] · “HELP”',
      'category': 'Everyday',
      'icon': Icons.front_hand_outlined,
      'iconBgDark': Color(0xFF1E2632),
      'iconBgLight': Color(0xFFDCE5F2),
      'iconColor': Color(0xFF93C5FD),
      'tip': 'Place preferred items in a clear closed jar. Model the "Help" hand motion or verbal word when the child seeks assistance.',
    },
    {
      'id': 'v_4',
      'word': 'Bubbles',
      'wordAmharic': 'አረፋ',
      'phonetic': '[ ˈbʌb.əlz ] · “BUH-bulz”',
      'category': 'Toys & play',
      'icon': Icons.bubble_chart_outlined,
      'iconBgDark': Color(0xFF2A2033),
      'iconBgLight': Color(0xFFEBE0F4),
      'iconColor': Color(0xFFC084FC),
      'tip': 'Blow a burst of bubbles, then hold the wand ready. Prompt "Bubbles" or "More bubbles" before blowing again.',
    },
    {
      'id': 'v_5',
      'word': 'Water',
      'wordAmharic': 'ውሃ',
      'phonetic': '[ ˈwɔː.tər ] · “WAH-ter”',
      'category': 'Mealtime',
      'icon': Icons.local_drink_outlined,
      'iconBgDark': Color(0xFF1B2A30),
      'iconBgLight': Color(0xFFD6EFF4),
      'iconColor': Color(0xFF38BDF8),
      'tip': 'Present the cup just out of reach during mealtime. Reward any spontaneous vocalization or gesture for "Water".',
    },
    {
      'id': 'v_6',
      'word': 'All Done',
      'wordAmharic': 'ጨረስኩ',
      'phonetic': '[ ɔːl dʌn ] · “ALL DUN”',
      'category': 'Everyday',
      'icon': Icons.check_circle_outline_rounded,
      'iconBgDark': Color(0xFF24282E),
      'iconBgLight': Color(0xFFE2E7ED),
      'iconColor': Color(0xFF94A3B8),
      'tip': 'Use the "All Done" two-handed wipe gesture at the end of meals, bath time, or tabletop therapy routines.',
    },
  ];

  void _showSpeechInfoModal(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final accentCol = isDark ? AppColors.accent : AppColors.lightAccent;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        decoration: BoxDecoration(
          color: surfaceCol,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: borderCol),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: textMuted.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.record_voice_over_outlined, color: accentCol, size: 24),
                const SizedBox(width: 10),
                Text(
                  'About Speech & AAC Practice',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textPrim,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'These functional communication words are assigned by your child\'s lead clinical therapist. Consistent, relaxed practice during everyday home moments reinforces spontaneous requesting (manding) and verbal confidence.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                color: textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderCol),
              ),
              child: Row(
                children: [
                  Icon(Icons.tips_and_updates_outlined, color: accentCol, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tip: Never force speech. Celebrate attempts, eye contact, and gestures alongside words.',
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
          ],
        ),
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
    final heroBg = isDark ? AppColors.darkHero : AppColors.lightHero;
    final heroBorder = isDark ? AppColors.darkHeroBorder : AppColors.lightHeroBorder;
    final greenCol = isDark ? AppColors.success : AppColors.lightSuccess;

    final practicedCards = appState.practicedSpeechWordIds;
    final filtered = _vocabCards.where((c) {
      if (_selectedCategory == 'All words') return true;
      return c['category'] == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: bgCol,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── 1. Static Top Header (App Bar) ───────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              decoration: BoxDecoration(
                color: bgCol,
                border: Border(bottom: BorderSide(color: borderCol, width: 1.0)),
              ),
              child: Row(
                children: [
                  // Back Squircle Button
                  InkWell(
                    onTap: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: surface2Col,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderCol, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 24,
                        color: textSec,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Title & Subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Speech & AAC',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: textPrim,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'Home practice',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: textSec,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Info (i) Squircle Button
                  InkWell(
                    onTap: () => _showSpeechInfoModal(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: surface2Col,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderCol, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 19,
                        color: textSec,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Theme Toggle Squircle Button
                  InkWell(
                    onTap: () => appState.toggleTheme(),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: surface2Col,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderCol, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                        size: 19,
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
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                children: [
                  // ── Overline & Hero Heading ──────────────────────────────
                  Text(
                    'AT-HOME LEARNING',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Little words.\nBig moments.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: textPrim,
                      height: 1.12,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Practice everyday communication at your own pace, with guidance from your care team.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      color: textSec,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── TODAY'S FOCUS Hero Card ──────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: heroBg,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: heroBorder, width: 1.2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        children: [
                          // Concentric Arcs Watermark in upper-right
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _HeroWatermarkPainter(
                                color: accentCol.withValues(alpha: isDark ? 0.08 : 0.15),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top Row: [Lightbulb TODAY'S FOCUS] ... [0 / 6]
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.lightbulb_outline_rounded,
                                          size: 16,
                                          color: accentCol,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          "TODAY'S FOCUS",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: accentCol,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          '${practicedCards.length}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 28,
                                            fontWeight: FontWeight.w800,
                                            color: accentCol,
                                          ),
                                        ),
                                        Text(
                                          ' / ${_vocabCards.length}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: textSec,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Headline
                                Text(
                                  'Requesting practice',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: textPrim,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Functional words · Clinician target',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: textSec,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Progress track bar
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: _vocabCards.isEmpty
                                        ? 0.0
                                        : (practicedCards.length / _vocabCards.length),
                                    minHeight: 5,
                                    backgroundColor: isDark
                                        ? const Color(0xFF33372C)
                                        : const Color(0xFFE4E4C6),
                                    valueColor: AlwaysStoppedAnimation<Color>(accentCol),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Status text
                                Text(
                                  practicedCards.isEmpty
                                      ? 'No words marked yet'
                                      : '${practicedCards.length} of ${_vocabCards.length} words practiced today',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: textSec,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Section Header: Practice words ───────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Practice words',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'Choose a word to get\nstarted',
                        textAlign: TextAlign.right,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: textSec,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Category Pills Filter (Horizontal) ───────────────────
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

                  // ── Word Cards List ──────────────────────────────────────
                  ...filtered.map((card) {
                    final cardId = card['id'] as String;
                    final isDone = practicedCards.contains(cardId);
                    final isExpanded = _expandedCards.contains(cardId);
                    final iconBg = isDark
                        ? (card['iconBgDark'] as Color)
                        : (card['iconBgLight'] as Color);
                    final iconColor = card['iconColor'] as Color;

                    final isPlayingEn = SpeechAudioService().currentlyPlayingWordId == cardId &&
                        SpeechAudioService().playbackState == AudioPlaybackState.playing;
                    final isLoadingEn = SpeechAudioService().currentlyPlayingWordId == cardId &&
                        SpeechAudioService().playbackState == AudioPlaybackState.loading;

                    final amId = '${cardId}_am';
                    final isPlayingAm = SpeechAudioService().currentlyPlayingWordId == amId &&
                        SpeechAudioService().playbackState == AudioPlaybackState.playing;
                    final isLoadingAm = SpeechAudioService().currentlyPlayingWordId == amId &&
                        SpeechAudioService().playbackState == AudioPlaybackState.loading;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceCol,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDone
                              ? greenCol.withValues(alpha: 0.6)
                              : borderCol,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left Icon Squircle
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  card['icon'] as IconData,
                                  size: 24,
                                  color: iconColor,
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Word & Phonetic
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          card['word'] as String,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: textPrim,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        InkWell(
                                          onTap: () async {
                                            await SpeechAudioService().speakWord(
                                              id: cardId,
                                              text: card['word'] as String,
                                              language: 'en-US',
                                            );
                                          },
                                          borderRadius: BorderRadius.circular(16),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: isLoadingEn
                                                ? SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: accentCol,
                                                    ),
                                                  )
                                                : Icon(
                                                    isPlayingEn
                                                        ? Icons.stop_circle_rounded
                                                        : Icons.volume_up_rounded,
                                                    size: 20,
                                                    color: isPlayingEn ? accentCol : textSec,
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      card['phonetic'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: textSec,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Amharic Translation Pill
                              InkWell(
                                onTap: () async {
                                  final supported = await SpeechAudioService().speakWord(
                                    id: amId,
                                    text: card['wordAmharic'] as String,
                                    language: 'am-ET',
                                  );
                                  if (!supported && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Amharic voice is not installed on this device. You can download Ethiopian Amharic voice data in device Text-to-Speech settings.',
                                          style: GoogleFonts.plusJakartaSans(fontSize: 12),
                                        ),
                                        duration: const Duration(seconds: 3),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isPlayingAm
                                        ? accentCol.withValues(alpha: 0.22)
                                        : (isDark ? const Color(0xFF151B20) : const Color(0xFFE8ECE6)),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isPlayingAm
                                          ? accentCol
                                          : (isDark ? const Color(0xFF232A31) : const Color(0xFFD6DDD4)),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isLoadingAm) ...[
                                        SizedBox(
                                          width: 10,
                                          height: 10,
                                          child: CircularProgressIndicator(strokeWidth: 1.5, color: accentCol),
                                        ),
                                        const SizedBox(width: 5),
                                      ] else if (isPlayingAm) ...[
                                        Icon(Icons.volume_up_rounded, size: 12, color: accentCol),
                                        const SizedBox(width: 4),
                                      ],
                                      Text(
                                        card['wordAmharic'] as String,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isPlayingAm
                                              ? accentCol
                                              : (isDark ? const Color(0xFF9FA9B3) : const Color(0xFF577C5E)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Bottom Row: [Practice tip v] ... [✓ Mark practiced]
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Practice Tip Expandable Trigger
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    if (isExpanded) {
                                      _expandedCards.remove(cardId);
                                    } else {
                                      _expandedCards.add(cardId);
                                    }
                                  });
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                                  child: Row(
                                    children: [
                                      Text(
                                        'Practice tip',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: textSec,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        isExpanded
                                            ? Icons.keyboard_arrow_up_rounded
                                            : Icons.keyboard_arrow_down_rounded,
                                        size: 18,
                                        color: textSec,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Mark Practiced Button (Yellow in prototype)
                              InkWell(
                                onTap: () {
                                  appState.toggleSpeechWordPracticed(cardId);
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: isDone ? greenCol : accentCol,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_rounded,
                                        size: 16,
                                        color: isDone
                                            ? (isDark ? const Color(0xFF111418) : Colors.white)
                                            : accentInkCol,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        isDone ? 'Practiced' : 'Mark practiced',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: isDone
                                              ? (isDark ? const Color(0xFF111418) : Colors.white)
                                              : accentInkCol,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Expandable Practice Tip Box
                          if (isExpanded) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: surface2Col,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderCol),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.lightbulb_outline, size: 14, color: accentCol),
                                      const SizedBox(width: 6),
                                      Text(
                                        'CLINICIAN MODELING TIP',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: accentCol,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    card['tip'] as String,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      height: 1.45,
                                      color: textPrim,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // ── Bottom Clinician Note & Footer ───────────────────────
                  Text(
                    'Brightside Speech & Language Curriculum · Practice targets assigned by your lead clinician.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: textMuted.withValues(alpha: 0.7),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.only(top: 16),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: borderCol, width: 1)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Brightside · Supporting small steps every day',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: textMuted.withValues(alpha: 0.6),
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

/// Custom painter for the concentric circular arcs watermark in the hero card
class _HeroWatermarkPainter extends CustomPainter {
  final Color color;

  _HeroWatermarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;

    // Concentric circular arcs expanding from top-right corner
    final center = Offset(size.width * 0.95, size.height * 0.15);
    for (double r = 40; r <= 220; r += 28) {
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeroWatermarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
