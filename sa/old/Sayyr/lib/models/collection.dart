import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Collection {
  final String id;
  final String name;
  final String iconIdentifier; // Changed from codePoint/fontFamily
  final int colorValue;
  final bool isDefault;
  final DateTime createdAt;

  Collection({
    required this.id,
    required this.name,
    required this.iconIdentifier, // Changed
    required this.colorValue,
    this.isDefault = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconIdentifier': iconIdentifier, // Changed
      'colorValue': colorValue,
      'isDefault': isDefault,
      'createdAt': createdAt,
    };
  }

  // Convert to a Firestore-compatible Map
  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'name': name,
      'iconIdentifier': iconIdentifier, // Changed
      'colorValue': colorValue,
      'isDefault': isDefault,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from a Map
  static Collection fromMap(Map<String, dynamic> map) {
    DateTime createdAt;
    if (map['createdAt'] is Timestamp) {
      createdAt = (map['createdAt'] as Timestamp).toDate();
    } else if (map['createdAt'] is DateTime) {
      createdAt = map['createdAt'] as DateTime;
    } else {
      createdAt = DateTime.now();
    }

    return Collection(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      iconIdentifier: map['iconIdentifier'] ?? 'favorite', // Changed, provide default identifier
      colorValue: map['colorValue'] ?? 0xFF2196F3, // Use integer literal for default blue
      isDefault: map['isDefault'] ?? false,
      createdAt: createdAt,
    );
  }

  // Create a copy with modified fields
  Collection copyWith({
    String? id,
    String? name,
    String? iconIdentifier, // Changed
    int? colorValue,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Collection(
      id: id ?? this.id,
      name: name ?? this.name,
      iconIdentifier: iconIdentifier ?? this.iconIdentifier, // Changed
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Get the color as a Color
  Color get color => Color(colorValue);

  // Convert to a format used by the UI for displaying collections
  Map<String, dynamic> toUiMap() {
    return {
      'id': id,
      'name': name,
      'iconIdentifier': iconIdentifier, // Return identifier
      'color': color,
      'isDefault': isDefault,
      'count': 0, // This will be set separately
    };
  }
}
