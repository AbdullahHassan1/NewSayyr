import 'package:flutter/material.dart';

// Map of icon identifiers to constant IconData
const Map<String, IconData> kAvailableIconsMap = {
  'favorite': Icons.favorite,
  'restaurant': Icons.restaurant,
  'local_cafe': Icons.local_cafe,
  'attractions': Icons.attractions,
  'hiking': Icons.hiking,
  'beach_access': Icons.beach_access,
  'shopping_bag': Icons.shopping_bag,
  'theater_comedy': Icons.theater_comedy,
  'movie': Icons.movie,
  'museum': Icons.museum,
  'park': Icons.park,
  'hotel': Icons.hotel,
  'sports_soccer': Icons.sports_soccer,
  'fitness_center': Icons.fitness_center,
  'spa': Icons.spa,
  'local_mall': Icons.local_mall,
  
  // Add more place-related icons for consistency
  'place': Icons.place,
  'local_bar': Icons.local_bar,
  'bakery_dining': Icons.bakery_dining,
  'icecream': Icons.icecream,
  'location_city': Icons.location_city,
  'storefront': Icons.storefront,
  'mosque': Icons.mosque,
  'shopping_cart': Icons.shopping_cart,
  'menu_book': Icons.menu_book,
  'school': Icons.school,
  'local_pharmacy': Icons.local_pharmacy,
  'explore': Icons.explore,
};

// Helper function to find identifier by IconData (for saving)
String? getIconIdentifier(IconData iconData) {
  for (var entry in kAvailableIconsMap.entries) {
    if (entry.value.codePoint == iconData.codePoint && entry.value.fontFamily == iconData.fontFamily) {
      return entry.key;
    }
  }
  return null; // Or return a default identifier like 'folder'
}

// Helper function to get icon by name with fallback
IconData getIconByName(String name) {
  return kAvailableIconsMap[name] ?? Icons.place;
}
