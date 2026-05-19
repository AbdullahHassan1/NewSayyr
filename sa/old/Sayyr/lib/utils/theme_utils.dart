import 'package:flutter/material.dart';

/// Utility functions for theme-aware UI components
class ThemeUtils {
  /// Get card color based on current theme
  static Color getCardColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Theme.of(context).cardTheme.color ?? 
           (isDark ? Theme.of(context).colorScheme.surface : Colors.white);
  }
  
  /// Get card shadow color based on current theme
  static Color getCardShadowColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Colors.black.withAlpha(isDark ? 77 : 26); // 0.3 and 0.1 opacity
  }
  
  /// Get placeholder/skeleton color based on current theme
  static Color getPlaceholderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.grey[800]! : Colors.grey[200]!;
  }
  
  /// Get secondary placeholder color for shimmer effects
  static Color getPlaceholderColorLight(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.grey[700]! : Colors.grey[100]!;
  }
  
  /// Get secondary text color based on current theme
  static Color getSecondaryTextColor(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall?.color ?? 
           (Theme.of(context).brightness == Brightness.dark ? Colors.grey[400]! : Colors.grey[600]!);
  }
  
  /// Get border color for cards and inputs
  static Color getBorderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.grey[700]! : Colors.grey[300]!;
  }
  
  /// Get divider color
  static Color getDividerColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.grey[800]! : Colors.grey[200]!;
  }
  
  /// Get overlay color for containers
  static Color getOverlayColor(BuildContext context, {double opacity = 0.1}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.white : Colors.black;
    return baseColor.withAlpha((opacity * 255).toInt());
  }
  
  /// Get shimmer gradient colors
  static List<Color> getShimmerColors(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return [
        Colors.grey[800]!,
        Colors.grey[700]!,
        Colors.grey[800]!,
      ];
    } else {
      return [
        Colors.grey[300]!,
        Colors.grey[100]!,
        Colors.grey[300]!,
      ];
    }
  }
  
  /// Check if current theme is dark
  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }
  
  /// Get bottom sheet background color
  static Color getBottomSheetColor(BuildContext context) {
    return Theme.of(context).bottomSheetTheme.backgroundColor ?? 
           getCardColor(context);
  }
  
  /// Get app bar background with transparency
  static Color getAppBarBackgroundColor(BuildContext context, {double opacity = 0.9}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white;
    return baseColor.withAlpha((opacity * 255).toInt());
  }
  
  /// Get badge border color
  static Color getBadgeBorderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.grey[850]! : Colors.white;
  }
  
  /// Get badge text color
  static Color getBadgeTextColor(BuildContext context) {
    return Colors.white; // Badges typically have colored backgrounds, so white text works for both themes
  }
}
