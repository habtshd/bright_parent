import 'package:flutter/material.dart';

/// Redesigned Brightside Parent Dashboard Color System
/// Extracted from the HTML prototype, including both Dark and Light themes.
class AppColors {
  // ── 1. The 5 Core Brand Colors ─────────────────────────────────────────────
  static const Color darkCanvas = Color(0xFF111418);    // #111418 Dark canvas
  static const Color darkCard = Color(0xFF1C2228);      // #1C2228 Card surface
  static const Color brandYellow = Color(0xFFF2C955);   // #F2C955 Brightside yellow
  static const Color primaryText = Color(0xFFF4F5F3);   // #F4F5F3 Primary text
  static const Color brandGreen = Color(0xFF7ED0A1);    // #7ED0A1 Success green

  // ── Common Semantic Aliases ────────────────────────────────────────────────
  static const Color accent = Color(0xFFF2C955);        // #F2C955 Brightside yellow
  static const Color accentInk = Color(0xFF32291A);     // #32291A Yellow text / ink
  static const Color accentLight = Color(0xFFFDE89A);   // Glow / highlight
  static const Color accentDark = Color(0xFFE4B842);    // Light theme yellow

  static const Color success = Color(0xFF7ED0A1);       // #7ED0A1 Success green
  static const Color sage = Color(0xFFC0D4C2);          // #C0D4C2 Sage green
  static const Color info = Color(0xFF06B6D4);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // ── 2. Dark Theme (--bg, --surface, etc.) ──────────────────────────────────
  static const Color darkBg = Color(0xFF111418);             // --bg: #111418
  static const Color darkBg2 = Color(0xFF15191E);            // --bg2: #15191E
  static const Color darkSurface = Color(0xFF1C2228);        // --surface: #1C2228 (Card)
  static const Color darkSurface2 = Color(0xFF232A31);       // --surface2: #232A31 (Raised card)
  static const Color darkSurface3 = Color(0xFF292F37);       // --surface3: #292F37 (Elevated)
  static const Color darkSurfaceSubtle = Color(0xFF15191E);  // Secondary BG / Insets
  static const Color darkBorder = Color(0xFF303840);         // --border: #303840

  static const Color darkTextPrimary = Color(0xFFF4F5F3);    // --text: #F4F5F3
  static const Color darkTextSecondary = Color(0xFF9FA9B3);  // --muted: #9FA9B3
  static const Color darkTextMuted = Color(0xFF737E88);      // --quiet: #737E88

  static const Color darkHero = Color(0xFF26281F);           // --hero: #26281F
  static const Color darkHeroBorder = Color(0xFF3B3B30);     // --heroBorder: #3B3B30
  static const Color darkNav = Color(0xF5161A1F);            // --nav: rgba(22, 26, 31, 0.96)

  // ── 3. Light Theme (--bg, --surface, etc.) ─────────────────────────────────
  static const Color lightBg = Color(0xFFF8F8F4);            // --bg: #F8F8F4
  static const Color lightBg2 = Color(0xFFF2F4EF);           // --bg2: #F2F4EF
  static const Color lightSurface = Color(0xFFFFFFFF);       // --surface: #FFFFFF (Card)
  static const Color lightSurface2 = Color(0xFFF2F3EF);      // --surface2: #F2F3EF (Raised card)
  static const Color lightSurface3 = Color(0xFFE8ECE6);      // --surface3: #E8ECE6 (Elevated)
  static const Color lightSurfaceSubtle = Color(0xFFF2F4EF); // Secondary BG / Insets
  static const Color lightBorder = Color(0xFFE4E8E1);        // --border: #E4E8E1

  static const Color lightTextPrimary = Color(0xFF222927);   // --text: #222927
  static const Color lightTextSecondary = Color(0xFF64716B); // --muted: #64716B
  static const Color lightTextMuted = Color(0xFF77847E);     // --quiet: #77847E

  static const Color lightAccent = Color(0xFFE4B842);        // --accent: #E4B842
  static const Color lightAccentInk = Color(0xFF302819);     // --accentInk: #302819
  static const Color lightHero = Color(0xFFF2F2DD);          // --hero: #F2F2DD
  static const Color lightHeroBorder = Color(0xFFE9E8CA);    // --heroBorder: #E9E8CA
  static const Color lightSage = Color(0xFF577C5E);          // --sage: #577C5E
  static const Color lightSuccess = Color(0xFF357955);       // --green: #357955
  static const Color lightNav = Color(0xF5FFFFFF);           // --nav: rgba(255, 255, 255, 0.96)

  // ── 4. Decorative & Transparent Overlays ───────────────────────────────────
  static const Color decoGold12 = Color(0x1FDCB270);         // rgba(220, 198, 112, .12)
  static const Color decoGold02 = Color(0x06DDCA7D);         // rgba(221, 202, 125, .022)
  static const Color decoGold03 = Color(0x09DDCA7D);         // rgba(221, 202, 125, .035)
  static const Color decoYellow12 = Color(0x1FE5BC4A);       // rgba(229, 188, 74, .12)
  static const Color overlayDark = Color(0xA603080C);        // rgba(3, 8, 12, .65)

  // ── Backward-compatible Dashboard Badges ───────────────────────────────────
  static const Color badgeInactiveBg = Color(0x1FF2C955);    // Translucent yellow pill
  static const Color badgeInactiveText = Color(0xFFF2C955);  // Yellow text
}
