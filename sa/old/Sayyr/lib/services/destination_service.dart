import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'config_service.dart';
import 'language_service.dart';

class DestinationService {
  String _apiKey = '';
  
  // Add request timeout duration
  final Duration _requestTimeout = const Duration(seconds: 8);
  
  // Add client with timeout
  final http.Client _client = http.Client();
  
  // Language service for getting user's preferred language
  final LanguageService _languageService = LanguageService();
  
  // Get current language code
  Future<String> _getLanguageCode() async {
    return await _languageService.getSavedLanguageCode();
  }

  // Initialize API key from ConfigService
  Future<void> _ensureApiKey() async {
    if (_apiKey.isEmpty) {
      _apiKey = await ConfigService.instance.getGoogleMapsApiKey();
    }
  }

  Future<List<Map<String, dynamic>>> searchPlacesByQuery({
    required LatLng location,
    required String query,
    int radius = 5000,
  }) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();

    try {
      final trimmedQuery = query.trim();
      if (trimmedQuery.isEmpty) {
        return [];
      }

      debugPrint('Searching places by raw query: $trimmedQuery');

      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/textsearch/json'
        '?query=${Uri.encodeComponent(trimmedQuery)}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=$radius'
        '&language=$languageCode'
        '&key=$_apiKey'
      );

      final response = await _client.get(url).timeout(_requestTimeout, onTimeout: () {
        debugPrint('Raw query search request timed out');
        throw TimeoutException('API request timed out');
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data.containsKey('results')) {
          final places = (data['results'] as List).map((place) => _formatLegacydestinationData(place)).toList();
          debugPrint('Found ${places.length} places for raw query: $trimmedQuery');
          places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
          return places;
        }

        debugPrint('No raw query results: ${response.body.substring(0, min(200, response.body.length))}');
        return [];
      }

      debugPrint('Raw query search failed: ${response.statusCode}');
      return [];
    } catch (e) {
      debugPrint('Error searching places by raw query: $e');
      return [];
    }
  }

  // Cache for travel times
  final Map<String, Map<String, dynamic>> _travelTimeCache = {};
  
  // Cache expiration
  final Duration _travelTimeCacheExpiration = const Duration(minutes: 15);
  final Map<String, DateTime> _travelTimeCacheTimestamps = {};
  
  // Clear all caches (useful when language changes)
  void clearCaches() {
    _travelTimeCache.clear();
    _travelTimeCacheTimestamps.clear();
    debugPrint('DestinationService caches cleared');
  }
  
  // Get top-rated places using Google Places API with timeout
  Future<List<Map<String, dynamic>>> getTopRatedDestinations(LatLng location) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Fetching top rated places at: ${location.latitude},${location.longitude}");
      
      // Use Text Search API instead of Nearby Search
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/textsearch/json'
        '?query=${Uri.encodeComponent("tourist attractions")}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=10000'
        '&language=$languageCode'
        '&key=$_apiKey'
      );
      
      final response = await _client.get(url)
        .timeout(_requestTimeout, onTimeout: () {
          debugPrint("Top rated places request timed out");
          throw TimeoutException("API request timed out");
        });
      
      debugPrint("Top rated API response status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data.containsKey('results')) {
          final places = (data['results'] as List).map((place) => _formatLegacydestinationData(place)).toList();
          debugPrint("Found ${places.length} top rated places");
          places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
          return places;
        } else {
          debugPrint("No places found in response: ${response.body.substring(0, min(200, response.body.length))}");
          return [];
        }
      } else {
        debugPrint("Failed to fetch top rated places: ${response.statusCode}, Response: ${response.body.substring(0, min(200, response.body.length))}");
        return _fallbackToLegacyAPI(location, 'tourist_attraction'); // Change fallback type to match
      }
    } catch (e) {
      debugPrint("Error getting top rated places: $e");
      // Fallback to legacy API
      return _fallbackToLegacyAPI(location, 'tourist_attraction'); // Change fallback type to match
    }
  }

  // Get nearby restaurants with timeout
  Future<List<Map<String, dynamic>>> getNearbyRestaurants(LatLng location) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Fetching nearby restaurants at: ${location.latitude},${location.longitude}");
      
      // Use Text Search API instead of Nearby Search
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/textsearch/json'
        '?query=${Uri.encodeComponent(languageCode == "ar" ? "مطعم" : "restaurant")}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=5000'
        '&language=$languageCode'
        '&key=$_apiKey'
      );
      
      final response = await _client.get(url)
        .timeout(_requestTimeout, onTimeout: () {
          debugPrint("Restaurant request timed out");
          throw TimeoutException("API request timed out");
        });
      
      debugPrint("Restaurants API response status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data.containsKey('results')) {
          final places = (data['results'] as List).map((place) {
            // Make sure to add 'restaurant' to types if it's missing
            var formattedPlace = _formatLegacydestinationData(place);
            if (formattedPlace['types'] == null) {
              formattedPlace['types'] = ['restaurant'];
            } else if (formattedPlace['types'] is List && !(formattedPlace['types'] as List).contains('restaurant')) {
              (formattedPlace['types'] as List).add('restaurant');
            }
            return formattedPlace;
          }).toList();
          
          debugPrint("Found ${places.length} restaurants");
          return places;
        } else {
          debugPrint("No restaurants found in response");
          return _fallbackToLegacyAPI(location, 'restaurant');
        }
      } else {
        debugPrint("Failed to fetch restaurants: ${response.statusCode}, Response: ${response.body.substring(0, min(200, response.body.length))}");
        return _fallbackToLegacyAPI(location, 'restaurant');
      }
    } catch (e) {
      debugPrint("Error getting restaurants: $e");
      // Fallback to legacy API
      return _fallbackToLegacyAPI(location, 'restaurant');
    }
  }

  // Get nearby coffee shops with timeout
  Future<List<Map<String, dynamic>>> getNearbyCoffeeShops(LatLng location) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Fetching nearby cafes at: ${location.latitude},${location.longitude}");
      
      // Use Text Search API instead of Nearby Search
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/textsearch/json'
        '?query=${Uri.encodeComponent(languageCode == "ar" ? "مقهى" : "cafe")}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=5000'
        '&language=$languageCode'
        '&key=$_apiKey'
      );
      
      final response = await _client.get(url)
        .timeout(_requestTimeout, onTimeout: () {
          debugPrint("Cafe request timed out");
          throw TimeoutException("API request timed out");
        });
      
      debugPrint("Cafes API response status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data.containsKey('places')) {
          final places = (data['results'] as List).map((place) {
            // Make sure to add 'cafe' to types if it's missing
            var formattedPlace = _formatLegacydestinationData(place);
            if (formattedPlace['types'] == null) {
              formattedPlace['types'] = ['cafe'];
            } else if (formattedPlace['types'] is List && !(formattedPlace['types'] as List).contains('cafe')) {
              (formattedPlace['types'] as List).add('cafe');
            }
            return formattedPlace;
          }).toList();
          
          debugPrint("Found ${places.length} cafes");
          return places;
        } else {
          debugPrint("No cafes found in response");
          return _fallbackToLegacyAPI(location, 'cafe');
        }
      } else {
        debugPrint("Failed to fetch cafes: ${response.statusCode}, Response: ${response.body.substring(0, min(200, response.body.length))}");
        return _fallbackToLegacyAPI(location, 'cafe');
      }
    } catch (e) {
      debugPrint("Error getting cafes: $e");
      // Fallback to legacy API
      return _fallbackToLegacyAPI(location, 'cafe');
    }
  }

  // Fallback to legacy Places API if the new one fails
  Future<List<Map<String, dynamic>>> _fallbackToLegacyAPI(LatLng location, String type) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Falling back to legacy Places API for $type");
      
      final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
          '?location=${location.latitude},${location.longitude}'
          '&radius=5000'
          '&type=$type'
          '&language=$languageCode'
          '&key=$_apiKey'
          '&limit=10'; // Limit to 10 places if supported

      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          final results = data['results'] as List;
          debugPrint("Found ${results.length} places with legacy API");
          
          // Ensure type is added to all results
          return results.take(10).map((place) {
            var formattedPlace = _formatLegacydestinationData(place);
            
            // Make sure the specific type is included
            if (formattedPlace['types'] == null) {
              formattedPlace['types'] = [type];
            } else if (formattedPlace['types'] is List && !(formattedPlace['types'] as List).contains(type)) {
              (formattedPlace['types'] as List).add(type);
            }
            
            return formattedPlace;
          }).toList();
        }
      }
      
      debugPrint("Legacy API also failed");
      return [];
    } catch (e) {
      debugPrint("Error in legacy fallback: $e");
      return [];
    }
  }

  // Format place data from legacy Places API
  Map<String, dynamic> _formatLegacydestinationData(dynamic place) {
    try {
      String? photoUrl;
      if (place.containsKey('photos') && 
          place['photos'] != null && 
          (place['photos'] as List).isNotEmpty) {
        final photo = place['photos'][0];
        if (photo != null && photo['photo_reference'] != null) {
          photoUrl = 'https://maps.googleapis.com/maps/api/place/photo'
              '?maxwidth=400'
              '&photoreference=${photo['photo_reference']}'
              '&key=$_apiKey';
        }
      }
      
      // For legacy API, name and vicinity should already be in Arabic since we set the language parameter
      String placeId = 'unknown';
      if (place.containsKey('place_id') && place['place_id'] != null) {
        placeId = place['place_id'];
      }
      
      // Extract types safely
      List<String> types = [];
      if (place.containsKey('types') && place['types'] != null) {
        types = List<String>.from(place['types']);
      }
      
      // For tourist attractions from search, ensure the type is added
      if (place['name'] != null) {
        String name = place['name'].toString().toLowerCase();
        if ((name.contains('متحف') || 
             name.contains('معرض') || 
             name.contains('تاريخ') ||
             name.contains('سياح') ||
             name.contains('قلعة') ||
             name.contains('قصر') ||
             name.contains('آثار') ||
             name.contains('تراث')) && 
            !types.contains('tourist_attraction')) {
          types.add('tourist_attraction');
        }
      }
      
      // Extract location information
      LatLng? latLng;
      if (place.containsKey('geometry') && 
          place['geometry'].containsKey('location')) {
        latLng = LatLng(
          place['geometry']['location']['lat'],
          place['geometry']['location']['lng']
        );
      }
      
      // Ensure address is available from either vicinity or formatted_address (critical fix)
      String address = 'عنوان غير متوفر'; // Default in Arabic
      if (place.containsKey('vicinity') && place['vicinity'] != null && place['vicinity'].isNotEmpty) {
        address = place['vicinity'];
      } else if (place.containsKey('formatted_address') && place['formatted_address'] != null) {
        address = place['formatted_address'];
      }
      
      return {
        'id': placeId,
        'name': place['name'] ?? 'وجهة غير معروف', // Default in Arabic
        'address': address,
        'rating': place['rating'] != null ? (place['rating'] is double ? place['rating'] : (place['rating'] as num).toDouble()) : 0.0,
        'imageUrl': photoUrl,
        'types': types,
        'latitude': latLng?.latitude,
        'longitude': latLng?.longitude,
        'latLng': latLng,
      };
    } catch (e) {
      debugPrint("Error formatting legacy place data: $e");
      // Return minimal data to avoid null errors
      return {
        'id': place['place_id'] ?? 'unknown',
        'name': place['name'] ?? 'وجهة غير معروف', // Default in Arabic
        'address': place['vicinity'] ?? place['formatted_address'] ?? 'عنوان غير متوفر', // Try both address fields
        'rating': 0.0,
        'types': <String>[],
      };
    }
  }

  // Get recommended places
  Future<List<Map<String, dynamic>>> getRecommendedDestination(LatLng location) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Fetching recommended places at: ${location.latitude},${location.longitude}");
      
      // Use Text Search API instead of Nearby Search
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/textsearch/json'
        '?query=${Uri.encodeComponent("tourist attractions")}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=5000'
        '&language=$languageCode'
        '&key=$_apiKey'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && (data['results'] as List).isNotEmpty) {
          final places = (data['results'] as List).map((place) => _formatLegacydestinationData(place)).toList();
          debugPrint("Found ${places.length} recommended places");
          return places;
        } else {
          debugPrint("No recommended places found, using fallback");
          return _getDefaultDestinations(location);
        }
      } else {
        debugPrint("Failed to fetch recommended places: ${response.statusCode}");
        return _getDefaultDestinations(location);
      }
    } catch (e) {
      debugPrint("Error getting recommended places: $e");
      return _getDefaultDestinations(location);
    }
  }

  // Fallback method to get generic places
  Future<List<Map<String, dynamic>>> _getDefaultDestinations(LatLng location) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Fetching default places as fallback");
      
      // Use Text Search API instead of Nearby Search
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/textsearch/json'
        '?query=${Uri.encodeComponent("point of interest")}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=5000'
        '&language=$languageCode'
        '&key=$_apiKey'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data.containsKey('results')) {
          final places = (data['results'] as List).map((place) => _formatLegacydestinationData(place)).toList();
          debugPrint("Found ${places.length} default places");
          return places;
        }
      }
      
      // If new API fails, try legacy API
      return _fallbackToLegacyAPI(location, 'point_of_interest');
    } catch (e) {
      debugPrint("Error getting default places: $e");
      return _fallbackToLegacyAPI(location, 'point_of_interest');
    }
  }

  // Get neighborhood from reverse geocoding
  Future<String> getNeighborhood(LatLng location, {required String language}) async {
    await _ensureApiKey();
    try {
      final url = 'https://maps.googleapis.com/maps/api/geocode/json'
          '?latlng=${location.latitude},${location.longitude}'
          '&language=$language'
          '&key=$_apiKey';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;

        if (results.isNotEmpty) {
          final addressComponents = results[0]['address_components'] as List;
          // Find neighborhood component
          for (var component in addressComponents) {
            final types = component['types'] as List;
            if (types.contains('sublocality') || types.contains('neighborhood')) {
              return component['long_name'];
            }
          }
          // If no specific neighborhood found, try to get a locality or administrative area
          for (var component in addressComponents) {
            final types = component['types'] as List;
            if (types.contains('locality') || types.contains('administrative_area_level_2')) {
              return component['long_name'];
            }
          }
          return 'Unknown';
        } else {
          return 'Unknown';
        }
      } else {
        return 'Unknown';
      }
    } catch (e) {
      debugPrint("Error getting neighborhood: $e");
      return 'Unknown';
    }
  }

  // Get detailed place information using Places API
  Future<Map<String, dynamic>> getDestinationDetails(String placeId) async {
    await _ensureApiKey();
    try {
      debugPrint("Fetching details for place ID: $placeId");
      
      // Check if we're using new Places API ID format (starts with "places/") or legacy format
      if (placeId.startsWith('places/')) {
        // New Places API
        return _getDestinationDetailsNewApi(placeId);
      } else {
        // Legacy Places API 
        return _getDestinationDetailsLegacyApi(placeId);
      }
    } catch (e) {
      debugPrint("Error getting place details: $e");
      return {
        'id': placeId,
        'error': 'Failed to fetch place details',
      };
    }
  }
  
  // Get place details using the new Places API
  Future<Map<String, dynamic>> _getDestinationDetailsNewApi(String placeId) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      final url = Uri.parse('https://places.googleapis.com/v1/$placeId');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask': 'id,displayName,formattedAddress,location,websiteUri,nationalPhoneNumber,'
              'rating,userRatingCount,priceLevel,editorialSummary,regularOpeningHours,openingHours,photos,types,'
              'plusCode,primaryTypeDisplayName,primaryType,accessibilityOptions,dineIn,reservable,servesBreakfast,'
              'servesLunch,servesDinner,servesBeer,servesWine,servesVegetarianFood,currentOpeningHours,reviews',
          'Accept-Language': languageCode
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Extract photo URLs
        List<String> photoUrls = [];
        if (data.containsKey('photos') && data['photos'] is List) {
          for (var photo in data['photos']) {
            if (photo.containsKey('name')) {
              photoUrls.add('https://places.googleapis.com/v1/${photo['name']}/media?key=$_apiKey&maxHeightPx=800&maxWidthPx=800');
            }
          }
        }
        
        // Extract opening hours information
        bool? isOpen;
        List<String> weekdayDescriptions = [];
        Map<String, dynamic> openingPeriods = {};
        
        // First try current opening hours (more detailed)
        if (data.containsKey('currentOpeningHours')) {
          if (data['currentOpeningHours'].containsKey('openNow')) {
            isOpen = data['currentOpeningHours']['openNow'];
          }
          
          if (data['currentOpeningHours'].containsKey('weekdayDescriptions')) {
            weekdayDescriptions = List<String>.from(data['currentOpeningHours']['weekdayDescriptions']);
          }
          
          if (data['currentOpeningHours'].containsKey('periods')) {
            openingPeriods = data['currentOpeningHours']['periods'];
          }
        } 
        // Fallback to regular opening hours
        else if (data.containsKey('regularOpeningHours')) {
          if (data['regularOpeningHours'].containsKey('openNow')) {
            isOpen = data['regularOpeningHours']['openNow'];
          }
          
          if (data['regularOpeningHours'].containsKey('weekdayDescriptions')) {
            weekdayDescriptions = List<String>.from(data['regularOpeningHours']['weekdayDescriptions']);
          }
          
          if (data['regularOpeningHours'].containsKey('periods')) {
            openingPeriods = data['regularOpeningHours']['periods'];
          }
        }
        // Fallback to basic opening hours
        else if (data.containsKey('openingHours')) {
          if (data['openingHours'].containsKey('openNow')) {
            isOpen = data['openingHours']['openNow'];
          }
          
          if (data['openingHours'].containsKey('weekdayDescriptions')) {
            weekdayDescriptions = List<String>.from(data['openingHours']['weekdayDescriptions']);
          }
        }
        
        // Get location coordinates
        LatLng? destination;
        if (data.containsKey('location') && 
            data['location'].containsKey('latitude') && 
            data['location'].containsKey('longitude')) {
          destination = LatLng(
            data['location']['latitude'],
            data['location']['longitude']
          );
        }
        
        // Use the Arabic name directly since we requested Arabic
        String destinationName = 'وجهة غير معروف'; // Default in Arabic
        if (data['displayName'] != null) {
          destinationName = data['displayName']['text'] ?? 'وجهة غير معروف';
        }
        
        // Extract editorial summary if available (improve detection)
        String? editorialSummary;
        if (data.containsKey('editorialSummary') && 
            data['editorialSummary'] != null) {
          if (data['editorialSummary'].containsKey('text')) {
            editorialSummary = data['editorialSummary']['text'];
          } else if (data['editorialSummary'].containsKey('overview')) {
            editorialSummary = data['editorialSummary']['overview'];
          }
        }
        
        // Debug the editorial summary
        if (editorialSummary != null) {
          debugPrint("Found editorial summary: ${editorialSummary.substring(0, min(50, editorialSummary.length))}...");
        } else {
          debugPrint("No editorial summary found for this place");
        }
        
        // Extract reviews if available
        List<Map<String, dynamic>> reviews = [];
        if (data.containsKey('reviews') && data['reviews'] is List) {
          for (var review in data['reviews']) {
            Map<String, dynamic> formattedReview = {
              'authorName': review['authorAttribution']?['displayName'] ?? 'Anonymous',
              'authorPhotoUrl': review['authorAttribution']?['photoUri'],
              'rating': review['rating'] ?? 0,
              'text': review['text']?['text'] ?? '',
              'time': review['relativePublishTimeDescription'] ?? '',
            };
            reviews.add(formattedReview);
          }
        }
        
        // Extract additional attributes
        Map<String, dynamic> attributes = {};
        
        // Food and dining attributes
        if (data.containsKey('dineIn')) attributes['dineIn'] = data['dineIn'];
        if (data.containsKey('reservable')) attributes['reservable'] = data['reservable'];
        if (data.containsKey('servesBreakfast')) attributes['servesBreakfast'] = data['servesBreakfast'];
        if (data.containsKey('servesLunch')) attributes['servesLunch'] = data['servesLunch'];
        if (data.containsKey('servesDinner')) attributes['servesDinner'] = data['servesDinner'];
        if (data.containsKey('servesBeer')) attributes['servesBeer'] = data['servesBeer'];
        if (data.containsKey('servesWine')) attributes['servesWine'] = data['servesWine'];
        if (data.containsKey('servesVegetarianFood')) attributes['servesVegetarianFood'] = data['servesVegetarianFood'];
        
        // Accessibility attributes
        if (data.containsKey('accessibilityOptions')) {
          attributes['accessibilityOptions'] = data['accessibilityOptions'];
        }
        
        // Primary type info
        String? primaryType;
        if (data.containsKey('primaryType')) {
          primaryType = data['primaryType'];
        }
        
        String? primaryTypeDisplay;
        if (data.containsKey('primaryTypeDisplayName')) {
          if (data['primaryTypeDisplayName'].containsKey('text')) {
            primaryTypeDisplay = data['primaryTypeDisplayName']['text'];
          }
        }
        
        return {
          'id': data['id'] ?? placeId,
          'name': destinationName,
          'address': data['formattedAddress'] ?? 'عنوان غير متوفر', // Default in Arabic
          'latitude': destination?.latitude,
          'longitude': destination?.longitude,
          'latLng': destination,
          'phoneNumber': data['nationalPhoneNumber'],
          'website': data['websiteUri'],
          'rating': data['rating']?.toDouble() ?? 0.0,
          'userRatingsTotal': data['userRatingCount'],
          'priceLevel': data['priceLevel'],
          'isOpen': isOpen,
          'openingHours': weekdayDescriptions,
          'openingPeriods': openingPeriods,
          'photoUrls': photoUrls,
          'imageUrl': photoUrls.isNotEmpty ? photoUrls[0] : null,
          'types': data['types'] is List ? List<String>.from(data['types']) : [],
          'primaryType': primaryType,
          'primaryTypeDisplay': primaryTypeDisplay,
          'editorialSummary': editorialSummary,
          'plusCode': data['plusCode']?['globalCode'],
          'reviews': reviews,
          'attributes': attributes,
        };
      } else {
        debugPrint("Failed to fetch place details: ${response.statusCode}, Response: ${response.body.substring(0, min(200, response.body.length))}");
        return {
          'id': placeId,
          'error': 'Failed to fetch place details: ${response.statusCode}',
        };
      }
    } catch (e) {
      debugPrint("Error fetching place details: $e");
      return {
        'id': placeId,
        'error': 'Error: $e',
      };
    }
  }
  
  // Get place details using the legacy Places API
  Future<Map<String, dynamic>> _getDestinationDetailsLegacyApi(String placeId) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      final url = 'https://maps.googleapis.com/maps/api/place/details/json'
          '?place_id=$placeId'
          '&language=$languageCode'
          '&fields=place_id,name,formatted_address,geometry,formatted_phone_number,website,'
          'rating,user_ratings_total,price_level,opening_hours,photos,types,reviews,editorial_summary'
          '&key=$_apiKey';

      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          final result = data['result'];
          
          // Extract photo URLs
          List<String> photoUrls = [];
          if (result.containsKey('photos') && result['photos'] is List) {
            for (var photo in result['photos']) {
              if (photo.containsKey('photo_reference')) {
                photoUrls.add('https://maps.googleapis.com/maps/api/place/photo'
                    '?maxwidth=800'
                    '&photoreference=${photo['photo_reference']}'
                    '&key=$_apiKey');
              }
            }
          }
          
          // Extract opening hours information
          bool? isOpen;
          List<String> weekdayDescriptions = [];
          if (result.containsKey('opening_hours')) {
            if (result['opening_hours'].containsKey('open_now')) {
              isOpen = result['opening_hours']['open_now'];
            }
            
            if (result['opening_hours'].containsKey('weekday_text')) {
              weekdayDescriptions = List<String>.from(result['opening_hours']['weekday_text']);
            }
          }
          
          // Get location coordinates
          LatLng? location;
          if (result.containsKey('geometry') && 
              result['geometry'].containsKey('location')) {
            location = LatLng(
              result['geometry']['location']['lat'],
              result['geometry']['location']['lng']
            );
          }
          
          // Extract reviews if available
          List<Map<String, dynamic>> reviews = [];
          if (result.containsKey('reviews') && result['reviews'] is List) {
            debugPrint("Found ${result['reviews'].length} reviews in legacy API response");
            for (var review in result['reviews']) {
              Map<String, dynamic> formattedReview = {
                'authorName': review['author_name'] ?? 'Anonymous',
                'authorPhotoUrl': review['profile_photo_url'],
                'rating': review['rating'] ?? 0,
                'text': review['text'] ?? '',
                'time': review['relative_time_description'] ?? '',
              };
              reviews.add(formattedReview);
            }
          } else {
            debugPrint("No reviews found in legacy API response");
          }
          
          // Extract editorial summary if available
          String? editorialSummary;
          if (result.containsKey('editorial_summary') && 
              result['editorial_summary'] != null && 
              result['editorial_summary'].containsKey('overview')) {
            editorialSummary = result['editorial_summary']['overview'];
          }
          
          return {
            'id': result['place_id'] ?? placeId,
            'name': result['name'] ?? 'وجهة غير معروف', // Default in Arabic
            'address': result['formatted_address'] ?? 'عنوان غير متوفر', // Default in Arabic
            'latitude': location?.latitude,
            'longitude': location?.longitude,
            'latLng': location,
            'phoneNumber': result['formatted_phone_number'],
            'website': result['website'],
            'rating': result['rating']?.toDouble() ?? 0.0,
            'userRatingsTotal': result['user_ratings_total'],
            'priceLevel': result['price_level'],
            'isOpen': isOpen,
            'openingHours': weekdayDescriptions,
            'photoUrls': photoUrls,
            'imageUrl': photoUrls.isNotEmpty ? photoUrls[0] : null,
            'types': result['types'] is List ? List<String>.from(result['types']) : [],
            'reviews': reviews, // Add reviews to the returned data
            'editorialSummary': editorialSummary, // Add editorial summary
          };
        } else {
          debugPrint("Places API error: ${data['status']}: ${data['error_message'] ?? 'Unknown error'}");
          return {
            'id': placeId,
            'error': 'Places API error: ${data['status']}',
          };
        }
      } else {
        debugPrint("Failed to fetch place details: ${response.statusCode}");
        return {
          'id': placeId,
          'error': 'Failed to fetch place details: ${response.statusCode}',
        };
      }
    } catch (e) {
      debugPrint("Error fetching place details: $e");
      return {
        'id': placeId,
        'error': 'Error: $e',
      };
    }
  }

  // Unified method to get nearby places by type with improved timeout handling
  Future<List<Map<String, dynamic>>> getNearbyDestinations({
    required LatLng location,
    required String type,
    int radius = 5000,
    String? keyword, // Add keyword parameter to support AI search format
  }) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Getting nearby places of type: $type${keyword != null ? " with keyword: $keyword" : ""}");
      switch (type) {
        case 'restaurant':
          return keyword != null 
            ? _searchNearbyWithKeyword(location, type, keyword, radius) 
            : getNearbyRestaurants(location);
        case 'cafe':
          return keyword != null 
            ? _searchNearbyWithKeyword(location, type, keyword, radius)
            : getNearbyCoffeeShops(location);
        case 'tourist_attraction':
          // Special handling for tourist attractions to get better results
          return keyword != null 
            ? _searchNearbyWithKeyword(location, type, keyword, radius)
            : getTopRatedDestinations(location);
        default:
          // Use Text Search API for other types
          debugPrint("Using generic search for type: $type");
          String query = type.replaceAll('_', ' ');
          if (keyword != null && keyword.isNotEmpty) {
            query += ' $keyword';
          }
          final url = Uri.parse(
            'https://maps.googleapis.com/maps/api/place/textsearch/json'
            '?query=${Uri.encodeComponent(query)}'
            '&location=${location.latitude},${location.longitude}'
            '&radius=$radius'
            '&language=$languageCode'
            '&key=$_apiKey'
          );
          final response = await _client.get(url)
            .timeout(_requestTimeout, onTimeout: () {
              debugPrint("Places API request for type $type timed out");
              throw TimeoutException("API request timed out");
            });
          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            if (data['status'] == 'OK' && data.containsKey('results')) {
              final places = (data['results'] as List).take(10).map((place) {
                var formattedPlace = _formatLegacydestinationData(place);
                if (formattedPlace['types'] == null) {
                  formattedPlace['types'] = [type];
                } else if (formattedPlace['types'] is List && !(formattedPlace['types'] as List).contains(type)) {
                  (formattedPlace['types'] as List).add(type);
                }
                return formattedPlace;
              }).toList();
              debugPrint("Found ${places.length} places of type $type");
              return places;
            } else {
              return keyword != null 
                ? _fallbackToLegacyAPIWithKeyword(location, type, keyword, radius)
                : _fallbackToLegacyAPI(location, type);
            }
          } else {
            return keyword != null 
              ? _fallbackToLegacyAPIWithKeyword(location, type, keyword, radius)
              : _fallbackToLegacyAPI(location, type);
          }
      }
    } catch (e) {
      debugPrint("Error in getNearbyDestinations: $e");
      return keyword != null 
        ? _fallbackToLegacyAPIWithKeyword(location, type, keyword, radius)
        : _fallbackToLegacyAPI(location, type);
    }
  }
  
  // New method to search nearby using textQuery and place type with keyword
  Future<List<Map<String, dynamic>>> _searchNearbyWithKeyword(
    LatLng location,
    String type,
    String keyword,
    int radius
  ) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Searching nearby for $type with keyword: $keyword");
      // Use Text Search API for type + keyword
      String query = '${type.replaceAll('_', ' ')} $keyword';
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/textsearch/json'
        '?query=${Uri.encodeComponent(query)}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=$radius'
        '&language=$languageCode'
        '&key=$_apiKey'
      );
      final response = await _client.get(url)
        .timeout(_requestTimeout);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && (data['results'] as List).isNotEmpty) {
          final places = (data['results'] as List).map((place) {
            var formattedPlace = _formatLegacydestinationData(place);
            if (formattedPlace['types'] == null) {
              formattedPlace['types'] = [type];
            } else if (formattedPlace['types'] is List && !(formattedPlace['types'] as List).contains(type)) {
              (formattedPlace['types'] as List).add(type);
            }
            return formattedPlace;
          }).toList();
          debugPrint("Found ${places.length} places matching type: $type, keyword: $keyword");
          places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
          return places;
        }
      }
      return _fallbackToLegacyAPIWithKeyword(location, type, keyword, radius);
    } catch (e) {
      debugPrint("Error in searchNearbyWithKeyword: $e");
      return _fallbackToLegacyAPIWithKeyword(location, type, keyword, radius);
    }
  }
  
  // New method to fall back to the legacy API with keywords
  Future<List<Map<String, dynamic>>> _fallbackToLegacyAPIWithKeyword(
    LatLng location,
    String type,
    String keyword,
    int radius
  ) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Falling back to legacy Places API for $type with keyword: $keyword");
      
      // Format the URL with the type, location and keyword
      final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
          '?location=${location.latitude},${location.longitude}'
          '&radius=$radius'
          '&type=$type'
          '&keyword=${Uri.encodeComponent(keyword)}'
          '&language=$languageCode'
          '&key=$_apiKey'
          '&limit=10';
          
      debugPrint("Legacy API URL: $url");

      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          final results = data['results'] as List;
          debugPrint("Found ${results.length} places with legacy API using keyword");
          
          // Ensure type is added to all results
          return results.take(10).map((place) {
            var formattedPlace = _formatLegacydestinationData(place);
            
            // Make sure the specific type is included
            if (formattedPlace['types'] == null) {
              formattedPlace['types'] = [type];
            } else if (formattedPlace['types'] is List && !(formattedPlace['types'] as List).contains(type)) {
              (formattedPlace['types'] as List).add(type);
            }
            
            return formattedPlace;
          }).toList();
        } else {
          debugPrint("Legacy API error: ${data['status']}");
        }
      }
      
      debugPrint("Legacy API with keyword also failed");
      return [];
    } catch (e) {
      debugPrint("Error in legacy fallback with keyword: $e");
      return [];
    }
  }

  // Calculate travel times using Distance Matrix API
  Future<Map<String, dynamic>> getTravelTimes({
    required LatLng origin, 
    required List<LatLng> destinations,
    String mode = 'driving', // Options: driving, walking, bicycling, transit
    bool trafficModel = true,
  }) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      if (destinations.isEmpty) {
        return {'status': 'NO_DESTINATIONS'};
      }
      
      // Prepare destinations string (multiple lat,lng pairs)
      final destinationsStr = destinations.map((latLng) => 
          "${latLng.latitude},${latLng.longitude}").join('|');
      
      // Build URL with traffic model if requested
      var url = 'https://maps.googleapis.com/maps/api/distancematrix/json'
          '?origins=${origin.latitude},${origin.longitude}'
          '&destinations=$destinationsStr'
          '&mode=$mode'
          '&language=$languageCode' // Use user's language
          '&key=$_apiKey';
      
      // Add traffic model if driving with traffic enabled
      if (mode == 'driving' && trafficModel) {
        url += '&departure_time=now&traffic_model=best_guess';
      }

      debugPrint("Calling Distance Matrix API: ${url.substring(0, min(100, url.length))}...");
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          debugPrint("Distance Matrix API success: found travel info for ${data['destination_addresses'].length} destinations");
          return data;
        } else {
          debugPrint("Distance Matrix API error: ${data['status']}: ${data['error_message'] ?? 'Unknown error'}");
          return {'status': data['status'], 'error': data['error_message'] ?? 'Unknown error'};
        }
      } else {
        debugPrint("Failed to fetch travel times: ${response.statusCode}");
        return {'status': 'REQUEST_FAILED', 'code': response.statusCode};
      }
    } catch (e) {
      debugPrint("Error getting travel times: $e");
      return {'status': 'ERROR', 'message': e.toString()};
    }
  }

  // Process and add travel time information to a list of places with caching
  Future<List<Map<String, dynamic>>> addTravelTimesToPlaces({
    required LatLng userLocation,
    required List<Map<String, dynamic>> places,
    String mode = 'driving',
    bool trafficModel = true,
    int maxPlaces = 5, // Limit the number of places to calculate times for
  }) async {
    try {
      // Skip if no places or invalid user location
      if (places.isEmpty) {
        return places;
      }
      
      // Limit to a small number of places to reduce API usage
      final limitedPlaces = places.length <= maxPlaces 
          ? places 
          : places.sublist(0, maxPlaces);
      
      debugPrint("Adding travel times to ${limitedPlaces.length} places (limited from ${places.length})");
      
      // Extract locations from places
      List<LatLng> destinations = [];
      Map<int, String> destinationToPlaceId = {}; // Maps destination index to place ID
      
      for (int i = 0; i < limitedPlaces.length; i++) {
        final place = limitedPlaces[i];
        
        // Skip places that already have travel info
        if (place.containsKey('travelInfo') && place['travelInfo'] != null) {
          continue;
        }
        
        LatLng? location;
        
        // Try to extract location from different possible formats
        if (place.containsKey('latLng') && place['latLng'] is LatLng) {
          location = place['latLng'];
        } else if (place.containsKey('latitude') && place.containsKey('longitude') && 
                   place['latitude'] != null && place['longitude'] != null) {
          location = LatLng(place['latitude'], place['longitude']);
        }
      
        if (location != null) {
          String placeId = place['id'] ?? 'unknown_$i';
          
          // Check if we have this travel time in cache
          final String cacheKey = '${userLocation.latitude.toStringAsFixed(4)}_${userLocation.longitude.toStringAsFixed(4)}_'
                                 '${location.latitude.toStringAsFixed(4)}_${location.longitude.toStringAsFixed(4)}_$mode';
          
          if (_travelTimeCache.containsKey(cacheKey) && 
              _travelTimeCacheTimestamps.containsKey(cacheKey) &&
              DateTime.now().difference(_travelTimeCacheTimestamps[cacheKey]!) < _travelTimeCacheExpiration) {
            // Use cached travel time
            final cachedInfo = _travelTimeCache[cacheKey]!;
            
            // Find the place in our list and add travel info
            for (int j = 0; j < limitedPlaces.length; j++) {
              if (limitedPlaces[j]['id'] == placeId) {
                limitedPlaces[j]['travelInfo'] = cachedInfo;
                break;
              }
            }
          } else {
            // Add to destinations for API request
            destinationToPlaceId[destinations.length] = placeId;
            destinations.add(location);
          }
        }
      }
      
      // No valid destinations found or all from cache
      if (destinations.isEmpty) {
        debugPrint("All travel times from cache or no valid destinations");
        // Make a copy of the original list but with updated travel info for the first maxPlaces
        List<Map<String, dynamic>> result = [];
        
        // First add the places we processed
        for (int i = 0; i < limitedPlaces.length; i++) {
          result.add(limitedPlaces[i]);
        }
        
        // Then add any remaining places from the original list
        if (places.length > maxPlaces) {
          for (int i = maxPlaces; i < places.length; i++) {
            result.add(places[i]);
          }
        }
        
        return result;
      }
      
      // Smaller batch size for better performance
      const int batchSize = 5;
      
      // Process in batches
      for (int i = 0; i < destinations.length; i += batchSize) {
        int end = (i + batchSize < destinations.length) ? i + batchSize : destinations.length;
        List<LatLng> batchDestinations = destinations.sublist(i, end);
        
        debugPrint("Processing travel time batch ${i ~/ batchSize + 1} with ${batchDestinations.length} destinations");
        
        final travelData = await getTravelTimes(
          origin: userLocation,
          destinations: batchDestinations,
          mode: mode,
          trafficModel: trafficModel,
        ).timeout(_requestTimeout, onTimeout: () {
          debugPrint("Travel time request timed out");
          return {'status': 'TIMEOUT'};
        });
        
        if (travelData['status'] == 'OK') {
          // Process each element in this batch
          final elements = travelData['rows'][0]['elements'];
          
          for (int j = 0; j < elements.length; j++) {
            final element = elements[j];
            if (element['status'] == 'OK') {
              final duration = element['duration'];
              final durationInTraffic = element.containsKey('duration_in_traffic') 
                  ? element['duration_in_traffic'] 
                  : null;
              final distance = element['distance'];
              
              // Find the place ID for this destination
              final globalDestinationIndex = i + j;
              final placeId = destinationToPlaceId[globalDestinationIndex];
              
              // Create travel info map
              final travelInfo = {
                'text': duration['text'],
                'value': duration['value'], // seconds
                'trafficText': durationInTraffic != null ? durationInTraffic['text'] : null,
                'trafficValue': durationInTraffic != null ? durationInTraffic['value'] : null,
                'distance': {
                  'text': distance['text'],
                  'value': distance['value'] // meters
                },
                'mode': mode
              };
              
              // Save to cache
              final destination = batchDestinations[j];
              final cacheKey = '${userLocation.latitude.toStringAsFixed(4)}_${userLocation.longitude.toStringAsFixed(4)}_'
                             '${destination.latitude.toStringAsFixed(4)}_${destination.longitude.toStringAsFixed(4)}_$mode';
              _travelTimeCache[cacheKey] = travelInfo;
              _travelTimeCacheTimestamps[cacheKey] = DateTime.now();
              
              // Find the place in our result list and add travel info
              if (placeId != null) {
                for (int k = 0; k < limitedPlaces.length; k++) {
                  if (limitedPlaces[k]['id'] == placeId) {
                    // Add travel info
                    limitedPlaces[k]['travelInfo'] = travelInfo;
                    break;
                  }
                }
              }
            }
          }
        } else {
          debugPrint("Failed to get travel times for batch ${i ~/ batchSize + 1}: ${travelData['status']}");
        }
      }
      
      debugPrint("Travel time calculation complete");
      
      // Make a copy of the original list but with updated travel info for the first maxPlaces
      List<Map<String, dynamic>> result = [];
      
      // First add the places we processed
      for (int i = 0; i < limitedPlaces.length; i++) {
        result.add(limitedPlaces[i]);
      }
      
      // Then add any remaining places from the original list
      if (places.length > maxPlaces) {
        for (int i = maxPlaces; i < places.length; i++) {
          result.add(places[i]);
        }
      }
      
      return result;
    } catch (e) {
      debugPrint("Error adding travel times: $e");
      // Return original places if there's an error
      return places;
    }
  }

  // Sort places by travel time
  List<Map<String, dynamic>> sortPlacesByTravelTime(List<Map<String, dynamic>> places) {
    try {
      final placesWithTime = places.where((place) => 
          place.containsKey('travelInfo') && 
          place['travelInfo'] != null && 
          place['travelInfo'].containsKey('value')).toList();
      
      final placesWithoutTime = places.where((place) => 
          !place.containsKey('travelInfo') || 
          place['travelInfo'] == null ||
          !place['travelInfo'].containsKey('value')).toList();
      
      // Sort places with travel time by traffic time if available, otherwise by regular duration
      placesWithTime.sort((a, b) {
        final aTrafficValue = a['travelInfo']['trafficValue'] ?? a['travelInfo']['value'];
        final bTrafficValue = b['travelInfo']['trafficValue'] ?? b['travelInfo']['value'];
        return aTrafficValue.compareTo(bTrafficValue);
      });
      
      // Combine the lists - places with travel time first, then those without
      return [...placesWithTime, ...placesWithoutTime];
    } catch (e) {
      debugPrint("Error sorting places by travel time: $e");
      return places; // Return original list if error occurs
    }
  }
  
  // Update existing methods to incorporate travel times
  Future<List<Map<String, dynamic>>> getTopRatedDestinationsWithTravelTimes(
    LatLng location,
    LatLng userLocation, {
    String travelMode = 'driving',
    bool includeTraffic = true,
    bool calculateTravelTimes = false, // Make calculation optional
  }) async {
    final places = await getTopRatedDestinations(location);
    
    if (!calculateTravelTimes) {
      // Sort by rating instead
      places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
      return places;
    }
    
    final placesWithTravelTimes = await addTravelTimesToPlaces(
      userLocation: userLocation,
      places: places,
      mode: travelMode,
      trafficModel: includeTraffic,
    );
    
    return sortPlacesByTravelTime(placesWithTravelTimes);
  }
  
  // Update restaurants with travel times
  Future<List<Map<String, dynamic>>> getNearbyRestaurantsWithTravelTimes(
    LatLng location,
    LatLng userLocation, {
    String travelMode = 'driving',
    bool includeTraffic = true,
    bool calculateTravelTimes = false, // Make calculation optional
  }) async {
    final places = await getNearbyRestaurants(location);
    
    if (!calculateTravelTimes) {
      // Sort by rating instead
      places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
      return places;
    }
    
    final placesWithTravelTimes = await addTravelTimesToPlaces(
      userLocation: userLocation,
      places: places,
      mode: travelMode,
      trafficModel: includeTraffic,
    );
    
    return sortPlacesByTravelTime(placesWithTravelTimes);
  }
  
  // Update coffee shops with travel times
  Future<List<Map<String, dynamic>>> getNearbyCoffeeShopsWithTravelTimes(
    LatLng location, 
    LatLng userLocation, {
    String travelMode = 'driving',
    bool includeTraffic = true,
    bool calculateTravelTimes = false, // Make calculation optional
  }) async {
    final places = await getNearbyCoffeeShops(location);
    
    if (!calculateTravelTimes) {
      // Sort by rating instead
      places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
      return places;
    }
    
    final placesWithTravelTimes = await addTravelTimesToPlaces(
      userLocation: userLocation,
      places: places,
      mode: travelMode,
      trafficModel: includeTraffic,
    );
    
    return sortPlacesByTravelTime(placesWithTravelTimes);
  }
  
  // Update recommended places with travel times
  Future<List<Map<String, dynamic>>> getRecommendedDestinationWithTravelTimes(
    LatLng location,
    LatLng userLocation, {
    String travelMode = 'driving',
    bool includeTraffic = true,
    bool calculateTravelTimes = false, // Make calculation optional
  }) async {
    final places = await getRecommendedDestination(location);
    
    if (!calculateTravelTimes) {
      // Sort by rating instead
      places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
      return places;
    }
    
    final placesWithTravelTimes = await addTravelTimesToPlaces(
      userLocation: userLocation,
      places: places,
      mode: travelMode,
      trafficModel: includeTraffic,
    );
    
    return sortPlacesByTravelTime(placesWithTravelTimes);
  }

  // Get directions between two points
  Future<Map<String, dynamic>> getDirections({
    required LatLng origin,
    required LatLng destination,
    String mode = 'driving',
  }) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      final url = 'https://maps.googleapis.com/maps/api/directions/json'
          '?origin=${origin.latitude},${origin.longitude}'
          '&destination=${destination.latitude},${destination.longitude}'
          '&mode=$mode'
          '&language=$languageCode' // Use user's language
          '&key=$_apiKey';
          
      debugPrint("Fetching directions from ${origin.latitude},${origin.longitude} to ${destination.latitude},${destination.longitude} with mode: $mode");
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          debugPrint("Successfully retrieved directions");
        } else {
          debugPrint("Directions API error: ${data['status']}: ${data['error_message'] ?? 'Unknown error'}");
        }
        
        return data;
      } else {
        debugPrint("Failed to get directions: ${response.statusCode}, Response: ${response.body.substring(0, min(200, response.body.length))}");
        return {'status': 'REQUEST_FAILED', 'code': response.statusCode};
      }
    } catch (e) {
      debugPrint("Error getting directions: $e");
      return {'status': 'ERROR', 'message': e.toString()};
    }
  }

  // Close the HTTP client on dispose
  void dispose() {
    _client.close();
  }
}

// Helper function
int min(int a, int b) => a < b ? a : b;
