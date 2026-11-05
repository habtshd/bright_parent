import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state.dart';

class ParentSpeechPracticeView extends StatefulWidget {
  const ParentSpeechPracticeView({super.key});

  @override
  State<ParentSpeechPracticeView> createState() => _ParentSpeechPracticeViewState();
}

class _ParentSpeechPracticeViewState extends State<ParentSpeechPracticeView> {
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Toys & Play', 'Mealtime', 'Routines & Needs', 'Emotions'];
  final Set<String> _practicedCards = {};

  final List<Map<String, dynamic>> _vocabCards = const [
    {
      'id': 'v_1',
      'word': 'Train',
      'wordAmharic': 'ባቡር',
      'phonetic': '[traɪn] • "TRA-in"',
      'category': 'Toys & Play',
      'icon': Icons.train_outlined,
      'color': AppColors.accent,
      'tip': 'Hold preferred wooden locomotive at eye level. Wait 5s for child to vocalize "Train" before handing it over.',
    },
    {
      'id': 'v_2',
      'word': 'More',
      'wordAmharic': 'ተጨማሪ',
      'phonetic': '[mɔːr] • "MOHR"',
      'category': 'Mealtime',
      'icon': Icons.add_circle_outline,
      'color': Color(0xFF10B981),
      'tip': 'Model the "More" hand sign (fingertips together) alongside the verbal word during snack or juice time.',
    },
    {
      'id': 'v_3',
      'word': 'Help',
      'wordAmharic': 'እርዳኝ',
      'phonetic': '[hɛlp] • "HELP"',
      'category': 'Routines & Needs',
      'icon': Icons.front_hand_outlined,
      'color': Color(0xFF0284C7),
      'tip': 'Place puzzle pieces in a clear, closed container. When child reaches out, model "Help" before opening.',
    },
    {
      'id': 'v_4',
      'word': 'Bubbles',
      'wordAmharic': 'አረፋ',
      'phonetic': '[ˈbʌb.əlz] • "BUH-bulz"',
      'category': 'Toys & Play',
      'icon': Icons.bubble_chart_outlined,
      'color': Color(0xFF8B5CF6),
      'tip': 'Blow one burst of bubbles, pause with the wand ready, and encourage "Pop" or "More bubbles".',
    },
    {
      'id': 'v_5',
      'word': 'Water',
      'wordAmharic': 'ውሃ',
      'phonetic': '[ˈwɔː.tər] • "WAH-ter"',
      'category': 'Mealtime',
      'icon': Icons.local_drink_outlined,
      'color': Color(0xFF06B6D4),
      'tip': 'Show the cup and pause. Accept spontaneous gesture or initial sound "Wuh" as mastery milestone.',
    },
    {
      'id': 'v_6',
      'word': 'All Done',
      'wordAmharic': 'ጨረስኩ',
      'phonetic': '[ɔːl dʌn] • "ALL DUN"',
      'category': 'Routines & Needs',
      'icon': Icons.check_circle_outline,
      'color': Color(0xFF64748B),
      'tip': 'Pair with the "All Done" palms-out gesture at the end of meals or tabletop puzzle tasks.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrim = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final filtered = _vocabCards.where((c) {
      if (_selectedCategory == 'All') return true;
      return c['category'] == _selectedCategory;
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
                    'Speech & AAC Cards',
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
                      '${_practicedCards.length}/${_vocabCards.length} Practiced',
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF2E2412), surfaceCol]
                    : [const Color(0xFFFEF3C7), surfaceCol],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.record_voice_over, color: AppColors.accentDark, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Clinician Target: Manding Drills',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: textPrim,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_practicedCards.length} of ${_vocabCards.length} functional words practiced at home today!',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Categories
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedCategory = cat);
                    },
                    selectedColor: AppColors.accent.withValues(alpha: 0.18),
                    side: BorderSide(
                      color: isSelected ? AppColors.accentDark : borderCol,
                      width: 1.1,
                    ),
                    labelStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.accentDark : textMuted,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Vocabulary Card Grid
          ...filtered.map((card) {
            final cardId = card['id'] as String;
            final isDone = _practicedCards.contains(cardId);
            final cardCol = card['color'] as Color;

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surfaceCol,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDone ? const Color(0xFF10B981) : borderCol,
                  width: isDone ? 1.4 : 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardCol.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(card['icon'] as IconData, size: 30, color: cardCol),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  card['word'] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: textPrim,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: surfaceSubtle,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    card['wordAmharic'] as String,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accentDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              card['phonetic'] as String,
                              style: GoogleFonts.robotoMono(fontSize: 11.5, color: textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderCol.withValues(alpha: 0.6)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline, size: 16, color: AppColors.accentDark),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            card['tip'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              height: 1.4,
                              color: textPrim,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          if (isDone) {
                            _practicedCards.remove(cardId);
                          } else {
                            _practicedCards.add(cardId);
                          }
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isDone
                                ? 'Reset ${card['word']} trial'
                                : 'Great job practicing "${card['word']}" with ${appState.selectedStudent.name}! 🌟'),
                            duration: const Duration(seconds: 2),
                            backgroundColor: isDone ? Colors.grey[700] : const Color(0xFF15803D),
                          ),
                        );
                      },
                      icon: Icon(isDone ? Icons.check : Icons.star_border, size: 16),
                      label: Text(
                        isDone ? 'Practiced Today! 👍' : 'Mark as Practiced',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isDone ? Colors.white : const Color(0xFF101422),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDone ? const Color(0xFF15803D) : AppColors.accent,
                        foregroundColor: isDone ? Colors.white : const Color(0xFF101422),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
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

