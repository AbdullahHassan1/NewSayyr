import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'location_service.dart';
import 'destination_service.dart';
import 'package:sayyr/screens/home/tabs/explore/explore_tab.dart';

class LanguageService extends ChangeNotifier {
  static const String _languageKey = 'app_language';
  
  Locale _currentLocale = const Locale('ar', 'SA');
  
  Locale get currentLocale => _currentLocale;
  
  // Check if current language is RTL
  bool get isRTL => _currentLocale.languageCode == 'ar';
  
  // Get text direction based on current locale
  TextDirection get textDirection => isRTL ? TextDirection.rtl : TextDirection.ltr;
  
  LanguageService() {
    _loadLanguage();
  }
  
  // Load saved language from SharedPreferences
  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_languageKey) ?? 'ar';
    
    if (languageCode == 'en') {
      _currentLocale = const Locale('en', 'US');
    } else {
      _currentLocale = const Locale('ar', 'SA');
    }
    
    notifyListeners();
  }
  
  // Clear all language-dependent caches
  Future<void> _clearLanguageDependentCaches() async {
    try {
      // Clear explore tab in-memory caches first
      ExploreTab.clearAllStaticCaches();
      
      // Clear location cache (contains neighborhood names in specific language)
      final locationService = LocationService();
      await locationService.clearLocationCache();
      
      // Clear destination service caches
      final destinationService = DestinationService();
      destinationService.clearCaches();
      
      // Clear any other caches that might contain language-specific data
      final prefs = await SharedPreferences.getInstance();
      
      // Get all keys to clear explore tab caches (they contain language-specific place names)
      final allKeys = prefs.getKeys();
      
      // Clear explore tab specific caches (restaurants, coffee shops, selections, location)
      final exploreTabKeys = allKeys.where((key) => 
        key.contains('location_cache') || 
        key.contains('restaurants_cache') || 
        key.contains('coffee_shops_cache') ||
        key.contains('selections_cache')
      ).toList();
      
      for (String key in exploreTabKeys) {
        await prefs.remove(key);
      }
      
      // List of other cache keys that contain language-specific data
      final keysToRemove = [
        'cached_destinations',
        'cached_restaurants',
        'cached_cafes',
        'cached_recommendations',
        'cached_nearby_places',
      ];
      
      for (String key in keysToRemove) {
        await prefs.remove(key);
      }
      
      debugPrint('Language-dependent caches cleared successfully (${exploreTabKeys.length + keysToRemove.length} keys)');
    } catch (e) {
      debugPrint('Error clearing language-dependent caches: $e');
    }
  }
  
  // Change language and save to SharedPreferences
  // Also triggers app restart via callback if provided
  Future<void> changeLanguage(String languageCode, {VoidCallback? onLanguageChanged}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
    
    if (languageCode == 'en') {
      _currentLocale = const Locale('en', 'US');
    } else {
      _currentLocale = const Locale('ar', 'SA');
    }
    
    // Clear all caches that contain language-specific data
    await _clearLanguageDependentCaches();
    
    notifyListeners();
    
    // Trigger restart callback if provided
    if (onLanguageChanged != null) {
      // Small delay to ensure preferences are saved and caches are cleared
      await Future.delayed(const Duration(milliseconds: 100));
      onLanguageChanged();
    }
  }
  
  // Get saved language code
  Future<String> getSavedLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? 'ar';
  }
}
