import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/logger.dart';

class CollectionItemsService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Add a place to a specific collection
  Future<void> addDestinationToCollection({
    required String collectionId,
    required Map<String, dynamic> place,
  }) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;
    final placeId = place['id'] as String?;
    
    if (placeId == null) {
      logger.e('Cannot add place to collection: Place ID is null');
      throw Exception('Place ID is required');
    }

    try {
      // Extract place type with improved logic to prioritize specific categories
      String? placeType;
      
      // First check for types list and extract the most specific type
      if (place['types'] != null && place['types'] is List && (place['types'] as List).isNotEmpty) {
        final types = place['types'] as List;
        
        // Priority order for place types (most specific first)
        final typePriority = [
          'cafe', 'restaurant', 'food', 'bar', 'bakery',
          'coffee', 'coffee_shop', 'tea', 'dessert',
          'hotel', 'lodging', 'resort',
          'museum', 'art_gallery', 'library',
          'park', 'tourist_attraction', 'amusement_park',
          'shopping_mall', 'store', 'supermarket',
          'point_of_interest', 'establishment'
        ];
        
        // Find the first matching type in order of priority - fixed approach
        for (final priorityType in typePriority) {
          bool foundMatch = false;
          for (final type in types) {
            if (type.toString().toLowerCase().contains(priorityType)) {
              placeType = type.toString();
              foundMatch = true;
              break;
            }
          }
          if (foundMatch) break;
        }
        
        // If no priority match found, use the first type
        placeType ??= types.isNotEmpty ? types.first.toString() : null;
      } 
      // Fallback to primaryType or other fields
      else if (place['primaryType'] != null) {
        placeType = place['primaryType'].toString();
      } else if (place['category'] != null) {
        placeType = place['category'].toString();
      }

      // Get the current count of items for the new order value
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .collection('items')
          .get();
      
      final itemsCount = snapshot.size;

      // Create a formatted place object
      final collectionPlace = {
        'id': placeId,
        'name': place['name'] ?? 'Unknown Place',
        'imageUrl': place['photoUrl'] ?? place['imageUrl'] ?? '',
        'city': place['vicinity'] ?? place['address'] ?? place['formattedAddress'] ?? '',
        'rating': place['rating'] ?? 0.0,
        'addedAt': FieldValue.serverTimestamp(),
        'placeType': placeType,
        // Store the original types array if available for better type resolution later
        'types': place['types'],
        // Add order field - new items appear at the end of the list
        'order': itemsCount,
      };

      // Explicitly cast rating to double if it's not already
      if (collectionPlace['rating'] is int) {
        collectionPlace['rating'] = (collectionPlace['rating'] as int).toDouble();
      } else if (collectionPlace['rating'] is String) {
        collectionPlace['rating'] = double.tryParse(collectionPlace['rating'] as String) ?? 0.0;
      }

      // Save to Firestore in the collection items subcollection
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .collection('items')
          .doc(placeId)
          .set(collectionPlace);

      logger.i('Place added to collection $collectionId: $placeId');
    } catch (e) {
      logger.e('Error adding place to collection: $e');
      throw Exception('Failed to add place to collection: ${e.toString()}');
    }
  }

  // Remove a place from a collection
  Future<void> removeDestinationFromCollection({
    required String collectionId,
    required String placeId,
  }) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;

    try {
      // Delete from Firestore
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .collection('items')
          .doc(placeId)
          .delete();

      logger.i('Place removed from collection $collectionId: $placeId');
    } catch (e) {
      logger.e('Error removing place from collection: $e');
      throw Exception('Failed to remove place from collection: ${e.toString()}');
    }
  }

  // Check if a place is in a specific collection
  Future<bool> isDestinationInCollection({
    required String collectionId,
    required String placeId,
  }) async {
    if (!isLoggedIn) return false;
    
    final userId = currentUserId!;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .collection('items')
          .doc(placeId)
          .get();

      return doc.exists;
    } catch (e) {
      logger.e('Error checking if place is in collection: $e');
      return false;
    }
  }

  // Get all items in a collection
  Future<List<Map<String, dynamic>>> getCollectionItems(String collectionId) async {
    if (!isLoggedIn) return [];
    
    final userId = currentUserId!;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .collection('items')
          .get();

      final items = snapshot.docs.map((doc) {
        final data = doc.data();
        // Convert any server timestamps to DateTime objects
        if (data['addedAt'] is Timestamp) {
          data['addedAt'] = (data['addedAt'] as Timestamp).toDate();
        }
        return data;
      }).toList();
      
      // Sort first by order if it exists, then by addedAt
      items.sort((a, b) {
        // First try to sort by order field
        if (a.containsKey('order') && b.containsKey('order')) {
          final orderA = a['order'] as num?;
          final orderB = b['order'] as num?;
          
          if (orderA != null && orderB != null) {
            return orderA.compareTo(orderB);
          }
        }
        
        // Fallback to sorting by addedAt (newest first)
        final dateA = a['addedAt'] is DateTime ? a['addedAt'] as DateTime : DateTime.now();
        final dateB = b['addedAt'] is DateTime ? b['addedAt'] as DateTime : DateTime.now();
        return dateB.compareTo(dateA); // Descending order
      });
      
      return items;
    } catch (e) {
      logger.e('Error getting collection items: $e');
      return [];
    }
  }

  // Update the order of items in a collection
  Future<void> updateItemsOrder({
    required String collectionId,
    required List<Map<String, dynamic>> orderedItems,
  }) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;

    try {
      // Create a batch to perform multiple writes
      final batch = _firestore.batch();
      
      // Update each item's order field
      for (int i = 0; i < orderedItems.length; i++) {
        final item = orderedItems[i];
        final placeId = item['id'] as String;
        
        final docRef = _firestore
            .collection('users')
            .doc(userId)
            .collection('collections')
            .doc(collectionId)
            .collection('items')
            .doc(placeId);
            
        // Set the order field
        batch.update(docRef, {'order': i});
      }
      
      // Commit the batch
      await batch.commit();
      logger.i('Updated order for collection $collectionId with ${orderedItems.length} items');
    } catch (e) {
      logger.e('Error updating items order: $e');
      throw Exception('Failed to update items order: ${e.toString()}');
    }
  }
}
