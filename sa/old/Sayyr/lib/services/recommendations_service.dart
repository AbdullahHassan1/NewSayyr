import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'config_service.dart';
import 'language_service.dart';

class RecommendationsService {
  String _apiKey = '';
  final Duration _requestTimeout = const Duration(seconds: 8);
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

  // Get top-rated places using Google Places API with timeout
  Future<List<Map<String, dynamic>>> getTopRatedPlaces(LatLng location) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Fetching top rated places at: ${location.latitude},${location.longitude}");
      final url = Uri.parse('https://places.googleapis.com/v1/places:searchNearby');
      final body = jsonEncode({
        "includedTypes": ["tourist_attraction", "point_of_interest", "museum", "landmark"],
        "locationRestriction": {
          "circle": {
            "center": {
              "latitude": location.latitude,
              "longitude": location.longitude
            },
            "radius": 10000.0
          }
        },
        "rankPreference": "POPULARITY",
        "maxResultCount": 10,
        "languageCode": languageCode
      });
      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask': 'places.id,places.displayName,places.rating,places.formattedAddress,places.photos'
        },
        body: body
      ).timeout(_requestTimeout, onTimeout: () {
        debugPrint("Top rated places request timed out");
        throw TimeoutException("API request timed out");
      });
      debugPrint("Top rated API response status: ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data.containsKey('places')) {
          final places = (data['places'] as List).map((place) => _formatNewPlaceData(place)).toList();
          debugPrint("Found ${places.length} top rated places");
          places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
          return places;
        } else {
          debugPrint("No places found in response: ${response.body.substring(0, 200)}");
          return [];
        }
      } else {
        debugPrint("Failed to fetch top rated places: ${response.statusCode}, Response: ${response.body.substring(0, 200)}");
        return _fallbackToLegacyAPI(location, 'tourist_attraction');
      }
    } catch (e) {
      debugPrint("Error getting top rated places: $e");
      return _fallbackToLegacyAPI(location, 'tourist_attraction');
    }
  }

  // Get nearby restaurants with timeout (new API)
  Future<List<Map<String, dynamic>>> getNearbyRestaurants(LatLng location) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Fetching nearby restaurants at: ${location.latitude},${location.longitude}");
      final url = Uri.parse('https://places.googleapis.com/v1/places:searchNearby');
      final body = jsonEncode({
        "includedTypes": ["restaurant"],
        "locationRestriction": {
          "circle": {
            "center": {
              "latitude": location.latitude,
              "longitude": location.longitude
            },
            "radius": 2000.0
          }
        },
        "maxResultCount": 10,
        "languageCode": languageCode
      });
      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask': 'places.id,places.displayName,places.rating,places.formattedAddress,places.photos,places.types,places.location'
        },
        body: body
      ).timeout(_requestTimeout, onTimeout: () {
        debugPrint("Restaurant request timed out");
        throw TimeoutException("API request timed out");
      });
      debugPrint("Restaurants API response status: ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data.containsKey('places')) {
          final places = (data['places'] as List).map((place) {
            var formattedPlace = _formatNewPlaceData(place);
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
        debugPrint("Failed to fetch restaurants: ${response.statusCode}, Response: ${response.body.substring(0, 200)}");
        return _fallbackToLegacyAPI(location, 'restaurant');
      }
    } catch (e) {
      debugPrint("Error getting restaurants: $e");
      return _fallbackToLegacyAPI(location, 'restaurant');
    }
  }

  // Get nearby coffee shops with timeout (new API)
  Future<List<Map<String, dynamic>>> getNearbyCoffeeShops(LatLng location) async {
    await _ensureApiKey();
    final languageCode = await _getLanguageCode();
    try {
      debugPrint("Fetching nearby cafes at: ${location.latitude},${location.longitude}");
      final url = Uri.parse('https://places.googleapis.com/v1/places:searchNearby');
      final body = jsonEncode({
        "includedTypes": ["cafe"],
        "locationRestriction": {
          "circle": {
            "center": {
              "latitude": location.latitude,
              "longitude": location.longitude
            },
            "radius": 2000.0
          }
        },
        "maxResultCount": 10,
        "languageCode": languageCode
      });
      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask': 'places.id,places.displayName,places.rating,places.formattedAddress,places.photos,places.types,places.location'
        },
        body: body
      ).timeout(_requestTimeout, onTimeout: () {
        debugPrint("Cafe request timed out");
        throw TimeoutException("API request timed out");
      });
      debugPrint("Cafes API response status: ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data.containsKey('places')) {
          final places = (data['places'] as List).map((place) {
            var formattedPlace = _formatNewPlaceData(place);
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
        debugPrint("Failed to fetch cafes: ${response.statusCode}, Response: ${response.body.substring(0, 200)}");
        return _fallbackToLegacyAPI(location, 'cafe');
      }
    } catch (e) {
      debugPrint("Error getting cafes: $e");
      return _fallbackToLegacyAPI(location, 'cafe');
    }
  }

  // Helper to format new Places API data
  Map<String, dynamic> _formatNewPlaceData(dynamic place) {
    try {
      String? photoUrl;
      if (place.containsKey('photos') && place['photos'] != null && (place['photos'] as List).isNotEmpty) {
        final photo = place['photos'][0];
        if (photo != null && photo.containsKey('name')) {
          photoUrl = 'https://places.googleapis.com/v1/${photo['name']}/media?key=$_apiKey&maxHeightPx=800&maxWidthPx=800';
        }
      }
      String placeId = place['id'] ?? 'unknown';
      List<String> types = [];
      if (place.containsKey('types') && place['types'] != null) {
        types = List<String>.from(place['types']);
      }
      LatLng? latLng;
      if (place.containsKey('location') && place['location'] != null && place['location'].containsKey('latitude') && place['location'].containsKey('longitude')) {
        latLng = LatLng(
          place['location']['latitude'],
          place['location']['longitude']
        );
      }
      String address = place['formattedAddress'] ?? 'عنوان غير متوفر';
      String name = place['displayName'] != null && place['displayName'].containsKey('text') ? place['displayName']['text'] : 'وجهة غير معروف';
      return {
        'id': placeId,
        'name': name,
        'address': address,
        'rating': place['rating'] != null ? (place['rating'] is double ? place['rating'] : (place['rating'] as num).toDouble()) : 0.0,
        'imageUrl': photoUrl,
        'types': types,
        'latitude': latLng?.latitude,
        'longitude': latLng?.longitude,
        'latLng': latLng,
      };
    } catch (e) {
      debugPrint("Error formatting new place data: $e");
      return {
        'id': place['id'] ?? 'unknown',
        'name': 'وجهة غير معروف',
        'address': 'عنوان غير متوفر',
        'rating': 0.0,
        'types': <String>[],
      };
    }
  }

  // Get detailed place information using Places API
  Future<Map<String, dynamic>> getDestinationDetails(String placeId) async {
    await _ensureApiKey();
    try {
      debugPrint("Fetching details for place ID: $placeId");
      if (placeId.startsWith('places/')) {
        return _getDestinationDetailsNewApi(placeId);
      } else {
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
          '&limit=10';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final results = data['results'] as List;
          debugPrint("Found ${results.length} places with legacy API");
          return results.take(10).map((place) {
            var formattedPlace = _formatLegacydestinationData(place);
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
      String placeId = 'unknown';
      if (place.containsKey('place_id') && place['place_id'] != null) {
        placeId = place['place_id'];
      }
      List<String> types = [];
      if (place.containsKey('types') && place['types'] != null) {
        types = List<String>.from(place['types']);
      }
      LatLng? latLng;
      if (place.containsKey('geometry') && 
          place['geometry'].containsKey('location')) {
        latLng = LatLng(
          place['geometry']['location']['lat'],
          place['geometry']['location']['lng']
        );
      }
      String address = 'عنوان غير متوفر';
      if (place.containsKey('vicinity') && place['vicinity'] != null && place['vicinity'].isNotEmpty) {
        address = place['vicinity'];
      } else if (place.containsKey('formatted_address') && place['formatted_address'] != null) {
        address = place['formatted_address'];
      }
      return {
        'id': placeId,
        'name': place['name'] ?? 'وجهة غير معروف',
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
      return {
        'id': place['place_id'] ?? 'unknown',
        'name': place['name'] ?? 'وجهة غير معروف',
        'address': place['vicinity'] ?? place['formatted_address'] ?? 'عنوان غير متوفر',
        'rating': 0.0,
        'types': <String>[],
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
        List<String> photoUrls = [];
        if (data.containsKey('photos') && data['photos'] is List) {
          for (var photo in data['photos']) {
            if (photo.containsKey('name')) {
              photoUrls.add('https://places.googleapis.com/v1/${photo['name']}/media?key=$_apiKey&maxHeightPx=800&maxWidthPx=800');
            }
          }
        }
        bool? isOpen;
        List<String> weekdayDescriptions = [];
        Map<String, dynamic> openingPeriods = {};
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
        } else if (data.containsKey('regularOpeningHours')) {
          if (data['regularOpeningHours'].containsKey('openNow')) {
            isOpen = data['regularOpeningHours']['openNow'];
          }
          if (data['regularOpeningHours'].containsKey('weekdayDescriptions')) {
            weekdayDescriptions = List<String>.from(data['regularOpeningHours']['weekdayDescriptions']);
          }
          if (data['regularOpeningHours'].containsKey('periods')) {
            openingPeriods = data['regularOpeningHours']['periods'];
          }
        } else if (data.containsKey('openingHours')) {
          if (data['openingHours'].containsKey('openNow')) {
            isOpen = data['openingHours']['openNow'];
          }
          if (data['openingHours'].containsKey('weekdayDescriptions')) {
            weekdayDescriptions = List<String>.from(data['openingHours']['weekdayDescriptions']);
          }
        }
        LatLng? destination;
        if (data.containsKey('location') && 
            data['location'].containsKey('latitude') && 
            data['location'].containsKey('longitude')) {
          destination = LatLng(
            data['location']['latitude'],
            data['location']['longitude']
          );
        }
        String destinationName = 'وجهة غير معروف';
        if (data['displayName'] != null) {
          destinationName = data['displayName']['text'] ?? 'وجهة غير معروف';
        }
        String? editorialSummary;
        if (data.containsKey('editorialSummary') && 
            data['editorialSummary'] != null) {
          if (data['editorialSummary'].containsKey('text')) {
            editorialSummary = data['editorialSummary']['text'];
          } else if (data['editorialSummary'].containsKey('overview')) {
            editorialSummary = data['editorialSummary']['overview'];
          }
        }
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
        Map<String, dynamic> attributes = {};
        if (data.containsKey('dineIn')) attributes['dineIn'] = data['dineIn'];
        if (data.containsKey('reservable')) attributes['reservable'] = data['reservable'];
        if (data.containsKey('servesBreakfast')) attributes['servesBreakfast'] = data['servesBreakfast'];
        if (data.containsKey('servesLunch')) attributes['servesLunch'] = data['servesLunch'];
        if (data.containsKey('servesDinner')) attributes['servesDinner'] = data['servesDinner'];
        if (data.containsKey('servesBeer')) attributes['servesBeer'] = data['servesBeer'];
        if (data.containsKey('servesWine')) attributes['servesWine'] = data['servesWine'];
        if (data.containsKey('servesVegetarianFood')) attributes['servesVegetarianFood'] = data['servesVegetarianFood'];
        if (data.containsKey('accessibilityOptions')) {
          attributes['accessibilityOptions'] = data['accessibilityOptions'];
        }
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
          'address': data['formattedAddress'] ?? 'عنوان غير متوفر',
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
        debugPrint("Failed to fetch place details: ${response.statusCode}, Response: ${response.body.substring(0, 200)}");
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
          LatLng? location;
          if (result.containsKey('geometry') && 
              result['geometry'].containsKey('location')) {
            location = LatLng(
              result['geometry']['location']['lat'],
              result['geometry']['location']['lng']
            );
          }
          List<Map<String, dynamic>> reviews = [];
          if (result.containsKey('reviews') && result['reviews'] is List) {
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
          }
          String? editorialSummary;
          if (result.containsKey('editorial_summary') && 
              result['editorial_summary'] != null && 
              result['editorial_summary'].containsKey('overview')) {
            editorialSummary = result['editorial_summary']['overview'];
          }
          return {
            'id': result['place_id'] ?? placeId,
            'name': result['name'] ?? 'وجهة غير معروف',
            'address': result['formatted_address'] ?? 'عنوان غير متوفر',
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
            'reviews': reviews,
            'editorialSummary': editorialSummary,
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

  void dispose() {
    _client.close();
  }
}
