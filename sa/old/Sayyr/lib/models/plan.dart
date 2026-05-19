import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Plan {
  final String id;
  final String name;
  final DateTime createdAt;
  final List<String> participants;
  final List<Map<String, dynamic>> destinations; // Now guaranteed to be in order
  
  Plan({
    String? id,
    required this.name,
    DateTime? createdAt,
    List<String>? participants,
    List<Map<String, dynamic>>? destinations,
  }) : 
    id = id ?? const Uuid().v4(),
    createdAt = createdAt ?? DateTime.now(),
    participants = participants ?? [],
    destinations = destinations ?? [];
  
  // Create a copy of this Plan with the given fields replaced with the new values
  Plan copyWith({
    String? name,
    List<String>? participants,
    List<Map<String, dynamic>>? destinations,
  }) {
    return Plan(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      participants: participants ?? this.participants,
      destinations: destinations ?? this.destinations,
    );
  }

  // Convert Plan to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'participants': participants,
      'destinations': destinations.map((dest) {
        // Create a new map to avoid modifying the original
        final Map<String, dynamic> cleanDest = Map<String, dynamic>.from(dest);
        
        // Handle latLng object for Firestore compatibility
        if (dest['latLng'] != null) {
          // Check what type of data latLng is
          if (dest['latLng'] is LatLng) {
            // It's a LatLng object
            final latLng = dest['latLng'] as LatLng;
            cleanDest['latitude'] = latLng.latitude;
            cleanDest['longitude'] = latLng.longitude;
          } else if (dest['latLng'] is Map) {
            // It's already a Map with lat/lng keys
            final latLng = dest['latLng'] as Map;
            cleanDest['latitude'] = latLng['lat'] ?? latLng['latitude'];
            cleanDest['longitude'] = latLng['lng'] ?? latLng['longitude'];
          }
          
          // Remove the original latLng to avoid serialization issues
          cleanDest.remove('latLng');
        }
        
        // Handle other potential non-serializable types
        cleanDest.forEach((key, value) {
          if (value is DateTime) {
            cleanDest[key] = value.millisecondsSinceEpoch;
          }
        });
        
        return cleanDest;
      }).toList(),
    };
  }

  // Create Plan from Map
  factory Plan.fromMap(Map<String, dynamic> map) {
    // Process destinations to ensure consistency
    List<Map<String, dynamic>> processedDestinations = [];
    
    if (map['destinations'] != null) {
      final destList = map['destinations'] as List<dynamic>;
      processedDestinations = destList.map((dest) {
        final Map<String, dynamic> destination = Map<String, dynamic>.from(dest);
        
        // Reconstruct latLng if latitude and longitude are available
        if (destination['latitude'] != null && destination['longitude'] != null) {
          destination['latLng'] = {
            'lat': destination['latitude'],
            'lng': destination['longitude']
          };
        }
        
        return destination;
      }).toList();
    }
    
    return Plan(
      id: map['id'],
      name: map['name'],
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      participants: map['participants'] != null 
          ? List<String>.from(map['participants'])
          : [],
      destinations: processedDestinations,
    );
  }
  
  // Move a destination from one position to another
  Plan reorderDestinations(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= destinations.length || 
        newIndex < 0 || newIndex >= destinations.length) {
      return this; // Return unchanged if indices are out of bounds
    }
    
    // Create a copy of the destinations list
    final reorderedDestinations = List<Map<String, dynamic>>.from(destinations);
    
    // Remove the item at old index
    final item = reorderedDestinations.removeAt(oldIndex);
    
    // Insert it at the new index
    reorderedDestinations.insert(newIndex, item);
    
    // Return a new plan with the reordered destinations
    return copyWith(destinations: reorderedDestinations);
  }
}