import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Mode Light Minimalist & Modern (Clean White & Slate)
  static const Color bgLight = Color(0xFFF8FAFC); // Slate-50 crisp background
  static const Color surfaceLight = Color(0xFFFFFFFF); // Pure White cards
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardHighlight = Color(0xFFF1F5F9); // Slate-100 subtle container
  static const Color borderLight = Color(0xFFE2E8F0); // Slate-200 border

  // Backward compatibility alias so all views render cleanly in Light Mode
  static const Color bgDark = bgLight;
  static const Color surfaceDark = surfaceLight;
  static const Color cardDark = cardLight;
  static const Color borderDark = borderLight;

  // Primary Brand Colors (Vibrant Royal Indigo / Sapphire)
  static const Color primary = Color(0xFF2563EB); // Vibrant Blue
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color primarySoft = Color(0xFFEFF6FF); // Soft Blue-50

  // Semantic Accent Colors
  static const Color cyanAccent = Color(0xFF0284C7); // Sky Blue
  static const Color cyanSoft = Color(0xFFF0F9FF);
  static const Color mintAccent = Color(0xFF059669); // Emerald Green
  static const Color mintSoft = Color(0xFFECFDF5);
  static const Color amberAccent = Color(0xFFD97706); // Warm Amber
  static const Color amberSoft = Color(0xFFFFFBEB);
  static const Color roseAccent = Color(0xFFDC2626); // Crimson Red
  static const Color roseSoft = Color(0xFFFEF2F2);

  // Typography Colors
  static const Color textMain = Color(0xFF0F172A); // Slate-900 (High contrast)
  static const Color textMuted = Color(0xFF64748B); // Slate-500
  static const Color textSub = Color(0xFF94A3B8); // Slate-400

  // Gradients for Light Mode
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expressGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient mintGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF047857)],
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
        secondary: cyanAccent,
        surface: surfaceLight,
        error: roseAccent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceLight,
        foregroundColor: textMain,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: textMain,
        ),
        iconTheme: const IconThemeData(color: textMain),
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

  // Alias lightTheme for darkTheme call in main.dart
  static ThemeData get darkTheme => lightTheme;
}

// Widget Penjaga Layar Mobile (Responsive Wrapper)
// Mencegah tampilan melebar di layar monitor/laptop (seperti pada screenshot browser)
class ResponsiveMobileFrame extends StatelessWidget {
  final Widget child;

  const ResponsiveMobileFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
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
