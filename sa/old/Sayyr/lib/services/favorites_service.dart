import 'package:firebase_auth/firebase_auth.dart';
import '../utils/logger.dart';
import 'collection_items_service.dart';

class FavoritesService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionItemsService _collectionItemsService = CollectionItemsService();

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Add a place to favorites
  Future<void> addFavorite(Map<String, dynamic> place) async {
    if (!isLoggedIn) throw Exception('User not logged in');
    
    final placeId = place['id'] as String?;
    
    if (placeId == null) {
      logger.e('Cannot add favorite: Place ID is null');
      throw Exception('Place ID is required');
    }

    try {
      // Add to the collection-based favorites
      await _collectionItemsService.addDestinationToCollection(
        collectionId: 'favorites',
        place: place,
      );

      logger.i('Place added to favorites: $placeId');
    } catch (e) {
      logger.e('Error adding place to favorites: $e');
      throw Exception('Failed to add place to favorites: ${e.toString()}');
    }
  }

  // Remove a place from favorites
  Future<void> removeFavorite(String placeId) async {
    if (!isLoggedIn) throw Exception('User not logged in');

    try {
      // Remove from collection-based favorites
      await _collectionItemsService.removeDestinationFromCollection(
        collectionId: 'favorites',
        placeId: placeId,
      );

      logger.i('Place removed from favorites: $placeId');
    } catch (e) {
      logger.e('Error removing place from favorites: $e');
      throw Exception('Failed to remove place from favorites: ${e.toString()}');
    }
  }

  // Check if a place is in favorites
  Future<bool> isFavorite(String placeId) async {
    if (!isLoggedIn) return false;
    
    return await _collectionItemsService.isDestinationInCollection(
      collectionId: 'favorites',
      placeId: placeId,
    );
  }

  // Get all favorite places for a user
  Future<List<Map<String, dynamic>>> getFavorites() async {
    if (!isLoggedIn) return [];
    
    return await _collectionItemsService.getCollectionItems('favorites');
  }
}