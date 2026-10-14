import 'package:flutter/material.dart';

/// 60-30-10 Color Architecture:
/// - 60% Dominant: Backgrounds and structural canvas (Clean Porcelain / Jet Carbon)
/// - 30% Secondary: Card surfaces, borders, typography, subtle chips
/// - 10% Accent: Warm Sun Amber / Gold for high-value CTAs, active states & gauges
class AppColors {
  // --- 10% Accent Colors (Golden Sun & Action Highlights) ---
  static const Color accent = Color(0xFFF59E0B); // Warm Gold / Amber
  static const Color accentLight = Color(0xFFFDE68A); // Subtle pill highlight
  static const Color accentDark = Color(0xFFD97706); // Hover/Pressed state
  static const Color accentSubtle = Color(0xFFFEF3C7); // Light badge background

  // Supporting status accents (minimalist usage)
  static const Color success = Color(0xFF10B981);
  static const Color info = Color(0xFF3B82F6);
  static const Color warning = Color(0xFFF97316);

  // --- Light Theme (60% Dominant + 30% Secondary) ---
  static const Color lightBg = Color(0xFFF8FAFC); // 60% Dominant Canvas
  static const Color lightSurface = Color(0xFFFFFFFF); // 30% Surface Card
  static const Color lightSurfaceSubtle = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightBorderSubtle = Color(0xFFEDF2F7);

  // Light Typography
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // --- Dark Theme (60% Dominant + 30% Secondary) ---
  static const Color darkBg = Color(0xFF0E1116); // 60% Dominant Canvas
  static const Color darkSurface = Color(0xFF171C24); // 30% Card Surface
  static const Color darkSurfaceSubtle = Color(0xFF202733);
  static const Color darkBorder = Color(0xFF2A3342);
  static const Color darkBorderSubtle = Color(0xFF222935);

  // Dark Typography
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);
}
