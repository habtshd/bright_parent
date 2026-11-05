import 'package:flutter/material.dart';

/// Brightside Mobile Design System Tokens
/// Matching the exact Midnight Navy & Vibrant Gold companion portal design.
class AppColors {
  // --- BrightSide Vibrant Yellow / Gold Accent ---
  static const Color accent = Color(0xFFF5C443); // Vibrant yellow/gold from UI screenshot
  static const Color accentLight = Color(0xFFFDE89A); // Subtle glow
  static const Color accentDark = Color(0xFFD8A527); // Pressed state
  static const Color accentSubtle = Color(0x33F5C443); // Translucent badge / glow

  // --- Supporting Clinical Status Accents ---
  static const Color success = Color(0xFF10B981); // Emerald Active
  static const Color successBg = Color(0x2610B981); // Emerald translucent
  static const Color info = Color(0xFF06B6D4); // Cyan steady progress
  static const Color warning = Color(0xFFF59E0B); // Amber caution
  static const Color error = Color(0xFFEF4444); // Red alert

  // --- Light Theme ---
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightBorderSubtle = Color(0xFFEDF2F7);

  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // --- Dark Theme (Exact Midnight Navy & Slate Look from Screenshot) ---
  static const Color darkBg = Color(0xFF101422); // Deep midnight navy canvas
  static const Color darkSurface = Color(0xFF191F34); // Elevated slate-navy card
  static const Color darkSurfaceSubtle = Color(0xFF131728); // Inset Box for schedule/items
  static const Color darkBorder = Color(0xFF252B44); // Card border line
  static const Color darkBorderSubtle = Color(0xFF1E243A); // Subtle nav & divider line

  static const Color darkTextPrimary = Color(0xFFFFFFFF); // Pure white heading text
  static const Color darkTextSecondary = Color(0xFFD6DBE8); // Secondary text
  static const Color darkTextMuted = Color(0xFF8F9BB3); // Slate grey subtitle text

  // --- Specific Dashboard Tokens ---
  static const Color badgeInactiveBg = Color(0xFF382E1E); // Amber badge background
  static const Color badgeInactiveText = Color(0xFFE5A93C); // Amber badge text
  static const Color chipWeeklyBg = Color(0xFF232A42); // Weekly badge background
  static const Color quickAccessIconBg = Color(0xFF222944); // Quick access icon container
}
