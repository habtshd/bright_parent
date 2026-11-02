import 'package:flutter/material.dart';

/// Brightside Miniapp Design System Tokens
/// Primary: BrightSide Canary Yellow (#F4EC36 / #F6EE31)
/// Dark Canvas: Ultra-deep carbon (#141414)
/// Dark Card: Sleek glass card (#222222)
/// Dark Border: Charcoal line (#333333 / rgba(255,255,255,0.1))
class AppColors {
  // --- BrightSide Electric Yellow Accent ---
  static const Color accent = Color(0xFFF4EC36); // BrightSide Signature Yellow
  static const Color accentLight = Color(0xFFFAF58C); // Ambient glow / light chip
  static const Color accentDark = Color(0xFFD8D020); // Hover/Pressed state
  static const Color accentSubtle = Color(0x33F4EC36); // Translucent badge / glow

  // --- Supporting Clinical Status Accents ---
  static const Color success = Color(0xFF10B981); // Emerald Active Therapy
  static const Color successBg = Color(0x2610B981); // Emerald badge translucent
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

  // --- Dark Theme (Default Signature Miniapp Look) ---
  static const Color darkBg = Color(0xFF141414); // Ultra-deep Carbon 8%
  static const Color darkSurface = Color(0xFF222222); // GlassCard Surface 13.3%
  static const Color darkSurfaceSubtle = Color(0xFF1A1A1A); // Inset Box
  static const Color darkBorder = Color(0xFF333333); // 22% Lightness border
  static const Color darkBorderSubtle = Color(0x1FFFFFFF); // 10% White border

  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFCCCCCC);
  static const Color darkTextMuted = Color(0xFF888888);
}
