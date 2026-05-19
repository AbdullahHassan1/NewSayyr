import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();
  
  // Cache keys for storing location data locally
  static const String _locationCacheKey = 'user_address';
  static const String _neighborhoodCacheKey = 'user_neighborhood';
  static const String _latitudeCacheKey = 'user_latitude';
  static const String _longitudeCacheKey = 'user_longitude';
  static const String _locationTimestampKey = 'location_timestamp';

  /// Save user address to Firebase and local cache
  Future<void> saveUserLocation(String userId, String address, LatLng location, {String? neighborhood}) async {
    try {
      final locationData = {
        'address': address,
        'neighborhood': neighborhood ?? address.split(',').first.trim(),
        'location': GeoPoint(location.latitude, location.longitude),
        'timestamp': FieldValue.serverTimestamp(),
      };
      
      await _firestore.collection('users').doc(userId).set(
        locationData, 
        SetOptions(merge: true)
      ); // Prevents overwriting other user data
      
      // Save to local cache for faster access later
      await _saveLocationToCache(
        address, 
        neighborhood ?? address.split(',').first.trim(), 
        location.latitude, 
        location.longitude
      );
      
      _logger.i('Address saved successfully for user: $userId');
    } catch (e) {
      _logger.e('Error saving address: $e');
      rethrow;
    }
  }

  /// Save address data to local cache
  Future<void> _saveLocationToCache(String address, String neighborhood, double latitude, double longitude) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_locationCacheKey, address);
      await prefs.setString(_neighborhoodCacheKey, neighborhood);
      await prefs.setDouble(_latitudeCacheKey, latitude);
      await prefs.setDouble(_longitudeCacheKey, longitude);
      await prefs.setInt(_locationTimestampKey, DateTime.now().millisecondsSinceEpoch);
      
      _logger.d('Address saved to cache successfully');
    } catch (e) {
      _logger.e('Error saving address to cache: $e');
      // Don't throw here to prevent disrupting the main flow if only cache fails
    }
  }

  /// Check if we have cached address data and if it's still valid
  Future<Map<String, dynamic>?> _getLocationFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final address = prefs.getString(_locationCacheKey);
      final neighborhood = prefs.getString(_neighborhoodCacheKey);
      final latitude = prefs.getDouble(_latitudeCacheKey);
      final longitude = prefs.getDouble(_longitudeCacheKey);
      final timestamp = prefs.getInt(_locationTimestampKey);
      
      // If we have all the necessary data
      if (address != null && neighborhood != null && latitude != null && longitude != null && timestamp != null) {
        // Check if cache is less than 24 hours old
        final now = DateTime.now().millisecondsSinceEpoch;
        final cacheDuration = now - timestamp;
        final isValid = cacheDuration < 24 * 60 * 60 * 1000; // 24 hours in milliseconds
        
        if (isValid) {
          _logger.d('Using cached address data');
          return {
            'address': address,
            'neighborhood': neighborhood,
            'latitude': latitude,
            'longitude': longitude,
            'latLng': LatLng(latitude, longitude),
            'cachedAt': timestamp,
          };
        } else {
          _logger.d('Cached address data expired');
        }
      } else {
        _logger.d('No complete address data in cache');
      }
      return null;
    } catch (e) {
      _logger.e('Error getting address from cache: $e');
      return null;
    }
  }

  /// Fetch user address from Firebase
  Future<Map<String, dynamic>?> getUserLocation(String userId) async {
    try {
      // First try to get from cache
      final cachedData = await _getLocationFromCache();
      if (cachedData != null) {
        return cachedData;
      }
      
      _logger.d('No valid cache found, fetching from Firestore');
      DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        
        // Check if we have location as GeoPoint
        if (data.containsKey('location') && data['location'] is GeoPoint) {
          GeoPoint geoPoint = data['location'] as GeoPoint;
          
          // Update the cache with the fresh data
          await _saveLocationToCache(
            data['address'] ?? '',
            data['neighborhood'] ?? '',
            geoPoint.latitude,
            geoPoint.longitude
          );
          
          return {
            ...data,
            'latLng': LatLng(geoPoint.latitude, geoPoint.longitude),
          };
        } 
        // For backward compatibility
        else if (data.containsKey('latitude') && data.containsKey('longitude')) {
          // Update the cache with the fresh data
          await _saveLocationToCache(
            data['address'] ?? '',
            data['neighborhood'] ?? '',
            data['latitude'],
            data['longitude']
          );
          
          return {
            ...data,
            'latLng': LatLng(data['latitude'], data['longitude']),
          };
        }
        return data;
      } else {
        _logger.w('No user document found for user: $userId');
        return null;
      }
    } catch (e) {
      _logger.e('Error fetching address from Firestore: $e');
    }
    return null;
  }

  /// Fetch current user address from Firebase
  Future<Map<String, dynamic>?> getCurrentLocation() async {
    try {
      // Get current user
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // First try to get from cache for quick response
        final cachedData = await _getLocationFromCache();
        if (cachedData != null) {
          _logger.i('Returning cached address data');
          return cachedData;
        }
        
        // If no valid cache, get from Firestore
        _logger.i('Fetching address from Firestore for user: ${user.uid}');
        return await getUserLocation(user.uid);
      } else {
        _logger.w('No current user found');
      }
    } catch (e) {
      _logger.e("Error fetching user address: $e");
    }
    return null;
  }
  
  /// Fetch current user address directly from Firebase without using cache
  Future<Map<String, dynamic>?> fetchCurrentUserLocationFromDB() async {
    try {
      // Get current user
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _logger.i('Fetching address directly from Firestore for user: ${user.uid}');
        
        // Get document directly from Firestore (no cache)
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get(
          // This option forces a server fetch and skips cache
          GetOptions(source: Source.server)
        );
        
        if (doc.exists && doc.data() != null) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          
          // Check if we have location as GeoPoint
          if (data.containsKey('location') && data['location'] is GeoPoint) {
            GeoPoint geoPoint = data['location'] as GeoPoint;
            
            // Update the cache while we're here
            await _saveLocationToCache(
              data['address'] ?? '',
              data['neighborhood'] ?? '',
              geoPoint.latitude,
              geoPoint.longitude
            );
            
            return {
              ...data,
              'latLng': LatLng(geoPoint.latitude, geoPoint.longitude),
            };
          } 
          // For backward compatibility
          else if (data.containsKey('latitude') && data.containsKey('longitude')) {
            // Update the cache while we're here
            await _saveLocationToCache(
              data['address'] ?? '',
              data['neighborhood'] ?? '',
              data['latitude'],
              data['longitude']
            );
            
            return {
              ...data,
              'latLng': LatLng(data['latitude'], data['longitude']),
            };
          }
          return data;
        } else {
          _logger.w('No user document found in database for user: ${user.uid}');
          return null;
        }
      } else {
        _logger.w('No current user found');
      }
    } catch (e) {
      _logger.e("Error fetching user address from database: $e");
    }
    return null;
  }
  
  /// Get current user's location as LatLng
  Future<LatLng?> getCurrentUserLocation() async {
    try {
      final locationData = await getCurrentLocation();
      if (locationData != null) {
        // First try to get the pre-computed LatLng
        if (locationData.containsKey('latLng')) {
          _logger.d('Returning pre-computed LatLng');
          return locationData['latLng'];
        }
        // For documents with location as GeoPoint
        else if (locationData.containsKey('location') && locationData['location'] is GeoPoint) {
          _logger.d('Computing LatLng from GeoPoint');
          GeoPoint geoPoint = locationData['location'];
          return LatLng(geoPoint.latitude, geoPoint.longitude);
        }
        // For legacy documents with separate lat/lng
        else if (locationData.containsKey('latitude') && 
                locationData.containsKey('longitude')) {
          _logger.d('Computing LatLng from latitude/longitude');
          return LatLng(
            locationData['latitude'],
            locationData['longitude'],
          );
        } else {
          _logger.w('Address data does not contain location information');
        }
      } else {
        _logger.w('No address data found');
      }
    } catch (e) {
      _logger.e("Error getting user location: $e");
    }
    return null;
  }
  
  /// Get current user's location as LatLng with improved accuracy
  Future<LatLng?> getCurrentUserLocationAccurate() async {
    try {
      // First try direct database approach
      final locationData = await fetchCurrentUserLocationFromDB();
      if (locationData != null) {
        if (locationData.containsKey('latLng')) {
          _logger.d('Returning fresh LatLng from database');
          return locationData['latLng'];
        }
        else if (locationData.containsKey('location') && locationData['location'] is GeoPoint) {
          _logger.d('Computing LatLng from fresh GeoPoint');
          GeoPoint geoPoint = locationData['location'];
          return LatLng(geoPoint.latitude, geoPoint.longitude);
        }
        else if (locationData.containsKey('latitude') && 
                locationData.containsKey('longitude')) {
          _logger.d('Computing LatLng from fresh latitude/longitude');
          return LatLng(
            locationData['latitude'],
            locationData['longitude'],
          );
        }
      }
      
      // Fallback to cached version
      return getCurrentUserLocation();
    } catch (e) {
      _logger.e("Error getting accurate user location: $e");
      return getCurrentUserLocation(); // Fallback to normal method
    }
  }
  
  /// Clear cached address data
  Future<void> clearLocationCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      User? user = FirebaseAuth.instance.currentUser;
      
      // Clear all location-related cache keys
      await prefs.remove(_locationCacheKey);
      await prefs.remove(_neighborhoodCacheKey);
      await prefs.remove(_latitudeCacheKey);
      await prefs.remove(_longitudeCacheKey);
      await prefs.remove(_locationTimestampKey);
      
      if (user != null) {
        // Clear any address cache for the specific user (now using user-specific key)
        final userSpecificKey = 'user_location_cache_${user.uid}';
        await prefs.remove(userSpecificKey);
        _logger.i("Cleared address cache for user: ${user.uid}");
        
        // Also clear any legacy cache that might exist
        await prefs.remove('user_location_cache');
      } else {
        // If no user, clear any guest cache
        await prefs.remove('user_location_cache_guest');
        await prefs.remove('user_location_cache');
      }
      
      _logger.i("All location caches cleared successfully");
    } catch (e) {
      _logger.e("Error clearing address cache: $e");
    }
  }
}
