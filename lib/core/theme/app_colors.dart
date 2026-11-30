import 'package:flutter/material.dart';

/// Brightside Parent Dashboard Color System
/// Aligned with Brightside-Miniapp tokens (#F4EC36 primary yellow + obsidian glassmorphism)
/// while preserving full Dark & Light mode support.
class AppColors {
  // ── 1. Core Brand Colors (from Brightside-Miniapp) ─────────────────────────
  static const Color darkCanvas = Color(0xFF0A0C10);    // Deep obsidian canvas
  static const Color darkCard = Color(0xFF14171F);      // Translucent-ready dark card
  static const Color brandYellow = Color(0xFFF4EC36);   // #F4EC36 Brightside Mini-App yellow
  static const Color primaryText = Color(0xFFFAFAFA);   // Crisp primary text
  static const Color brandGreen = Color(0xFF34D399);    // Emerald active status green

  // ── Common Semantic Aliases ────────────────────────────────────────────────
  static const Color accent = Color(0xFFF4EC36);        // #F4EC36 Brightside yellow
  static const Color accentInk = Color(0xFF0A0C10);     // Deep black ink on yellow
  static const Color accentLight = Color(0xFFFAF696);   // Soft yellow highlight
  static const Color accentDark = Color(0xFFEAB308);    // High-contrast amber/yellow for light theme

  static const Color success = Color(0xFF34D399);       // Emerald 400
  static const Color sage = Color(0xFFC0D4C2);          // Sage green
  static const Color info = Color(0xFF06B6D4);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // ── 2. Dark Theme (Obsidian + Glass Surfaces) ──────────────────────────────
  static const Color darkBg = Color(0xFF0A0C10);             // Deep radial base
  static const Color darkBg2 = Color(0xFF12161E);            // Top-left ambient radial glow
  static const Color darkSurface = Color(0xFF151921);        // Card surface (~white/5 over #0A0C10)
  static const Color darkSurface2 = Color(0xFF1C212B);       // Raised surface (~white/10)
  static const Color darkSurface3 = Color(0xFF242A36);       // Elevated surface
  static const Color darkSurfaceSubtle = Color(0xFF0E1116);  // Inset black/40 panel
  static const Color darkBorder = Color(0xFF262C36);         // Subtle white/10 glass border

  static const Color darkTextPrimary = Color(0xFFFAFAFA);    // hsl(0 0% 98%)
  static const Color darkTextSecondary = Color(0xFFA1A1AA);  // Muted foreground
  static const Color darkTextMuted = Color(0xFF71717A);      // Quiet labels

  static const Color darkHero = Color(0xFF181B18);           // Subtle warm-tinted glass hero
  static const Color darkHeroBorder = Color(0xFF333628);     // Subtle yellow-tinted hero border
  static const Color darkNav = Color(0xF2000000);            // #000000/95 bottom nav bar

  // ── 3. Light Theme (Crisp Clean Surfaces) ──────────────────────────────────
  static const Color lightBg = Color(0xFFF6F8FA);            // Crisp light slate background
  static const Color lightBg2 = Color(0xFFEEF2F6);           // Subtle secondary bg
  static const Color lightSurface = Color(0xFFFFFFFF);       // Pure white card
  static const Color lightSurface2 = Color(0xFFF1F5F9);      // Raised card
  static const Color lightSurface3 = Color(0xFFE2E8F0);      // Elevated
  static const Color lightSurfaceSubtle = Color(0xFFF1F5F9); // Inset panel
  static const Color lightBorder = Color(0xFFE2E8F0);        // Crisp light border

  static const Color lightTextPrimary = Color(0xFF0F172A);   // Slate 900
  static const Color lightTextSecondary = Color(0xFF475569); // Slate 600
  static const Color lightTextMuted = Color(0xFF64748B);     // Slate 500

  static const Color lightAccent = Color(0xFFEAB308);        // High-contrast Amber/Yellow
  static const Color lightAccentInk = Color(0xFF0F172A);     // Dark ink on light accent
  static const Color lightHero = Color(0xFFFEFCE8);          // Warm cream hero
  static const Color lightHeroBorder = Color(0xFFFEF08A);    // Soft yellow border
  static const Color lightSage = Color(0xFF577C5E);
  static const Color lightSuccess = Color(0xFF059669);       // Emerald 600
  static const Color lightNav = Color(0xF5FFFFFF);           // Translucent white nav

  // ── 4. Decorative & Transparent Overlays ───────────────────────────────────
  static const Color decoGold12 = Color(0x26F4EC36);         // #F4EC36 at 15%
  static const Color decoGold02 = Color(0x08F4EC36);         // #F4EC36 at 3%
  static const Color decoGold03 = Color(0x0DF4EC36);         // #F4EC36 at 5%
  static const Color decoYellow12 = Color(0x26F4EC36);       // #F4EC36 at 15%
  static const Color overlayDark = Color(0xA603080C);

  // ── Backward-compatible Dashboard Badges ───────────────────────────────────
  static const Color badgeInactiveBg = Color(0x26F4EC36);    // Translucent yellow pill
  static const Color badgeInactiveText = Color(0xFFF4EC36);  // Yellow text
}
