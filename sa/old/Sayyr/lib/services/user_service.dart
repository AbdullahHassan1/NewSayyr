import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_interests.dart';
import '../utils/logger.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/services/plans_service.dart';
import 'package:sayyr/services/collections_service.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // Initialize storage with specific bucket
  final FirebaseStorage _storage = FirebaseStorage.instanceFor(
    bucket: 'gs://sayyr-8fa4d'
  );
  
  // Base cache keys
  static const String _usernameKeyBase = 'username';
  static const String _nameKeyBase = 'name';
  static const String _genderKeyBase = 'gender';
  static const String _profileImageUrlKeyBase = 'profile_image_url';
  static const String _birthDateKeyBase = 'birth_date';
  
  // Keys for storing location in SharedPreferences
  static const String _latitudeKey = 'user_latitude';
  static const String _longitudeKey = 'user_longitude';

  // Collection and plan counts cache
  static const String _collectionsCountKey = 'user_collections_count';
  static const String _plansCountKey = 'user_plans_count';

  // Get user-specific cache keys
  String get _usernameKey => '${_usernameKeyBase}_${currentUserId ?? "unknown"}';
  String get _nameKey => '${_nameKeyBase}_${currentUserId ?? "unknown"}';
  String get _genderKey => '${_genderKeyBase}_${currentUserId ?? "unknown"}';
  String get _profileImageUrlKey => '${_profileImageUrlKeyBase}_${currentUserId ?? "unknown"}';
  String get _birthDateKey => '${_birthDateKeyBase}_${currentUserId ?? "unknown"}';

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Get user email directly from Firebase Auth
  String? getUserEmail() {
    return _auth.currentUser?.email;
  }

  // Refresh all user data from Firestore and update cache
  Future<void> refreshUserData() async {
    if (!isLoggedIn) return;
    
    try {
      // Clear existing cache first
      await clearCache();
      
      // Fetch fresh data from Firestore
      final doc = await _firestore.collection('users').doc(currentUserId).get();
      if (!doc.exists) {
        logger.w('User document not found for ID: $currentUserId');
        return;
      }
      
      final data = doc.data();
      if (data == null) return;
      
      final prefs = await SharedPreferences.getInstance();
      
      // Cache username
      if (data.containsKey('username')) {
        await prefs.setString(_usernameKey, data['username']);
      }
      
      // Cache name
      if (data.containsKey('name')) {
        await prefs.setString(_nameKey, data['name']);
      }
      
      // Cache gender
      if (data.containsKey('gender')) {
        await prefs.setString(_genderKey, data['gender']);
      }
      
      // Cache profile image URL
      if (data.containsKey('profileImageUrl')) {
        await prefs.setString(_profileImageUrlKey, data['profileImageUrl']);
      }
      
      // Cache birth date
      if (data.containsKey('birthDate') && data['birthDate'] != null) {
        final birthDate = (data['birthDate'] as Timestamp).toDate();
        await prefs.setString(_birthDateKey, birthDate.toIso8601String());
      }
      
      logger.i('User data refreshed for user: $currentUserId');
    } catch (e) {
      logger.e('Error refreshing user data: $e');
    }

    // Refresh collections and plans counts in the background
    _refreshCollectionsCount();
    _refreshPlansCount();
  }

  // Get username from cache or Firebase
  Future<String> getUsername() async {
    if (!isLoggedIn) return '';
    
    final prefs = await SharedPreferences.getInstance();
    String? cachedUsername = prefs.getString(_usernameKey);
    
    if (cachedUsername != null) {
      return cachedUsername;
    }
    
    try {
      final doc = await _firestore.collection('users').doc(currentUserId).get();
      final username = doc.data()?['username'] as String? ?? '';
      
      // Cache the result with user-specific key
      if (username.isNotEmpty) {
        await prefs.setString(_usernameKey, username);
      }
      return username;
    } catch (e) {
      logger.e('Error getting username: $e');
      return '';
    }
  }

  // Get user's name from cache or Firebase  
  Future<String?> getName() async {
    if (!isLoggedIn) return null;
    
    final prefs = await SharedPreferences.getInstance();
    String? cachedName = prefs.getString(_nameKey);
    
    if (cachedName != null) {
      return cachedName;
    }
    
    try {
      final doc = await _firestore.collection('users').doc(currentUserId).get();
      final name = doc.data()?['name'] as String?;
      
      if (name != null) {
        await prefs.setString(_nameKey, name);
      }
      return name;
    } catch (e) {
      logger.e('Error getting name: $e');
      return null;
    }
  }

  // Get user's gender from cache or Firebase
  Future<String?> getGender() async {
    if (!isLoggedIn) return null;
    
    final prefs = await SharedPreferences.getInstance();
    String? cachedGender = prefs.getString(_genderKey);
    
    if (cachedGender != null) {
      return cachedGender;
    }
    
    try {
      final doc = await _firestore.collection('users').doc(currentUserId).get();
      final gender = doc.data()?['gender'] as String?;
      
      if (gender != null) {
        await prefs.setString(_genderKey, gender);
      }
      return gender;
    } catch (e) {
      logger.e('Error getting gender: $e');
      return null;
    }
  }

  // Get profile image URL from cache or Firebase
  Future<String?> getProfileImageUrl() async {
    if (!isLoggedIn) return null;
    
    final prefs = await SharedPreferences.getInstance();
    String? cachedUrl = prefs.getString(_profileImageUrlKey);
    
    if (cachedUrl != null) {
      return cachedUrl;
    }
    
    try {
      final doc = await _firestore.collection('users').doc(currentUserId).get();
      final profileImageUrl = doc.data()?['profileImageUrl'] as String?;
      
      if (profileImageUrl != null) {
        await prefs.setString(_profileImageUrlKey, profileImageUrl);
      }
      return profileImageUrl;
    } catch (e) {
      logger.e('Error getting profile image URL: $e');
      return null;
    }
  }

  // Get user birth date from cache or Firebase
  Future<DateTime?> getBirthDate() async {
    if (!isLoggedIn) return null;
    
    final prefs = await SharedPreferences.getInstance();
    final cachedBirthDateStr = prefs.getString(_birthDateKey);
    
    if (cachedBirthDateStr != null) {
      return DateTime.tryParse(cachedBirthDateStr);
    }
    
    try {
      final doc = await _firestore.collection('users').doc(currentUserId).get();
      final birthDateTimestamp = doc.data()?['birthDate'] as Timestamp?;
      
      if (birthDateTimestamp != null) {
        final birthDate = birthDateTimestamp.toDate();
        // Cache the result
        await prefs.setString(_birthDateKey, birthDate.toIso8601String());
        return birthDate;
      }
      return null;
    } catch (e) {
      logger.e('Error getting birth date: $e');
      return null;
    }
  }

  // Update birth date in Firestore
  Future<void> updateBirthDate(DateTime? birthDate) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;
    final prefs = await SharedPreferences.getInstance();
    
    try {
      if (birthDate != null) {
        // Update in Firestore
        await _firestore.collection('users').doc(userId).update({
          'birthDate': Timestamp.fromDate(birthDate),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        // Update in cache
        await prefs.setString(_birthDateKey, birthDate.toIso8601String());
        logger.i('Successfully updated birth date for user: $userId');
      } else {
        // Remove birth date if null is passed
        await _firestore.collection('users').doc(userId).update({
          'birthDate': FieldValue.delete(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        // Clear from cache
        await prefs.remove(_birthDateKey);
        logger.i('Successfully removed birth date for user: $userId');
      }
    } catch (e) {
      logger.e('Error updating birth date: $e');
      throw Exception('Failed to update birth date: ${e.toString()}');
    }
  }

  // Helper method to extract storage path from profile image URL
  String? _extractStoragePathFromUrl(String url) {
    try {
      // Parse the Firebase Storage URL to get the path
      // Example URL: https://firebasestorage.googleapis.com/v0/b/sayyr-8fa4d/o/profile_images%2FuserId%2Ffilename.jpg?alt=...
      final uri = Uri.parse(url);
      if (uri.host.contains('firebasestorage.googleapis.com')) {
        // The path is in the 'o' parameter, URL decoded
        final encodedPath = uri.pathSegments.last;
        return Uri.decodeComponent(encodedPath);
      }
      return null;
    } catch (e) {
      logger.e('Error extracting storage path from URL: $e');
      return null;
    }
  }

  // Delete image from Firebase Storage
  Future<void> _deleteProfileImage(String imageUrl) async {
    try {
      final storagePath = _extractStoragePathFromUrl(imageUrl);
      if (storagePath != null) {
        final storageRef = _storage.ref().child(storagePath);
        await storageRef.delete();
        logger.i('Successfully deleted old profile image: $imageUrl');
      } else {
        logger.w('Could not extract storage path from URL: $imageUrl');
      }
    } catch (e) {
      // Log but don't throw error as this is a cleanup operation
      logger.e('Error deleting old profile image: $e');
    }
  }

  // Remove profile image - completely removes the profile image
  Future<void> removeProfileImage() async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;
    
    try {
      // Get current profile image URL
      final currentProfileImageUrl = await getProfileImageUrl();
      
      // Check if user already has a profile image
      if (currentProfileImageUrl == null || currentProfileImageUrl.isEmpty) {
        return; // No image to remove
      }
      
      // Delete image from storage
      await _deleteProfileImage(currentProfileImageUrl);
      
      // Update Firestore document to remove the profileImageUrl
      await _firestore.collection('users').doc(userId).update({
        'profileImageUrl': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      // Clear profile image URL from cache
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_profileImageUrlKey);
      
      logger.i('Successfully removed profile image for user: $userId');
    } catch (e) {
      logger.e('Error removing profile image: $e');
      throw Exception('Failed to remove profile image: ${e.toString()}');
    }
  }

  // Update profile - convert username to lowercase when saving
  Future<String?> updateProfile({
    required String username,
    required String name,
    String? gender,
    File? profileImage,
    bool removePhoto = false,
  }) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;
    String? profileImageUrl;
    String? oldProfileImageUrl;
    
    try {
      // Handle profile image removal if requested
      if (removePhoto) {
        oldProfileImageUrl = await getProfileImageUrl();
        if (oldProfileImageUrl != null && oldProfileImageUrl.isNotEmpty) {
          await _deleteProfileImage(oldProfileImageUrl);
        }
      }
      // First, get the current profile image URL if it exists and we're uploading a new image
      else if (profileImage != null) {
        oldProfileImageUrl = await getProfileImageUrl();
      }
      
      // If profile image is provided, upload it to Firebase Storage
      if (profileImage != null) {
        // Create a unique file name with user ID
        final fileName = 'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}${path.extension(profileImage.path)}';
        
        // Create a reference to the user's profile image
        final storageRef = _storage.ref().child('profile_images/$userId/$fileName');
        
        // Set proper content type for image
        final contentType = path.extension(profileImage.path).toLowerCase() == '.png' 
            ? 'image/png' 
            : path.extension(profileImage.path).toLowerCase() == '.jpg' || 
              path.extension(profileImage.path).toLowerCase() == '.jpeg'
              ? 'image/jpeg' 
              : 'image/jpg';
              
        // Upload with explicit content type for better browser compatibility
        final metadata = SettableMetadata(
          contentType: contentType,
          customMetadata: {
            'userId': userId,
            'uploadedAt': DateTime.now().toIso8601String(),
          }
        );
        
        try {
          // Start upload task with metadata
          final uploadTask = storageRef.putFile(profileImage, metadata);
          
          // Wait for the task to complete
          final taskSnapshot = await uploadTask;
          
          // Get download URL
          profileImageUrl = await taskSnapshot.ref.getDownloadURL();
          logger.i('Successfully uploaded profile image: $profileImageUrl');
          
          // Delete old profile image if it exists and new one was successfully uploaded
          if (oldProfileImageUrl != null && oldProfileImageUrl.isNotEmpty) {
            await _deleteProfileImage(oldProfileImageUrl);
          }
        } catch (uploadError) {
          logger.e('Error uploading profile image: $uploadError');
          // Continue with profile update without image
        }
      }
      
      // Prepare user data for update - ensure username is lowercase
      final Map<String, dynamic> userData = {
        'username': username.toLowerCase(), // Always store username in lowercase
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Only add name if it's not empty
      if (name.isNotEmpty) {
        userData['name'] = name;
      }
      
      // Only add gender if it's not null and not empty
      if (gender != null && gender.isNotEmpty) {
        userData['gender'] = gender;
      }
      
      // Handle profile image
      if (profileImageUrl != null) {
        userData['profileImageUrl'] = profileImageUrl;
      }
      
      // Update user document with the main data
      await _firestore.collection('users').doc(userId).update(userData);
      
      // Handle field deletions separately to avoid errors
      final Map<String, dynamic> deleteFieldsData = {};
      
      if (name.isEmpty) {
        deleteFieldsData['name'] = FieldValue.delete();
      }
      
      if (removePhoto) {
        deleteFieldsData['profileImageUrl'] = FieldValue.delete();
      }
      
      // Only perform the second update if there are fields to delete
      if (deleteFieldsData.isNotEmpty) {
        await _firestore.collection('users').doc(userId).update(deleteFieldsData);
      }
      
      // Update local cache
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_usernameKey, username);
      
      if (name.isNotEmpty) {
        await prefs.setString(_nameKey, name);
      } else {
        await prefs.remove(_nameKey);
      }
      
      if (gender != null && gender.isNotEmpty) {
        await prefs.setString(_genderKey, gender);
      } else {
        await prefs.remove(_genderKey);
      }
      
      if (profileImageUrl != null) {
        await prefs.setString(_profileImageUrlKey, profileImageUrl);
      } else if (removePhoto) {
        await prefs.remove(_profileImageUrlKey);
      }
      
      return profileImageUrl;
    } catch (e) {
      logger.e('Error updating profile: $e');
      throw Exception('Failed to update profile: ${e.toString()}');
    }
  }

  // Clear cached user data for the current user
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Only remove keys for current user if logged in
      if (isLoggedIn) {
        await prefs.remove(_usernameKey);
        await prefs.remove(_nameKey);
        await prefs.remove(_genderKey);
        await prefs.remove(_profileImageUrlKey);
        await prefs.remove(_birthDateKey);
        logger.d('Cleared cache for user: $currentUserId');
      } else {
        // If not logged in, clear all possible user keys (more thorough cleanup)
        final allKeys = prefs.getKeys();
        for (final key in allKeys) {
          if (key.startsWith(_usernameKeyBase) || 
              key.startsWith(_nameKeyBase) ||
              key.startsWith(_genderKeyBase) ||
              key.startsWith(_birthDateKeyBase) ||
              key.startsWith(_profileImageUrlKeyBase)) {
            await prefs.remove(key);
          }
        }
        logger.d('Cleared all user cache data');
      }

      await prefs.remove(_collectionsCountKey);
      await prefs.remove(_plansCountKey);
      
      logger.d('Cleared user cache including collections and plans counts');
    } catch (e) {
      logger.e('Error clearing cache: $e');
    }
  }

  // Clear all user data from cache (useful when debugging)
  Future<void> clearAllUserCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final allKeys = prefs.getKeys();
      
      for (final key in allKeys) {
        if (key.startsWith(_usernameKeyBase) || 
            key.startsWith(_nameKeyBase) ||
            key.startsWith(_genderKeyBase) ||
            key.startsWith(_profileImageUrlKeyBase)) {
          await prefs.remove(key);
        }
      }
      logger.i('Cleared all user cache data from device');
    } catch (e) {
      logger.e('Error clearing all user cache: $e');
    }
  }

  // Check if user has completed their profile
  Future<bool> hasCompletedProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    
    final doc = await _firestore.collection('users').doc(user.uid).get();
    
    // Check if user has interests set instead of profileCompleted flag
    return doc.data()?.containsKey('interests') == true && doc.data()?['interests'] != null;
  }
  
  // Get user interests
  Future<UserInterests?> getUserInterests() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    
    final doc = await _firestore.collection('users').doc(user.uid).get();
    
    final interestsData = doc.data()?['interests'];
    if (interestsData == null) return null;
    
    return UserInterests.fromMap(interestsData);
  }

  // Get current user location from preferences or database
  Future<LatLng?> getCurrentUserLocation() async {
    try {
      // For this implementation, we'll use SharedPreferences
      // In a real app, this might come from Firebase or another backend
      final prefs = await SharedPreferences.getInstance();
      
      final double? latitude = prefs.getDouble(_latitudeKey);
      final double? longitude = prefs.getDouble(_longitudeKey);
      
      if (latitude != null && longitude != null) {
        debugPrint('Retrieved stored location: $latitude, $longitude');
        return LatLng(latitude, longitude);
      }
      
      return null;
    } catch (e) {
      debugPrint('Error getting stored user location: $e');
      return null;
    }
  }

  // Instances of services
  final CollectionsService _collectionsService = CollectionsService();
  final Logger _logger = Logger();

  // Get the count of user's collections
  Future<int> getCollectionsCount() async {
    try {
      // Try to get from cache first
      final prefs = await SharedPreferences.getInstance();
      final cachedCount = prefs.getInt(_collectionsCountKey);
      
      if (cachedCount != null) {
        _logger.d('Returning cached collections count: $cachedCount');
        
        // Refresh in background for next time
        _refreshCollectionsCount();
        
        return cachedCount;
      }
      
      // If not in cache, load from Firestore
      return _refreshCollectionsCount();
    } catch (e) {
      _logger.e('Error getting collections count: $e');
      return 0;
    }
  }
  
  // Refresh collections count from Firestore
  Future<int> _refreshCollectionsCount() async {
    try {
      final collections = await _collectionsService.getCollections();
      final count = collections.length;
      
      // Update cache
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_collectionsCountKey, count);
      
      _logger.d('Refreshed collections count: $count');
      return count;
    } catch (e) {
      _logger.e('Error refreshing collections count: $e');
      return 0;
    }
  }
  
  // Get the count of user's plans
  Future<int> getPlansCount() async {
    try {
      // Try to get from cache first
      final prefs = await SharedPreferences.getInstance();
      final cachedCount = prefs.getInt(_plansCountKey);
      
      if (cachedCount != null) {
        _logger.d('Returning cached plans count: $cachedCount');
        
        // Refresh in background for next time
        _refreshPlansCount();
        
        return cachedCount;
      }
      
      // If not in cache, load from Firestore
      return _refreshPlansCount();
    } catch (e) {
      _logger.e('Error getting plans count: $e');
      return 0;
    }
  }
  
  // Refresh plans count from Firestore
  Future<int> _refreshPlansCount() async {
    try {
      final plans = await PlansService.getPlans();
      final count = plans.length;
      
      // Update cache
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_plansCountKey, count);
      
      _logger.d('Refreshed plans count: $count');
      return count;
    } catch (e) {
      _logger.e('Error refreshing plans count: $e');
      return 0;
    }
  }
}
