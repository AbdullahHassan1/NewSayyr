import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  // Light Theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.backgroundColor,
    
    colorScheme: ColorScheme.light(
      primary: AppColors.primaryColor,
      secondary: AppColors.secondaryColor,
      surface: AppColors.backgroundColor,
      error: Colors.red.shade700,
      onPrimary: Colors.white,
      onSecondary: AppColors.textColor,
      onSurface: AppColors.textColor,
      onError: Colors.white,
      tertiary: AppColors.accentColor,
      outline: AppColors.borderColorLight,
    ),
    
    // Card theme
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    
    // Divider theme
    dividerTheme: DividerThemeData(
      color: AppColors.dividerColorLight,
      thickness: 1,
    ),
    
    // AppBar theme
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
        fontFamily: 'ThmanyahSerifDisplay',
        letterSpacing: 0.3,
      ),
    ),
    
    // Bottom Navigation Bar theme
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primaryColor,
      unselectedItemColor: Colors.grey.shade600,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),
    
    // Floating Action Button theme
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      elevation: 6,
    ),
    
    // Elevated Button theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: TextStyle(
          fontFamily: 'ThmanyahSans',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    ),
    
    // Text Button theme
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accentColor,
        textStyle: TextStyle(
          fontFamily: 'ThmanyahSans',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    ),
    
    // Outlined Button theme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryColor,
        side: BorderSide(color: AppColors.primaryColor, width: 2),
        padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: TextStyle(
          fontFamily: 'ThmanyahSans',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    ),
    
    // Input Decoration theme
    inputDecorationTheme: InputDecorationTheme(
      fillColor: Colors.grey.shade50,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.borderColorLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.borderColorLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade700, width: 2),
      ),
      labelStyle: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSans',
        fontSize: 14,
      ),
      hintStyle: TextStyle(
        color: Colors.grey.shade500,
        fontFamily: 'ThmanyahSans',
        fontSize: 14,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    
    // Chip theme
    chipTheme: ChipThemeData(
      backgroundColor: Colors.grey.shade100,
      selectedColor: AppColors.primaryColor.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSans',
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: TextStyle(
        color: AppColors.primaryColor,
        fontFamily: 'ThmanyahSans',
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    
    // Text Selection theme
    textSelectionTheme: TextSelectionThemeData(
      selectionColor: AppColors.accentColor.withValues(alpha: 0.3),
      selectionHandleColor: AppColors.accentColor,
      cursorColor: AppColors.primaryColor,
    ),
    
    // Icon theme
    iconTheme: IconThemeData(
      color: AppColors.textColor,
      size: 24,
    ),
    
    // Text theme
    textTheme: TextTheme(
      // Display styles - ThmanyahSerifDisplay for dramatic, elegant headings
      displayLarge: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.bold,
        fontSize: 36,
        height: 1.3,
        letterSpacing: 0.5,
      ),
      displayMedium: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.bold,
        fontSize: 32,
        height: 1.35,
        letterSpacing: 0.3,
      ),
      displaySmall: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.bold,
        fontSize: 28,
        height: 1.4,
        letterSpacing: 0.2,
      ),
      // Headline styles - ThmanyahSerifDisplay for elegant section headers
      headlineLarge: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.bold,
        fontSize: 26,
        height: 1.4,
      ),
      headlineMedium: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.w700,
        fontSize: 22,
        height: 1.4,
      ),
      headlineSmall: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.w700,
        fontSize: 20,
        height: 1.45,
      ),
      // Title styles - ThmanyahSans for modern, clean titles
      titleLarge: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.bold,
        fontSize: 18,
        height: 1.5,
      ),
      titleMedium: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.5,
      ),
      titleSmall: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.5,
      ),
      // Body styles - ThmanyahSerifText for excellent readability
      bodyLarge: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSerifText',
        fontSize: 17,
        height: 1.6,
        letterSpacing: 0.2,
      ),
      bodyMedium: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSerifText',
        fontSize: 15,
        height: 1.6,
        letterSpacing: 0.15,
      ),
      bodySmall: TextStyle(
        color: Colors.grey.shade700,
        fontFamily: 'ThmanyahSerifText',
        fontSize: 13,
        height: 1.6,
      ),
      // Label styles - ThmanyahSans for UI elements
      labelLarge: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.5,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        color: AppColors.textColor,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w500,
        fontSize: 12,
        height: 1.5,
      ),
      labelSmall: TextStyle(
        color: Colors.grey.shade600,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w500,
        fontSize: 11,
        height: 1.5,
      ),
    ),
    
    // Dialog theme
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      elevation: 24,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    
    // Bottom Sheet theme
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      elevation: 16,
    ),
    
    // Snackbar theme
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textColor,
      contentTextStyle: TextStyle(
        color: Colors.white,
        fontFamily: 'ThmanyahSans',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
  
  // Dark Theme
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryColorDark,
    scaffoldBackgroundColor: AppColors.backgroundColorDark,
    
    colorScheme: ColorScheme.dark(
      primary: AppColors.primaryColorDark,
      secondary: AppColors.secondaryColorDark,
      surface: AppColors.surfaceColorDark,
      error: Colors.red.shade400,
      onPrimary: Colors.black,
      onSecondary: AppColors.textColorDark,
      onSurface: AppColors.textColorDark,
      onError: Colors.black,
      tertiary: AppColors.accentColorDark,
      outline: AppColors.borderColorDark,
    ),
    
    // Card theme
    cardTheme: CardThemeData(
      color: AppColors.surfaceColorDark,
      elevation: 5,
      shadowColor: Colors.black.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    
    // Divider theme
    dividerTheme: DividerThemeData(
      color: AppColors.dividerColorDark,
      thickness: 1,
    ),
    
    // AppBar theme
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surfaceColorDark,
      foregroundColor: AppColors.textColorDark,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: AppColors.textColorDark),
      titleTextStyle: TextStyle(
        color: AppColors.textColorDark,
        fontSize: 22,
        fontWeight: FontWeight.bold,
        fontFamily: 'ThmanyahSerifDisplay',
        letterSpacing: 0.3,
      ),
    ),
    
    // Bottom Navigation Bar theme
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceColorDark,
      selectedItemColor: AppColors.primaryColorDark,
      unselectedItemColor: AppColors.textColorDarkSecondary,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),
    
    // Floating Action Button theme
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primaryColorDark,
      foregroundColor: Colors.black,
      elevation: 6,
    ),
    
    // Elevated Button theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryColorDark,
        foregroundColor: Colors.black,
        elevation: 5,
        padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: TextStyle(
          fontFamily: 'ThmanyahSans',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    ),
    
    // Text Button theme
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accentColorDark,
        textStyle: TextStyle(
          fontFamily: 'ThmanyahSans',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    ),
    
    // Outlined Button theme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryColorDark,
        side: BorderSide(color: AppColors.primaryColorDark, width: 2),
        padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: TextStyle(
          fontFamily: 'ThmanyahSans',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    ),
    
    // Input Decoration theme
    inputDecorationTheme: InputDecorationTheme(
      fillColor: AppColors.surfaceColorDarkElevated,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.borderColorDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.borderColorDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primaryColorDark, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade400, width: 2),
      ),
      labelStyle: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSans',
        fontSize: 14,
      ),
      hintStyle: TextStyle(
        color: AppColors.textColorDarkSecondary,
        fontFamily: 'ThmanyahSans',
        fontSize: 14,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    
    // Chip theme
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceColorDarkElevated,
      selectedColor: AppColors.primaryColorDark.withValues(alpha: 0.3),
      labelStyle: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSans',
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: TextStyle(
        color: AppColors.primaryColorDark,
        fontFamily: 'ThmanyahSans',
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    
    // Text Selection theme
    textSelectionTheme: TextSelectionThemeData(
      selectionColor: AppColors.accentColorDark.withValues(alpha: 0.3),
      selectionHandleColor: AppColors.accentColorDark,
      cursorColor: AppColors.primaryColorDark,
    ),
    
    // Icon theme
    iconTheme: IconThemeData(
      color: AppColors.textColorDark,
      size: 24,
    ),
    
    // Text theme
    textTheme: TextTheme(
      // Display styles - ThmanyahSerifDisplay for dramatic, elegant headings
      displayLarge: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.bold,
        fontSize: 36,
        height: 1.3,
        letterSpacing: 0.5,
      ),
      displayMedium: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.bold,
        fontSize: 32,
        height: 1.35,
        letterSpacing: 0.3,
      ),
      displaySmall: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.bold,
        fontSize: 28,
        height: 1.4,
        letterSpacing: 0.2,
      ),
      // Headline styles - ThmanyahSerifDisplay for elegant section headers
      headlineLarge: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.bold,
        fontSize: 26,
        height: 1.4,
      ),
      headlineMedium: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.w700,
        fontSize: 22,
        height: 1.4,
      ),
      headlineSmall: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSerifDisplay',
        fontWeight: FontWeight.w700,
        fontSize: 20,
        height: 1.45,
      ),
      // Title styles - ThmanyahSans for modern, clean titles
      titleLarge: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.bold,
        fontSize: 18,
        height: 1.5,
      ),
      titleMedium: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.5,
      ),
      titleSmall: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.5,
      ),
      // Body styles - ThmanyahSerifText for excellent readability
      bodyLarge: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSerifText',
        fontSize: 17,
        height: 1.6,
        letterSpacing: 0.2,
      ),
      bodyMedium: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSerifText',
        fontSize: 15,
        height: 1.6,
        letterSpacing: 0.15,
      ),
      bodySmall: TextStyle(
        color: AppColors.textColorDarkSecondary,
        fontFamily: 'ThmanyahSerifText',
        fontSize: 13,
        height: 1.6,
      ),
      // Label styles - ThmanyahSans for UI elements
      labelLarge: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.5,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w500,
        fontSize: 12,
        height: 1.5,
      ),
      labelSmall: TextStyle(
        color: AppColors.textColorDarkSecondary,
        fontFamily: 'ThmanyahSans',
        fontWeight: FontWeight.w500,
        fontSize: 11,
        height: 1.5,
      ),
    ),
    
    // Dialog theme
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surfaceColorDark,
      elevation: 24,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    
    // Bottom Sheet theme
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.surfaceColorDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      elevation: 16,
    ),
    
    // Snackbar theme
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceColorDarkElevated,
      contentTextStyle: TextStyle(
        color: AppColors.textColorDark,
        fontFamily: 'ThmanyahSans',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
