import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logging/logging.dart';
import '../models/user_interests.dart';
import '../models/interest_option.dart';

class InterestsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _logger = Logger('InterestsService');

  // Get all available interest options for a specific category
  Future<List<InterestOption>> getInterestOptions(String category) async {
    try {
      final snapshot = await _firestore
          .collection('interestOptions')
          .where('category', isEqualTo: category)
          .orderBy('displayOrder')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return InterestOption(
          id: doc.id,
          name: data['name'] ?? '',
          iconPath: data['iconPath'] ?? 'assets/icons/default.png',
        );
      }).toList();
    } catch (e) {
      _logger.warning('Error fetching interest options: $e');
      return [];
    }
  }

  // Store user interests in Firestore
  Future<bool> saveUserInterests(UserInterests interests) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _logger.warning('Cannot save interests: No user is logged in');
        return false;
      }

      // Update in user document
      await _firestore.collection('users').doc(user.uid).update({
        'interests': interests.toMap(),
        'profileCompleted': true,
        'interestsUpdatedAt': FieldValue.serverTimestamp(),
      });

      // Also update in dedicated interests collection for easier querying
      await _firestore.collection('interests').doc(user.uid).set({
        'userId': user.uid,
        'interestData': interests.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      _logger.info('User interests saved successfully');
      return true;
    } catch (e) {
      _logger.warning('Error saving user interests: $e');
      return false;
    }
  }

  // Get current user's interests
  Future<UserInterests?> getCurrentUserInterests() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _logger.warning('Cannot fetch interests: No user is logged in');
        return null;
      }

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists || !doc.data()!.containsKey('interests')) {
        return UserInterests.empty();
      }

      return UserInterests.fromMap(doc.data()!['interests']);
    } catch (e) {
      _logger.warning('Error fetching user interests: $e');
      return null;
    }
  }
  
  // Find users with similar interests
  Future<List<String>> findUsersWithSimilarInterests(String interestCategory, String interestValue) async {
    try {
      final snapshot = await _firestore
          .collection('interests')
          .where('interestData.$interestCategory', isEqualTo: interestValue)
          .limit(20)
          .get();
      
      return snapshot.docs.map((doc) => doc['userId'] as String).toList();
    } catch (e) {
      _logger.warning('Error finding users with similar interests: $e');
      return [];
    }
  }
}
