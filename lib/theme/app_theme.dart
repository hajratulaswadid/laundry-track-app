import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Clean Modern Laundry Track Palette (Blue + Crisp White + Emerald)
  static const Color bgLight = Color(0xFFF6F9FE);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardHighlight = Color(0xFFF1F5FB);
  static const Color borderLight = Color(0xFFE6EDF6);

  // Backward compatibility aliases
  static const Color bgDark = bgLight;
  static const Color surfaceDark = surfaceLight;
  static const Color cardDark = cardLight;
  static const Color borderDark = borderLight;

  // Primary Brand Colors (Laundry Track Clean Blue)
  static const Color primary = Color(0xFF2575E6);
  static const Color primaryLight = Color(0xFF3B8DF2);
  static const Color primarySoft = Color(0xFFEAF3FF);

  // Semantic Accent Colors
  static const Color cyanAccent = Color(0xFF2575E6);
  static const Color cyanSoft = Color(0xFFEAF3FF);
  static const Color mintAccent = Color(0xFF16A37A); // Emerald Green (Selesai)
  static const Color mintSoft = Color(0xFFE6F8F2);
  static const Color amberAccent = Color(0xFFF59E0B);
  static const Color amberSoft = Color(0xFFFFF7E6);
  static const Color purpleAccent = Color(0xFF7C3AED);
  static const Color purpleSoft = Color(0xFFF3EEFF);
  static const Color roseAccent = Color(0xFFE5484D);
  static const Color roseSoft = Color(0xFFFFF0F0);

  // Typography Colors
  static const Color textMain = Color(0xFF111827);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textSub = Color(0xFF9CA3AF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF3483F5), Color(0xFF1E6AD9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expressGradient = LinearGradient(
    colors: [Color(0xFF3B8DF2), Color(0xFF2575E6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient mintGradient = LinearGradient(
    colors: [Color(0xFF22B88A), Color(0xFF16A37A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: bgLight,
      primaryColor: primary,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: mintAccent,
        surface: surfaceLight,
        error: roseAccent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceLight,
        foregroundColor: textMain,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: textMain,
        ),
        iconTheme: const IconThemeData(color: textMain, size: 22),
      ),
      cardTheme: CardThemeData(
        color: surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderLight),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderLight,
        thickness: 1,
      ),
    );
  }

  static ThemeData get darkTheme => lightTheme;
}

class ResponsiveMobileFrame extends StatelessWidget {
  final Widget child;

  const ResponsiveMobileFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 460),
        decoration: BoxDecoration(
          color: AppTheme.bgLight,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 30,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
