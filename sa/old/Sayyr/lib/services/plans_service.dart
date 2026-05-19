import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sayyr/models/plan.dart';

class PlansService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Get current user ID or throw an error if not logged in
  static String _getUserId() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be logged in to manage plans');
    }
    return user.uid;
  }
  
  // Reference to the user's plans collection
  static CollectionReference _getPlansCollection() {
    final userId = _getUserId();
    return _firestore.collection('users').doc(userId).collection('plans');
  }
  
  // Get all plans
  static Future<List<Plan>> getPlans() async {
    try {
      final querySnapshot = await _getPlansCollection()
          .orderBy('createdAt', descending: true)
          .get();
          
      return querySnapshot.docs
          .map((doc) => Plan.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();
          
    } catch (e) {
      debugPrint('Error loading plans: $e');
      return [];
    }
  }
  
  // Save a new plan
  static Future<bool> savePlan(Plan plan) async {
    try {
      await _getPlansCollection().doc(plan.id).set(plan.toMap());
      return true;
    } catch (e) {
      debugPrint('Error saving plan: $e');
      return false;
    }
  }
  
  // Get a plan by ID
  static Future<Plan?> getPlanById(String id) async {
    try {
      final docSnapshot = await _getPlansCollection().doc(id).get();
      
      if (!docSnapshot.exists) {
        return null;
      }
      
      return Plan.fromMap({
        ...docSnapshot.data() as Map<String, dynamic>,
        'id': docSnapshot.id
      });
    } catch (e) {
      debugPrint('Error finding plan: $e');
      return null;
    }
  }
  
  // Delete a plan
  static Future<bool> deletePlan(String id) async {
    try {
      await _getPlansCollection().doc(id).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting plan: $e');
      return false;
    }
  }
  
  // Update a plan
  static Future<bool> updatePlan(Plan updatedPlan) async {
    try {
      await _getPlansCollection().doc(updatedPlan.id).update(updatedPlan.toMap());
      return true;
    } catch (e) {
      debugPrint('Error updating plan: $e');
      return false;
    }
  }
}