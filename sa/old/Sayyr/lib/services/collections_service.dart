import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/collection.dart';
import '../utils/logger.dart';
import '../constants/app_icons.dart'; // Import constants

class CollectionsService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Create a new collection
  Future<Collection> createCollection({
    required String name,
    required IconData icon,
    required Color color,
  }) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;
    final String iconIdentifier = getIconIdentifier(icon) ?? 'folder'; // Get identifier

    try {
      // Create collection document reference with an auto-generated ID
      final collectionRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc();

      // Create new collection with the generated ID
      final newCollection = Collection(
        id: collectionRef.id,
        name: name,
        iconIdentifier: iconIdentifier, // Use identifier
        // ignore: deprecated_member_use
        colorValue: color.value,
        isDefault: false,
        createdAt: DateTime.now(),
      );

      // Save to Firestore
      await collectionRef.set(newCollection.toFirestoreMap());

      logger.i('Created new collection: ${newCollection.id}');
      return newCollection;
    } catch (e) {
      logger.e('Error creating collection: $e');
      throw Exception('Failed to create collection: ${e.toString()}');
    }
  }

  // Get all collections for a user
  Future<List<Collection>> getCollections() async {
    if (!isLoggedIn) return [];
    
    final userId = currentUserId!;

    try {
      // First, ensure we always have a "Favorites" collection
      await _ensureFavoritesCollection(userId);

      // Get all collections from Firestore
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .orderBy('createdAt', descending: true) // Keep ordering
          .get();

      // Sort in Dart: Put 'favorites' first, then by createdAt descending
      List<Collection> collections = snapshot.docs
          .map((doc) => Collection.fromMap(doc.data()))
          .toList();

      collections.sort((a, b) {
        if (a.id == 'favorites') return -1;
        if (b.id == 'favorites') return 1;
        return b.createdAt.compareTo(a.createdAt); // Descending order
      });

      return collections;
    } catch (e) {
      logger.e('Error getting collections: $e');
      // Return at least the favorites collection on error
      return [_createDefaultFavoritesCollection()];
    }
  }

  // Delete a collection
  Future<void> deleteCollection(String collectionId) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;

    try {
      // Check if this is the favorites collection (which cannot be deleted)
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .get();

      if (doc.exists && doc.data()?['isDefault'] == true) {
        throw Exception('Cannot delete the default collection');
      }

      // Delete the collection
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .delete();

      logger.i('Deleted collection: $collectionId');
    } catch (e) {
      logger.e('Error deleting collection: $e');
      throw Exception('Failed to delete collection: ${e.toString()}');
    }
  }

  // Update a collection's details
  Future<Collection> updateCollection({
    required String collectionId,
    String? name,
    IconData? icon,
    Color? color,
  }) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final userId = currentUserId!;

    try {
      // First, get the current collection
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .get();

      if (!doc.exists) {
        throw Exception('Collection not found');
      }

      // Check if this is the default collection, which has restrictions
      final isDefault = doc.data()?['isDefault'] == true;
      if (isDefault && name != null && name.trim().toLowerCase() != 'favorites' && name.trim() != 'المفضلة') {
        throw Exception('Cannot rename the favorites collection');
      }

      // Create update data
      final Map<String, dynamic> updateData = {};
      
      if (name != null) {
        updateData['name'] = name;
      }
      
      if (icon != null) {
        updateData['iconIdentifier'] = getIconIdentifier(icon) ?? 'folder'; // Use identifier
      }
      
      if (color != null) {
        // ignore: deprecated_member_use
        updateData['colorValue'] = color.value;
      }

      // Update timestamp
      updateData['updatedAt'] = FieldValue.serverTimestamp();

      // Update in Firestore
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .update(updateData);

      // Get updated collection
      final updatedDoc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .doc(collectionId)
          .get();

      // Ensure data exists before creating Collection object
      if (!updatedDoc.exists || updatedDoc.data() == null) {
         throw Exception('Failed to retrieve updated collection data');
      }

      return Collection.fromMap(updatedDoc.data()!);
    } catch (e) {
      logger.e('Error updating collection: $e');
      throw Exception('Failed to update collection: ${e.toString()}');
    }
  }

  // Ensure the user has a favorites collection
  Future<void> _ensureFavoritesCollection(String userId) async {
    try {
      // Check if favorites collection exists
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('collections')
          .where('isDefault', isEqualTo: true)
          .limit(1)
          .get();

      // If no favorites collection, create one
      if (snapshot.docs.isEmpty) {
        final favoritesCollection = _createDefaultFavoritesCollection();
        
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('collections')
            .doc(favoritesCollection.id)
            .set(favoritesCollection.toFirestoreMap());
        
        logger.i('Created default favorites collection for user: $userId');
      }
    } catch (e) {
      logger.e('Error ensuring favorites collection: $e');
    }
  }

  // Create a default favorites collection object
  Collection _createDefaultFavoritesCollection() {
    return Collection(
      id: 'favorites',
      name: 'المفضلة',
      iconIdentifier: 'favorite', // Use identifier
      colorValue: Colors.red.toARGB32(),
      isDefault: true,
      createdAt: DateTime.now(),
    );
  }
}
