import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.statusError,
        onPrimary: AppColors.textInverse,
        onSecondary: AppColors.textInverse,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: _textTheme(Brightness.light),
      appBarTheme: _appBarTheme(Brightness.light),
      cardTheme: _cardTheme(Brightness.light),
      elevatedButtonTheme: _elevatedButtonTheme(),
      outlinedButtonTheme: _outlinedButtonTheme(),
      textButtonTheme: _textButtonTheme(),
      inputDecorationTheme: _inputTheme(Brightness.light),
      dividerTheme: _dividerTheme(),
      chipTheme: _chipTheme(Brightness.light),
      floatingActionButtonTheme: _fabTheme(),
      bottomNavigationBarTheme: _bottomNavTheme(Brightness.light),
      drawerTheme: _drawerTheme(Brightness.light),
      listTileTheme: _listTileTheme(),
      switchTheme: _switchTheme(),
      checkboxTheme: _checkboxTheme(),
      tabBarTheme: _tabBarTheme(Brightness.light),
      snackBarTheme: _snackBarTheme(),
      dialogTheme: _dialogTheme(Brightness.light),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.black,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentLight,
        secondary: AppColors.accent,
        surface: Colors.black,
        error: AppColors.statusError,
        onPrimary: AppColors.textPrimary,
        onSecondary: AppColors.textInverse,
        onSurface: AppColors.textInverse,
        onError: AppColors.textInverse,
      ),
      textTheme: _textTheme(Brightness.dark),
      appBarTheme: _appBarTheme(Brightness.dark),
      cardTheme: _cardTheme(Brightness.dark),
      elevatedButtonTheme: _elevatedButtonTheme(),
      outlinedButtonTheme: _outlinedButtonTheme(),
      textButtonTheme: _textButtonTheme(),
      inputDecorationTheme: _inputTheme(Brightness.dark),
      dividerTheme: _dividerTheme(),
      chipTheme: _chipTheme(Brightness.dark),
      floatingActionButtonTheme: _fabTheme(),
      bottomNavigationBarTheme: _bottomNavTheme(Brightness.dark),
      drawerTheme: _drawerTheme(Brightness.dark),
      listTileTheme: _listTileTheme(),
      switchTheme: _switchTheme(),
      checkboxTheme: _checkboxTheme(),
      tabBarTheme: _tabBarTheme(Brightness.dark),
      snackBarTheme: _snackBarTheme(),
      dialogTheme: _dialogTheme(Brightness.dark),
    );
  }

  // Helper methods to share styles
  static TextTheme _textTheme(Brightness b) {
    final base = b == Brightness.light
        ? ThemeData.light().textTheme
        : ThemeData.dark().textTheme;
    
    // High contrast black for light mode, white for dark mode
    final color = b == Brightness.light ? Colors.black : Colors.white;
    final secondary = b == Brightness.light ? const Color(0xFF111111) : Colors.white70;
    final muted = b == Brightness.light ? const Color(0xFF444444) : Colors.white54;
    final fallback = const ['Noto Sans Tamil', 'sans-serif'];

    return GoogleFonts.poppinsTextTheme(base).copyWith(
      displayLarge: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.5,
      ).copyWith(fontFamilyFallback: fallback),
      displayMedium: GoogleFonts.poppins(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.5,
      ).copyWith(fontFamilyFallback: fallback),
      headlineLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: color,
      ).copyWith(fontFamilyFallback: fallback),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color,
      ).copyWith(fontFamilyFallback: fallback),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color,
      ).copyWith(fontFamilyFallback: fallback),
      titleLarge: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color,
      ).copyWith(fontFamilyFallback: fallback),
      titleMedium: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: color,
      ).copyWith(fontFamilyFallback: fallback),
      titleSmall: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: secondary,
      ).copyWith(fontFamilyFallback: fallback),
      bodyLarge: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color,
      ).copyWith(fontFamilyFallback: fallback),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: secondary,
      ).copyWith(fontFamilyFallback: fallback),
      bodySmall: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: muted,
      ).copyWith(fontFamilyFallback: fallback),
      labelLarge: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 0.5,
      ).copyWith(fontFamilyFallback: fallback),
      labelSmall: GoogleFonts.poppins(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: muted,
        letterSpacing: 1,
      ).copyWith(fontFamilyFallback: fallback),
    );
  }

  static AppBarTheme _appBarTheme(Brightness b) {
    final bg = b == Brightness.light ? AppColors.surface : AppColors.grey900;
    final fg = b == Brightness.light ? AppColors.textPrimary : Colors.white;
    return AppBarTheme(
      backgroundColor: bg,
      foregroundColor: fg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: fg,
      ),
      iconTheme: IconThemeData(color: fg, size: 24),
      surfaceTintColor: Colors.transparent,
    );
  }

  static CardThemeData _cardTheme(Brightness b) {
    return CardThemeData(
      color: b == Brightness.light ? Colors.white : AppColors.grey800,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: b == Brightness.light ? AppColors.grey300 : AppColors.grey700,
          width: 1.5,
        ),
      ),
    );
  }

  static InputDecorationTheme _inputTheme(Brightness b) {
    final fill = b == Brightness.light ? Colors.white : AppColors.grey800;
    final secondary =
        b == Brightness.light ? AppColors.textSecondary : Colors.white70;
    final border =
        b == Brightness.light ? AppColors.grey200 : AppColors.grey700;

    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.statusError),
      ),
      labelStyle: GoogleFonts.poppins(fontSize: 13, color: secondary),
      floatingLabelStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: b == Brightness.light ? AppColors.primary : AppColors.accentLight,
          fontWeight: FontWeight.w600),
      hintStyle: GoogleFonts.poppins(fontSize: 13, color: secondary.withOpacity(0.5)),
    );
  }

  static ElevatedButtonThemeData _elevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtonTheme() {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static TextButtonThemeData _textButtonTheme() {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        textStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }

  static DividerThemeData _dividerTheme() => const DividerThemeData(
      color: AppColors.divider, thickness: 1, space: 1);

  static ChipThemeData _chipTheme(Brightness b) => ChipThemeData(
        backgroundColor: b == Brightness.light ? AppColors.grey100 : AppColors.grey700,
        selectedColor: AppColors.primary,
        labelStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: b == Brightness.light ? AppColors.textPrimary : Colors.white),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      );

  static FloatingActionButtonThemeData _fabTheme() =>
      const FloatingActionButtonThemeData(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textInverse,
          elevation: 4,
          shape: CircleBorder());

  static BottomNavigationBarThemeData _bottomNavTheme(Brightness b) =>
      BottomNavigationBarThemeData(
        backgroundColor: b == Brightness.light ? AppColors.surface : AppColors.grey900,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey400,
        elevation: 0,
        selectedLabelStyle:
            GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
      );

  static DrawerThemeData _drawerTheme(Brightness b) => DrawerThemeData(
        backgroundColor: b == Brightness.light ? AppColors.surface : AppColors.grey800,
        width: 300,
        elevation: 0,
      );

  static ListTileThemeData _listTileTheme() => ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );

  static SwitchThemeData _switchTheme() => SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return AppColors.grey300;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.grey700;
          return AppColors.grey200;
        }),
      );

  static CheckboxThemeData _checkboxTheme() => CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.textInverse),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      );

  static TabBarThemeData _tabBarTheme(Brightness b) => TabBarThemeData(
        labelColor: b == Brightness.light ? AppColors.primary : AppColors.accentLight,
        unselectedLabelColor: AppColors.grey500,
        indicatorColor: b == Brightness.light ? AppColors.primary : AppColors.accentLight,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
      );

  static SnackBarThemeData _snackBarTheme() => SnackBarThemeData(
        backgroundColor: AppColors.grey900,
        contentTextStyle:
            GoogleFonts.poppins(fontSize: 13, color: AppColors.textInverse),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      );

  static DialogThemeData _dialogTheme(Brightness b) => DialogThemeData(
        backgroundColor: b == Brightness.light ? AppColors.surface : AppColors.grey800,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: b == Brightness.light ? AppColors.textPrimary : Colors.white),
        contentTextStyle: GoogleFonts.poppins(
            fontSize: 14,
            color: b == Brightness.light ? AppColors.textSecondary : Colors.white70),
      );
}
