// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';

enum AppThemeMode {
  // Light/Soft Themes
  cream,      // Cream & Peach - Soft and warm
  marble,     // Marble White & Gold - Luxury light
  silver,     // Silver & Cyan - Metallic light
  pastel,     // Pastel Dreams - Soft multi-color
  pearl,      // NEW: Pearl White & Pink - Soft luxury
  lavender,   // NEW: Lavender Mist - Soft purple

  // Default/Medium Themes
  midnight,   // Default - Dark Blue/Black
  sunset,     // Orange/Pink gradient
  ocean,      // Cyan/Deep Blue gradient
  forest,     // Green/Dark gradient
  hologram,   // NEW: Holographic Futuristic

  // Dark/Dramatic Themes
  neon,       // Purple/Pink neon gradient
  aurora,     // Blue/Green/Purple aurora gradient
  crimson,    // Red/Black cyberpunk gradient
  cosmic,     // Purple/Blue space gradient
  obsidian,   // Pure Black & Gold - Ultra luxury
  carbon,     // Dark Grey & Electric Blue - Carbon fiber
  chocolate,  // Rich Brown & Copper - Warm dark
  slate,      // Slate Grey & Rose Gold - Modern dark
  jetBlack,   // NEW: Jet Black & Gold - Ultimate luxury
  voidPurple, // NEW: Deep Void Purple - Pure dark
  matrix,     // NEW: Matrix Green - Cyberpunk dark
  phantom,    // NEW: Phantom Grey - Stealth mode
}

class AppTheme {
  final String name;
  final List<Color> backgroundGradient;
  final List<Color> cardGradient;
  final List<Color> accentGradient;
  final List<Color> buttonGradient;
  final Color primaryText;
  final Color secondaryText;
  final Color iconColor;
  final Color accentColor;

  const AppTheme({
    required this.name,
    required this.backgroundGradient,
    required this.cardGradient,
    required this.accentGradient,
    required this.buttonGradient,
    required this.primaryText,
    required this.secondaryText,
    required this.iconColor,
    required this.accentColor,
  });

  // ========== LIGHT/SOFT THEMES ==========

  // Cream & Peach Theme - Warm and inviting
  static const AppTheme cream = AppTheme(
    name: 'Cream Dream',
    backgroundGradient: [Color(0xFFFFF8E7), Color(0xFFFFE5B4)],
    cardGradient: [Color(0xFFFFFAF0), Color(0xFFFFEBCD)],
    accentGradient: [Color(0xFFFF9A76), Color(0xFFFFB88C)],
    buttonGradient: [Color(0xFFFF9A76), Color(0xFFFFB88C)],
    primaryText: Color(0xFF2C2416),
    secondaryText: Color(0xFF8B7355),
    iconColor: Color(0xFFD2691E),
    accentColor: Color(0xFFFF9A76),
  );

  // Marble White & Gold Theme - Luxury light theme
  static const AppTheme marble = AppTheme(
    name: 'Marble Luxe',
    backgroundGradient: [Color(0xFFF5F5F5), Color(0xFFE8E8E8)],
    cardGradient: [Color(0xFFFFFFFF), Color(0xFFF0F0F0)],
    accentGradient: [Color(0xFFFFD700), Color(0xFFDAA520), Color(0xFFB8860B)],
    buttonGradient: [Color(0xFFFFD700), Color(0xFFDAA520)],
    primaryText: Color(0xFF1A1A1A),
    secondaryText: Color(0xFF666666),
    iconColor: Color(0xFFDAA520),
    accentColor: Color(0xFFFFD700),
  );

  // Silver & Cyan Theme - Chrome metallic light
  static const AppTheme silver = AppTheme(
    name: 'Silver Chrome',
    backgroundGradient: [Color(0xFFE8F4F8), Color(0xFFD4E4E9)],
    cardGradient: [Color(0xFFF5FAFB), Color(0xFFE3EDEF)],
    accentGradient: [Color(0xFF00CED1), Color(0xFF40E0D0), Color(0xFF48D1CC)],
    buttonGradient: [Color(0xFF00CED1), Color(0xFF40E0D0)],
    primaryText: Color(0xFF1C2833),
    secondaryText: Color(0xFF5D6D7E),
    iconColor: Color(0xFF17A2B8),
    accentColor: Color(0xFF00CED1),
  );

  // Pastel Dreams Theme - Soft multi-color
  static const AppTheme pastel = AppTheme(
    name: 'Pastel Dreams',
    backgroundGradient: [Color(0xFFE8F5E9), Color(0xFFFFE0F7)],
    cardGradient: [Color(0xFFF1F8E9), Color(0xFFFFF0F5)],
    accentGradient: [Color(0xFFB39DDB), Color(0xFF9FA8DA), Color(0xFF81C784)],
    buttonGradient: [Color(0xFFB39DDB), Color(0xFF81C784)],
    primaryText: Color(0xFF263238),
    secondaryText: Color(0xFF546E7A),
    iconColor: Color(0xFF7E57C2),
    accentColor: Color(0xFFB39DDB),
  );

  // NEW: Pearl White & Pink - Soft luxury with iridescent feel
  static const AppTheme pearl = AppTheme(
    name: 'Pearl Iridescent',
    backgroundGradient: [Color(0xFFFFF5F7), Color(0xFFFFE5EC)],
    cardGradient: [Color(0xFFFFFFFF), Color(0xFFFFF0F5)],
    accentGradient: [Color(0xFFFFB3D9), Color(0xFFFF8CC6), Color(0xFFFFAACC)],
    buttonGradient: [Color(0xFFFFB3D9), Color(0xFFFF8CC6)],
    primaryText: Color(0xFF2D1B2E),
    secondaryText: Color(0xFF8B6B8F),
    iconColor: Color(0xFFFF8CC6),
    accentColor: Color(0xFFFFB3D9),
  );

  // NEW: Lavender Mist - Soft purple dream
  static const AppTheme lavender = AppTheme(
    name: 'Lavender Mist',
    backgroundGradient: [Color(0xFFF3E5F5), Color(0xFFE1BEE7)],
    cardGradient: [Color(0xFFFAF5FF), Color(0xFFF3E5F5)],
    accentGradient: [Color(0xFFBA68C8), Color(0xFFAB47BC), Color(0xFF9C27B0)],
    buttonGradient: [Color(0xFFBA68C8), Color(0xFFAB47BC)],
    primaryText: Color(0xFF4A148C),
    secondaryText: Color(0xFF7B1FA2),
    iconColor: Color(0xFFBA68C8),
    accentColor: Color(0xFFBA68C8),
  );

  // ========== DEFAULT/MEDIUM THEMES ==========

  // Midnight Theme (Default - Current theme)
  static const AppTheme midnight = AppTheme(
    name: 'Midnight Galaxy',
    backgroundGradient: [Color(0xFF142861), Color(0xFF000000)],
    cardGradient: [Color(0xFF1E2A78), Color(0xFF0D0D0D)],
    accentGradient: [Color(0xFFFFD700), Color(0xFF8A2BE2)],
    buttonGradient: [Color(0xFFFFD700), Color(0xFF8A2BE2)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFB0B0B0),
    iconColor: Colors.white70,
    accentColor: Color(0xFFFFD700),
  );

  // Sunset Theme
  static const AppTheme sunset = AppTheme(
    name: 'Sunset Blaze',
    backgroundGradient: [Color(0xFF6B1B47), Color(0xFF1A0505)],
    cardGradient: [Color(0xFF8B2550), Color(0xFF2A0A0A)],
    accentGradient: [Color(0xFFFF6B35), Color(0xFFFF1493)],
    buttonGradient: [Color(0xFFFF8C42), Color(0xFFFF1493)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFFFB4A8),
    iconColor: Color(0xFFFFB4A8),
    accentColor: Color(0xFFFF6B35),
  );

  // Ocean Theme
  static const AppTheme ocean = AppTheme(
    name: 'Ocean Depths',
    backgroundGradient: [Color(0xFF0A3D62), Color(0xFF000814)],
    cardGradient: [Color(0xFF1B4F72), Color(0xFF0D1321)],
    accentGradient: [Color(0xFF00D9FF), Color(0xFF1E90FF)],
    buttonGradient: [Color(0xFF00CED1), Color(0xFF1E90FF)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFADD8E6),
    iconColor: Color(0xFF87CEEB),
    accentColor: Color(0xFF00D9FF),
  );

  // Forest Theme
  static const AppTheme forest = AppTheme(
    name: 'Emerald Forest',
    backgroundGradient: [Color(0xFF1B4332), Color(0xFF081C15)],
    cardGradient: [Color(0xFF2D6A4F), Color(0xFF0F2418)],
    accentGradient: [Color(0xFF52B788), Color(0xFF95D5B2)],
    buttonGradient: [Color(0xFF40916C), Color(0xFF52B788)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFB7E4C7),
    iconColor: Color(0xFF95D5B2),
    accentColor: Color(0xFF52B788),
  );

  // NEW: Holographic Futuristic - Rainbow metallic medium theme
  static const AppTheme hologram = AppTheme(
    name: 'Holographic',
    backgroundGradient: [Color(0xFF1A4D6D), Color(0xFF2A1A5E)],
    cardGradient: [Color(0xFF2D5F7D), Color(0xFF3D2A7E)],
    accentGradient: [Color(0xFF00F5FF), Color(0xFFFF00FF), Color(0xFFFFD700)],
    buttonGradient: [Color(0xFF00F5FF), Color(0xFFFF00FF)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFB8E6FF),
    iconColor: Color(0xFF00F5FF),
    accentColor: Color(0xFF00F5FF),
  );

  // ========== DARK/DRAMATIC THEMES ==========

  // Neon Nights Theme
  static const AppTheme neon = AppTheme(
    name: 'Neon Nights',
    backgroundGradient: [Color(0xFF2D1B69), Color(0xFF0A0015)],
    cardGradient: [Color(0xFF4A2C7D), Color(0xFF1A0B2E)],
    accentGradient: [Color(0xFFFF00FF), Color(0xFF00FFFF)],
    buttonGradient: [Color(0xFFFF00FF), Color(0xFF00FFFF)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFD8B5FF),
    iconColor: Color(0xFFFF00FF),
    accentColor: Color(0xFFFF00FF),
  );

  // Aurora Borealis Theme
  static const AppTheme aurora = AppTheme(
    name: 'Aurora Borealis',
    backgroundGradient: [Color(0xFF1A237E), Color(0xFF000051)],
    cardGradient: [Color(0xFF283593), Color(0xFF0D1B3E)],
    accentGradient: [Color(0xFF00E5FF), Color(0xFF76FF03), Color(0xFFE040FB)],
    buttonGradient: [Color(0xFF00E5FF), Color(0xFF76FF03)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFB3E5FC),
    iconColor: Color(0xFF00E5FF),
    accentColor: Color(0xFF00E5FF),
  );

  // Crimson Cyberpunk Theme
  static const AppTheme crimson = AppTheme(
    name: 'Crimson Cyberpunk',
    backgroundGradient: [Color(0xFF1A0000), Color(0xFF000000)],
    cardGradient: [Color(0xFF330000), Color(0xFF0D0000)],
    accentGradient: [Color(0xFFFF0844), Color(0xFFFFB199)],
    buttonGradient: [Color(0xFFFF0844), Color(0xFFFF6B9D)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFFF9999),
    iconColor: Color(0xFFFF0844),
    accentColor: Color(0xFFFF0844),
  );

  // Cosmic Void Theme
  static const AppTheme cosmic = AppTheme(
    name: 'Cosmic Void',
    backgroundGradient: [Color(0xFF1B0034), Color(0xFF000000)],
    cardGradient: [Color(0xFF2E1A47), Color(0xFF0F0518)],
    accentGradient: [Color(0xFF9D50BB), Color(0xFF6E48AA), Color(0xFF4834DF)],
    buttonGradient: [Color(0xFF9D50BB), Color(0xFF4834DF)],
    primaryText: Colors.white,
    secondaryText: Color(0xFFD4A5FF),
    iconColor: Color(0xFF9D50BB),
    accentColor: Color(0xFF9D50BB),
  );

  // Obsidian Gold Theme - Pure black with luxury gold
  static const AppTheme obsidian = AppTheme(
    name: 'Obsidian Gold',
    backgroundGradient: [Color(0xFF000000), Color(0xFF000000)],
    cardGradient: [Color(0xFF0A0A0A), Color(0xFF050505)],
    accentGradient: [Color(0xFFFFD700), Color(0xFFFFE55C), Color(0xFFFFC800)],
    buttonGradient: [Color(0xFFFFD700), Color(0xFFFFC800)],
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFC0C0C0),
    iconColor: Color(0xFFFFD700),
    accentColor: Color(0xFFFFD700),
  );

  // Carbon Fiber Theme - Dark grey with electric blue
  static const AppTheme carbon = AppTheme(
    name: 'Carbon Fiber',
    backgroundGradient: [Color(0xFF1C1C1C), Color(0xFF0A0A0A)],
    cardGradient: [Color(0xFF2A2A2A), Color(0xFF141414)],
    accentGradient: [Color(0xFF00D4FF), Color(0xFF0099CC), Color(0xFF0077FF)],
    buttonGradient: [Color(0xFF00D4FF), Color(0xFF0077FF)],
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFB0B0B0),
    iconColor: Color(0xFF00D4FF),
    accentColor: Color(0xFF00D4FF),
  );

  // Chocolate Copper Theme - Rich brown with copper accents
  static const AppTheme chocolate = AppTheme(
    name: 'Chocolate Luxe',
    backgroundGradient: [Color(0xFF3E2723), Color(0xFF1A0F0A)],
    cardGradient: [Color(0xFF4E342E), Color(0xFF2C1810)],
    accentGradient: [Color(0xFFCD7F32), Color(0xFFE8A160), Color(0xFFB87333)],
    buttonGradient: [Color(0xFFCD7F32), Color(0xFFB87333)],
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFD7CCC8),
    iconColor: Color(0xFFCD7F32),
    accentColor: Color(0xFFCD7F32),
  );

  // Slate Rose Theme - Slate grey with rose gold
  static const AppTheme slate = AppTheme(
    name: 'Slate Rose',
    backgroundGradient: [Color(0xFF263238), Color(0xFF0F1419)],
    cardGradient: [Color(0xFF37474F), Color(0xFF1C252B)],
    accentGradient: [Color(0xFFE6A8A2), Color(0xFFB76E79), Color(0xFF9B6A6C)],
    buttonGradient: [Color(0xFFE6A8A2), Color(0xFFB76E79)],
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFB0BEC5),
    iconColor: Color(0xFFE6A8A2),
    accentColor: Color(0xFFE6A8A2),
  );

  // NEW: Jet Black & Gold - Ultimate luxury with deep black and rich gold
  static const AppTheme jetBlack = AppTheme(
    name: 'Jet Black Gold',
    backgroundGradient: [Color(0xFF000000), Color(0xFF0D0806)],
    cardGradient: [Color(0xFF0A0A0A), Color(0xFF1A1410)],
    accentGradient: [Color(0xFFFFD700), Color(0xFFB8860B), Color(0xFF8B6914)],
    buttonGradient: [Color(0xFFFFD700), Color(0xFFB8860B)],
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFD4AF37),
    iconColor: Color(0xFFFFD700),
    accentColor: Color(0xFFFFD700),
  );

  // NEW: Deep Void Purple - Pure dark with royal purple
  static const AppTheme voidPurple = AppTheme(
    name: 'Void Purple',
    backgroundGradient: [Color(0xFF0A0012), Color(0xFF000000)],
    cardGradient: [Color(0xFF150020), Color(0xFF0A0010)],
    accentGradient: [Color(0xFF9333EA), Color(0xFF7C3AED), Color(0xFF6B21A8)],
    buttonGradient: [Color(0xFF9333EA), Color(0xFF7C3AED)],
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFBFA3D9),
    iconColor: Color(0xFF9333EA),
    accentColor: Color(0xFF9333EA),
  );

  // NEW: Matrix Green - Cyberpunk dark with neon green
  static const AppTheme matrix = AppTheme(
    name: 'Matrix Code',
    backgroundGradient: [Color(0xFF001A00), Color(0xFF000000)],
    cardGradient: [Color(0xFF002600), Color(0xFF001200)],
    accentGradient: [Color(0xFF00FF41), Color(0xFF00E838), Color(0xFF00D632)],
    buttonGradient: [Color(0xFF00FF41), Color(0xFF00E838)],
    primaryText: Color(0xFF00FF41),
    secondaryText: Color(0xFF6BFF8A),
    iconColor: Color(0xFF00FF41),
    accentColor: Color(0xFF00FF41),
  );

  // NEW: Phantom Grey - Stealth mode with silver accents
  static const AppTheme phantom = AppTheme(
    name: 'Phantom Stealth',
    backgroundGradient: [Color(0xFF1A1D23), Color(0xFF0F1014)],
    cardGradient: [Color(0xFF252932), Color(0xFF181B20)],
    accentGradient: [Color(0xFFC0C0C0), Color(0xFFA8A8A8), Color(0xFF909090)],
    buttonGradient: [Color(0xFFC0C0C0), Color(0xFFA8A8A8)],
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFB8B8B8),
    iconColor: Color(0xFFC0C0C0),
    accentColor: Color(0xFFC0C0C0),
  );

  static AppTheme fromMode(AppThemeMode mode) {
    switch (mode) {
    // Light/Soft Themes
      case AppThemeMode.cream:
        return cream;
      case AppThemeMode.marble:
        return marble;
      case AppThemeMode.silver:
        return silver;
      case AppThemeMode.pastel:
        return pastel;
      case AppThemeMode.pearl:
        return pearl;
      case AppThemeMode.lavender:
        return lavender;
    // Default/Medium Themes
      case AppThemeMode.midnight:
        return midnight;
      case AppThemeMode.sunset:
        return sunset;
      case AppThemeMode.ocean:
        return ocean;
      case AppThemeMode.forest:
        return forest;
      case AppThemeMode.hologram:
        return hologram;
    // Dark/Dramatic Themes
      case AppThemeMode.neon:
        return neon;
      case AppThemeMode.aurora:
        return aurora;
      case AppThemeMode.crimson:
        return crimson;
      case AppThemeMode.cosmic:
        return cosmic;
      case AppThemeMode.obsidian:
        return obsidian;
      case AppThemeMode.carbon:
        return carbon;
      case AppThemeMode.chocolate:
        return chocolate;
      case AppThemeMode.slate:
        return slate;
      case AppThemeMode.jetBlack:
        return jetBlack;
      case AppThemeMode.voidPurple:
        return voidPurple;
      case AppThemeMode.matrix:
        return matrix;
      case AppThemeMode.phantom:
        return phantom;
    }
  }
}