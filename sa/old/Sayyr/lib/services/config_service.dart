// import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class ConfigService {
  static ConfigService? _instance;
  static ConfigService get instance => _instance ??= ConfigService._();
  
  ConfigService._();
  
  bool _isInitialized = false;
  final Map<String, String> _keyCache = {};
  final Map<String, DateTime> _cacheExpiry = {};
  // late FirebaseFunctions _functions;
  
  // Cache TTL: 5 minutes (adjustable based on your needs)
  static const Duration cacheTTL = Duration(minutes: 5);
  
  /// Initialize the ConfigService
  /// This sets up Firebase Functions instance
  Future<void> initialize() async {
    try {
      // _functions = FirebaseFunctions.instance;  // cloud_functions package disabled
      _isInitialized = true;
      
      debugPrint('ConfigService: Firebase Functions initialized successfully');
    } catch (e) {
      debugPrint('ConfigService: Failed to initialize Firebase Functions: $e');
      _isInitialized = false;
      rethrow;
    }
  }
  
  /// Get API key from Firebase Function with caching
  /// This is a fallback method - prefer using the specific methods below
  Future<String> getApiKey(String keyName, {String? fallbackValue}) async {
    // For now, route to specific functions based on key name
    switch (keyName) {
      case 'GOOGLE_MAPS_API_KEY':
        return getGoogleMapsApiKey();
      case 'GEMINI_API_KEY':
        return getGeminiApiKey();
      default:
        if (fallbackValue != null) {
          debugPrint('ConfigService: Unknown key $keyName, using provided fallback');
          return fallbackValue;
        }
        throw Exception('Unknown API key: $keyName');
    }
  }
  
  /// Get Google Maps API key using dedicated function
  Future<String> getGoogleMapsApiKey({bool forceRefresh = false}) async {
    if (!_isInitialized) {
      throw Exception('ConfigService not initialized. Call initialize() first.');
    }
    
    // Check cache first (unless force refresh)
    const keyName = 'GOOGLE_MAPS_API_KEY';
    if (!forceRefresh && 
        _keyCache.containsKey(keyName) && 
        _cacheExpiry.containsKey(keyName) &&
        _cacheExpiry[keyName]!.isAfter(DateTime.now())) {
      debugPrint('ConfigService: Using cached Google Maps API key');
      return _keyCache[keyName]!;
    }
    
    // Check if user is authenticated
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User must be authenticated to retrieve API keys');
    }
    
    try {
      // Call dedicated Firebase Function
      // final callable = _functions.httpsCallable('getGoogleMapsApiKey');
      // final result = await callable.call();
      // 
      // final value = result.data['value'] as String;
      // 
      // // Cache the value with expiry
      // _keyCache[keyName] = value;
      // _cacheExpiry[keyName] = DateTime.now().add(cacheTTL);
      // 
      // debugPrint('ConfigService: Retrieved Google Maps API key from Firebase Function');
      
      // TODO: Re-enable cloud_functions when dependency issues are resolved
      throw Exception('Cloud Functions temporarily disabled. Please use API keys from environment variables.');
    } catch (e) {
      debugPrint('ConfigService: Error getting Google Maps API key from Firebase Function: $e');
      throw Exception('Failed to retrieve Google Maps API key: $e');
    }
  }
  
  /// Get Gemini API key using dedicated function
  Future<String> getGeminiApiKey({bool forceRefresh = false}) async {
    if (!_isInitialized) {
      throw Exception('ConfigService not initialized. Call initialize() first.');
    }
    
    // Check cache first (unless force refresh)
    const keyName = 'GEMINI_API_KEY';
    if (!forceRefresh && 
        _keyCache.containsKey(keyName) && 
        _cacheExpiry.containsKey(keyName) &&
        _cacheExpiry[keyName]!.isAfter(DateTime.now())) {
      debugPrint('ConfigService: Using cached Gemini API key');
      return _keyCache[keyName]!;
    }
    
    // Check if user is authenticated
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User must be authenticated to retrieve API keys');
    }
    
    try {
      // Call dedicated Firebase Function
      // final callable = _functions.httpsCallable('getGeminiApiKey');
      // final result = await callable.call();
      // 
      // final value = result.data['value'] as String;
      // 
      // // Cache the value with expiry
      // _keyCache[keyName] = value;
      // _cacheExpiry[keyName] = DateTime.now().add(cacheTTL);
      // 
      // debugPrint('ConfigService: Retrieved Gemini API key from Firebase Function');
      // return value;
      
      // TODO: Re-enable cloud_functions when dependency issues are resolved
      throw Exception('Cloud Functions temporarily disabled. Please use API keys from environment variables.');
    } catch (e) {
      debugPrint('ConfigService: Error getting Gemini API key from Firebase Function: $e');
      throw Exception('Failed to retrieve Gemini API key: $e');
    }
  }
  
  /// Clear cache
  void clearCache() {
    _keyCache.clear();
    _cacheExpiry.clear();
    debugPrint('ConfigService: Cache cleared');
  }
  
  /// Clear specific key from cache
  void clearKey(String keyName) {
    _keyCache.remove(keyName);
    _cacheExpiry.remove(keyName);
    debugPrint('ConfigService: Cleared cache for $keyName');
  }
  
  /// Clear both local cache and remote Firebase Functions cache
  /// Call this after updating secrets in Infisical
  Future<void> clearAllCaches() async {
    if (!_isInitialized) {
      throw Exception('ConfigService not initialized. Call initialize() first.');
    }
    
    // Clear local cache
    clearCache();
    
    // Clear Firebase Functions cache
    try {
      // final callable = _functions.httpsCallable('clearSecretCache');
      // await callable.call();
      // debugPrint('ConfigService: Cleared both local and remote caches');
      
      // TODO: Re-enable cloud_functions when dependency issues are resolved
      debugPrint('ConfigService: Cloud Functions temporarily disabled - only local cache cleared');
    } catch (e) {
      debugPrint('ConfigService: Error clearing remote cache: $e');
      throw Exception('Failed to clear remote cache: $e');
    }
  }
  
  /// Check if service is initialized
  bool get isInitialized => _isInitialized;
  
  /// Dispose resources
  void dispose() {
    _keyCache.clear();
    _cacheExpiry.clear();
    _isInitialized = false;
  }
}