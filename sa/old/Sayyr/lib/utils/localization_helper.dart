// lib/utils/localization_helper.dart
// Helper utilities for working with localization in the Sayyr app

import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

/// Extension methods for easy access to localization
extension LocalizationExtension on BuildContext {
  /// Quick access to app localizations
  /// Usage: context.l10n.settings
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  
  /// Check if current language is Arabic (RTL)
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  
  /// Check if current language is English (LTR)
  bool get isEnglish => Localizations.localeOf(this).languageCode == 'en';
  
  /// Get current language code
  String get languageCode => Localizations.localeOf(this).languageCode;
}

/// Helper class for localization utilities
class LocalizationHelper {
  /// Get the opposite text direction (useful for icons/arrows)
  static TextDirection getOppositeDirection(TextDirection direction) {
    return direction == TextDirection.rtl 
        ? TextDirection.ltr 
        : TextDirection.rtl;
  }
  
  /// Check if a locale is RTL
  static bool isRTL(Locale locale) {
    return locale.languageCode == 'ar';
  }
  
  /// Get locale from language code
  static Locale getLocaleFromCode(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return const Locale('ar', 'SA');
      case 'en':
        return const Locale('en', 'US');
      default:
        return const Locale('ar', 'SA');
    }
  }
  
  /// Get language name in its native script
  static String getLanguageNativeName(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return 'العربية';
      case 'en':
        return 'English';
      default:
        return 'العربية';
    }
  }
}
