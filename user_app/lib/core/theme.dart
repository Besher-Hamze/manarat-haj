import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ManaratTheme {
  static const forest = Color(0xFF0F5C4C);
  static const forestDark = Color(0xFF083D33);
  static const forestMid = Color(0xFF157A66);
  static const gold = Color(0xFFB8860B);
  static const goldSoft = Color(0xFFF3D27A);
  static const cream = Color(0xFFF3F6F5);
  static const ink = Color(0xFF111827);
  static const mute = Color(0xFF4B5563);
  static const line = Color(0xFFE5E7EB);

  static ThemeData light() {
    final cairo = GoogleFonts.cairoTextTheme().apply(bodyColor: ink, displayColor: ink);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: forest,
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFD1FAE5),
        onPrimaryContainer: forestDark,
        secondary: forestDark,
        onSecondary: Colors.white,
        surface: Colors.white,
        onSurface: ink,
        error: Color(0xFFB91C1C),
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: cream,
      canvasColor: cream,
      textTheme: cairo,
      appBarTheme: AppBarTheme(
        backgroundColor: forestDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 8,
        shadowColor: Colors.black26,
        indicatorColor: const Color(0xFFD1FAE5),
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? forest : mute,
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((s) => GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: s.contains(WidgetState.selected) ? forest : mute,
            )),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: forest,
        foregroundColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: forest,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF9CA3AF),
          disabledForegroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          minimumSize: const Size(88, 48),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: forest,
          side: const BorderSide(color: forest, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          minimumSize: const Size(88, 44),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: forest,
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w800),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? forest : Colors.white),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: forest),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: forestDark,
        contentTextStyle: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.w700),
        behavior: SnackBarBehavior.floating,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: forest,
        titleTextStyle: GoogleFonts.cairo(color: ink, fontWeight: FontWeight.w800, fontSize: 16),
        subtitleTextStyle: GoogleFonts.cairo(color: mute, fontSize: 13),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: forest,
        labelStyle: GoogleFonts.cairo(color: ink, fontWeight: FontWeight.w700),
        secondaryLabelStyle: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: GoogleFonts.cairo(color: mute),
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF9CA3AF)),
        prefixIconColor: forest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: forest, width: 1.6)),
      ),
    );
  }
}
