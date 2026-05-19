import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

/// Gets the appropriate icon for a given place type
IconData getIconForPlaceType(String placeType) {
  final type = placeType.toLowerCase().trim();
  // Treat all food-related places as restaurants
  if (type.contains('restaurant') || type.contains('مطعم') || type.contains('food') || type.contains('cuisine') || type.contains('طعام')) return Icons.restaurant;
  if (type.contains('cafe') || type.contains('coffee') || type.contains('مقهى') || type.contains('كافيه')) return Icons.local_cafe;
  if (type.contains('bar') || type.contains('بار')) return Icons.local_bar;
  if (type.contains('bakery') || type.contains('مخبز') || type.contains('bread')) return Icons.bakery_dining;
  if (type.contains('dessert') || type.contains('ice_cream') || type.contains('حلوى')) return Icons.icecream;
  if (type.contains('tourist') || type.contains('سياح')) return Icons.attractions;
  if (type.contains('landmark') || type.contains('معلم')) return Icons.location_city;
  if (type.contains('store') || type.contains('متجر')) return Icons.storefront;
  if (type.contains('shop') || type.contains('mall') || type.contains('تسوق')) return Icons.shopping_bag;
  if (type.contains('hotel') || type.contains('lodging') || type.contains('فندق') || type.contains('resort') || type.contains('منتجع')) return Icons.hotel;
  if (type.contains('museum') || type.contains('متحف') || type.contains('gallery') || type.contains('معرض')) return Icons.museum;
  if (type.contains('park') || type.contains('حديقة') || type.contains('garden')) return Icons.park;
  if (type.contains('mosque') || type.contains('مسجد')) return Icons.mosque;
  if (type.contains('stadium') || type.contains('استاد') || type.contains('sport')) return Icons.sports_soccer;
  if (type.contains('gym') || type.contains('fitness') || type.contains('رياضة')) return Icons.fitness_center;
  if (type.contains('salon') || type.contains('beauty') || type.contains('تجميل') || type.contains('barber') || type.contains('حلاق')) return Icons.spa;
  if (type.contains('supermarket') || type.contains('grocery') || type.contains('سوبرماركت')) return Icons.shopping_cart;
  if (type.contains('library') || type.contains('مكتبة')) return Icons.menu_book;
  if (type.contains('cinema') || type.contains('movie') || type.contains('سينما')) return Icons.movie;
  if (type.contains('school') || type.contains('مدرسة') || type.contains('university') || type.contains('جامعة')) return Icons.school;
  if (type.contains('pharmacy') || type.contains('صيدلية')) return Icons.local_pharmacy;
  if (type.contains('point_of_interest')) return Icons.explore;
  return Icons.place;
}

/// Gets the appropriate color for a given place type
Color getColorForPlaceType(BuildContext context, String placeType) {
  final type = placeType.toLowerCase().trim();
  // Treat all food-related places as restaurants with the same color
  if (type.contains('restaurant') || type.contains('مطعم') || type.contains('food') || type.contains('طعام')) return Colors.orange[700]!;
  if (type.contains('cafe') || type.contains('مقهى') || type.contains('coffee')) return Colors.brown[600]!;
  if (type.contains('bar') || type.contains('بار')) return Colors.purple[600]!;
  // Change tourist attraction color to make it more distinct from restaurant
  if (type.contains('tourist') || type.contains('سياح')) return Colors.blue[700]!;
  if (type.contains('landmark') || type.contains('معلم')) return Colors.indigo[600]!;
  if (type.contains('store') || type.contains('متجر')) return Colors.green[600]!;
  if (type.contains('shop') || type.contains('mall') || type.contains('تسوق')) return Colors.pink[400]!;
  if (type.contains('hotel') || type.contains('lodging') || type.contains('فندق')) return Colors.lightBlue[600]!;
  if (type.contains('museum') || type.contains('متحف')) return Colors.amber[700]!;
  if (type.contains('park') || type.contains('حديقة')) return Colors.green[700]!;
  if (type.contains('mosque') || type.contains('مسجد')) return Colors.teal[700]!;
  if (type.contains('stadium') || type.contains('استاد')) return Colors.deepOrange[600]!;
  if (type.contains('gym') || type.contains('fitness')) return Colors.deepPurple[600]!;
  if (type.contains('salon') || type.contains('beauty')) return Colors.pink[600]!;
  if (type.contains('bakery') || type.contains('مخبز')) return Colors.brown[400]!;
  if (type.contains('supermarket') || type.contains('grocery')) return Colors.blueGrey[600]!;
  if (type.contains('point_of_interest')) return Colors.cyan[700]!;
  return Theme.of(context).primaryColor;
}

/// Translates place types to localized strings based on current locale
String getLocalizedPlaceType(BuildContext context, String placeType) {
  final localizations = AppLocalizations.of(context)!;
  final type = placeType.toLowerCase().trim();
  
  if (type.contains('cafe') || type.contains('coffee') || type.contains('coffee_shop')) {
    return localizations.placeTypeCafe;
  }
  // Ensure all food-related places get translated as "restaurant"
  if (type.contains('restaurant') || type.contains('eatery') || type.contains('dining') || 
      type.contains('food') || type.contains('cuisine') || type.contains('fast_food')) {
    return localizations.placeTypeRestaurant;
  }
  if (type.contains('bakery') || type.contains('pastry')) return localizations.placeTypeBakery;
  if (type.contains('bar')) return localizations.placeTypeBar;
  if (type.contains('tourist_attraction')) return localizations.placeTypeTouristAttraction;
  if (type.contains('landmark')) return localizations.placeTypeLandmark;
  if (type.contains('point_of_interest')) return localizations.placeTypePointOfInterest;
  if (type.contains('store') || type.contains('retail')) return localizations.placeTypeStore;
  if (type.contains('shopping_mall') || type.contains('mall')) return localizations.placeTypeShoppingMall;
  if (type.contains('clothing') || type.contains('fashion')) return localizations.placeTypeClothing;
  if (type.contains('hotel') || type.contains('lodging')) return localizations.placeTypeHotel;
  if (type.contains('resort')) return localizations.placeTypeResort;
  if (type.contains('museum')) return localizations.placeTypeMuseum;
  if (type.contains('art_gallery') || type.contains('gallery')) return localizations.placeTypeArtGallery;
  if (type.contains('park')) return localizations.placeTypePark;
  if (type.contains('mosque')) return localizations.placeTypeMosque;
  if (type.contains('stadium') || type.contains('arena')) return localizations.placeTypeStadium;
  if (type.contains('gym') || type.contains('fitness')) return localizations.placeTypeGym;
  if (type.contains('salon') || type.contains('beauty')) return localizations.placeTypeSalon;
  if (type.contains('barber') || type.contains('hair')) return localizations.placeTypeBarber;
  if (type.contains('supermarket') || type.contains('grocery')) return localizations.placeTypeSupermarket;
  if (type.contains('library')) return localizations.placeTypeLibrary;
  if (type.contains('movie_theater') || type.contains('cinema')) return localizations.placeTypeCinema;
  if (type.contains('school')) return localizations.placeTypeSchool;
  if (type.contains('university')) return localizations.placeTypeUniversity;
  if (type.contains('pharmacy')) return localizations.placeTypePharmacy;
  if (type.contains('hospital')) return localizations.placeTypeHospital;
  if (type.contains('spa') || type.contains('massage')) return localizations.placeTypeSpa;
  if (type.contains('entertainment')) return localizations.placeTypeEntertainment;
  if (type.contains('electronics')) return localizations.placeTypeElectronics;
  
  // If already localized (contains Arabic characters), return as is
  if (type.contains('مطعم') || type.contains('مقهى') || type.contains('بار') || 
      type.contains('طعام') || type.contains('سياحي') || type.contains('متجر')) {
    return placeType;
  }
  
  // Default fallback
  if (placeType.isEmpty) return localizations.placeTypeDestination;
  
  // Format unknown types nicely
  if (placeType == placeType.toUpperCase() && placeType.length > 1) {
    return placeType[0] + placeType.substring(1).toLowerCase();
  }
  
  return placeType.replaceAll('_', ' ').split(' ').map((word) => 
    word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1)
  ).join(' ');
}

/// Extracts the main place type from a place data map
String extractPlaceType(Map<String, dynamic> place) {
  String placeType = '';
  if (place['types'] != null && place['types'] is List && (place['types'] as List).isNotEmpty) {
    final types = place['types'] as List;
    final typePriorities = [
      'cafe', 'coffee_shop', 'coffee', 'restaurant', 'food', 'bakery', 'bar',
      'hotel', 'lodging', 'museum', 'park', 'tourist_attraction',
      'shopping_mall', 'store', 'supermarket', 'point_of_interest'
    ];
    for (final priorityType in typePriorities) {
      if (types.any((t) => t.toString().toLowerCase().contains(priorityType))) {
        placeType = types.firstWhere(
          (t) => t.toString().toLowerCase().contains(priorityType),
          orElse: () => '',
        ).toString();
        break;
      }
    }
    if (placeType.isEmpty) {
      for (final type in types) {
        final typeStr = type.toString().toLowerCase();
        if (typeStr != 'establishment' && typeStr != 'point_of_interest') {
          placeType = type.toString();
          break;
        }
      }
    }
    placeType = placeType.isEmpty && types.isNotEmpty ? types.first.toString() : placeType;
  } else if (place['placeType'] != null && place['placeType'].toString().isNotEmpty) {
    placeType = place['placeType'].toString();
  } else if (place['primaryType'] != null && place['primaryType'].toString().isNotEmpty) {
    placeType = place['primaryType'].toString();
  }
  return placeType;
}
