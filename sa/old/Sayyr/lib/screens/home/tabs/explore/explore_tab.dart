import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sayyr/app/router.dart';
import 'package:sayyr/services/location_service.dart';
import 'package:sayyr/services/user_service.dart';
import 'package:sayyr/services/recommendations_service.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:logger/logger.dart';
import 'package:sayyr/screens/home/destination_details.dart'; // Added import for place details screen
import 'package:sayyr/screens/home/category_list.dart'; // Add import for category list screen
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sayyr/widgets/primary_app_bar.dart';
import 'package:sayyr/widgets/destination_card.dart'; // Add import for DestinationCard
import 'package:shimmer/shimmer.dart'; // Add this dependency to pubspec.yaml
import 'package:sayyr/widgets/horizontal_activity_cards.dart';
import 'package:sayyr/screens/home/tabs/explore/news_details_page.dart';
import 'package:sayyr/screens/home/tabs/explore/dining_place_details_page.dart';
import 'package:sayyr/screens/home/tabs/explore/hotel_booking_page.dart';
import 'package:sayyr/screens/home/tabs/explore/ticket_booking_page.dart';
import 'dart:convert';
import 'package:sayyr/gen_l10n/app_localizations.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  // In-memory cache maps - static at widget level for app-wide access
  static final Map<String, CachedData<List<Map<String, dynamic>>>> restaurantsCache = {};
  static final Map<String, CachedData<List<Map<String, dynamic>>>> coffeeShopsCache = {};
  static final Map<String, CachedData<List<Map<String, dynamic>>>> selectionsCache = {};

  // Static method to clear all in-memory caches (useful for language changes)
  static void clearAllStaticCaches() {
    restaurantsCache.clear();
    coffeeShopsCache.clear();
    selectionsCache.clear();
  }

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final UserService _userService = UserService();
  // Replace DestinationService with RecommendationsService
  final RecommendationsService _destinationService = RecommendationsService();
  final LocationService _locationService = LocationService();
  final Logger _logger = Logger();
  String _username = '';
  String _name = '';
  
  // Default location (Riyadh) in case user location is not available
  LatLng? _currentLocation;

  // Place categories
  List<Map<String, dynamic>> _nearbyRestaurants = [];
  List<Map<String, dynamic>> _nearbyCoffeeShops = [];
  // Add Sayyr's Selections list
  List<Map<String, dynamic>> _sayyrSelections = [];
  // Add Games and Activities list
  List<Map<String, dynamic>> _gamesAndActivities = [];
  // AlQiddiya news list
  List<Map<String, dynamic>> _alqiddiyaNews = [];

  // Define the Place IDs for Sayyr's Selections
  final List<String> _selectionPlaceIds = [
    'ChIJg-FiKQDhLj4Ra6lQLaCVwmE',
    'ChIJ-fLczJ7jLj4RgNr4yJeSeuU',
    'ChIJ4TqxoXPjLj4Rj0-3CepNlxY',
    'ChIJWyK3_PXjLj4RfqjCvJnbeLI',
    'ChIJfXlA_4LhLj4RqHwcZGELY-g',
    'ChIJeWqVbWPiLj4Rlgc6LjYA2ao',
    'ChIJ8YsLeQsDLz4RUWQagqXaTgc',
    'ChIJ50jkkiYDLz4RzIqv4eoKlmI',
    'ChIJyzs1zCLlLj4RXFHnPuIl2ds',
    'ChIJ53ZWbADlLj4Ro8AL2QrQNsg',
    'ChIJz9RZAQPjLj4RyXhRuwqFMYk',
    'ChIJmW8EDigDLz4REqJgseo3dwM',
    'ChIJUZZwFK3lLj4RL8X8owqwwD4',
    'ChIJiyTzsOPlLj4Rjv3sm_cVtXU',
    'ChIJcwxaOkIDLz4RSuvOgR9WN_c',
    'ChIJL38KvwAdLz4Rh8c-LoOjP48',
    'ChIJ7UUzo9ADLz4RAv8EeGcZte0',
    'ChIJ9w2VZAADLz4RLbIQETWBm60',
    'ChIJ4-l7QRsDLz4ROeNdNN9rNW8',
    'ChIJgSmzCQkDLz4R_NEH3CJ9Gzg',
    'ChIJtcF1bq79Lj4RjxTfD4ImDKE',
    'ChIJK3IiStn9Lj4R7FbIMQMYgbY',
    'ChIJrVtg__X7Lj4RtLz4nFSoYR4',
    'ChIJr0ItR238Lj4Rw8XL6T2lsyQ',
    'ChIJo5MWwfr9Lj4RZu3dvn7Yqt4',
    'ChIJ160JOQDlLj4RFAlnJL2d01U',
    'ChIJoYf-GnX7Lj4RQeKpeOxbQ5A',
    'ChIJ9903awDlLj4RQC11aW_XM90',
    'ChIJX7F44cXjLj4RW_nD7YWl_64',

  ];
  
  // Loading states
  bool _isLoadingRestaurants = false;
  bool _isLoadingCoffeeShops = false;
  // Add loading state for selections
  bool _isLoadingSelections = false;
  // New state to track location loading
  bool _isFirstLoad = true;

  // Cache-related properties - make these getters to include user ID
  String get _locationCacheKey => 'user_location_cache_${_userService.currentUserId ?? "guest"}';
  String get _restaurantsCacheKey => 'nearby_restaurants_cache_${_userService.currentUserId ?? "guest"}';
  String get _coffeeShopsCacheKey => 'nearby_coffee_shops_cache_${_userService.currentUserId ?? "guest"}';
  // Add cache key for selections
  String get _selectionsCacheKey => 'sayyr_selections_cache_${_userService.currentUserId ?? "guest"}';
  static const Duration _cacheDuration = Duration(minutes: 60); // Cache validity: 60 minutes

  String _getGreeting(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return l10n.goodMorning;
    } else if (hour < 17) {
      return l10n.goodAfternoon;
    } else {
      return l10n.goodEvening;
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );

    _animationController.forward();
    _fetchUsername();
    
    // Add a method to check if cache needs to be cleared
    _checkAndClearCacheIfNeeded();
    
    _loadUserLocationFromCache();  // First try loading from cache
    _fetchSayyrSelections(); // Fetch selections on initial load
    _alqiddiyaNews = _defaultQiddiyaNews();
  }


  // Add method to check if cache should be cleared (when user has changed)
  Future<void> _checkAndClearCacheIfNeeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastUserId = prefs.getString('last_logged_in_user');
      final currentUserId = _userService.currentUserId;
      
      // If user has changed, clear all caches
      if (lastUserId != null && currentUserId != null && lastUserId != currentUserId) {
        _logger.i("User changed from $lastUserId to $currentUserId - clearing caches");
        await _clearAllLocationCaches();
      }
      
      // Store current user ID for future reference
      if (currentUserId != null) {
        await prefs.setString('last_logged_in_user', currentUserId);
      }
    } catch (e) {
      _logger.e("Error checking user change: $e");
    }
  }
  
  // Add method to clear all location-related caches
  Future<void> _clearAllLocationCaches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Clear static in-memory caches
      ExploreTab.restaurantsCache.clear();
      ExploreTab.coffeeShopsCache.clear();
      ExploreTab.selectionsCache.clear(); // Clear selections cache
      
      // Clear SharedPreferences caches for the specific user
      final userId = _userService.currentUserId;
      if (userId != null) {
        // Get all keys that contain the user's ID
        final allKeys = prefs.getKeys();
        final keysToRemove = allKeys.where((key) => 
            key.contains(userId) && 
            (key.contains('location_cache') || 
             key.contains('restaurants_cache') || 
             key.contains('coffee_shops_cache') ||
             key.contains('selections_cache')) // Include selections cache key
        ).toList();
        
        // Remove all matching keys
        for (final key in keysToRemove) {
          await prefs.remove(key);
        }
        
        _logger.i("Cleared ${keysToRemove.length} location cache entries for user: $userId");
      }
    } catch (e) {
      _logger.e("Error clearing location caches: $e");
    }
  }

  // Load location data from cache
  Future<void> _loadUserLocationFromCache() async {
    if (mounted) {
      setState(() {
        // Set these to true at the beginning to show loading indicators
        _isLoadingRestaurants = true;
        _isLoadingCoffeeShops = true;
      });
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final locationDataJson = prefs.getString(_locationCacheKey);
      
      if (locationDataJson != null) {
        // Parse cached location data
        final cacheData = jsonDecode(locationDataJson);
        final cachedTimestamp = DateTime.parse(cacheData['timestamp']);
        final locationData = cacheData['data'];
        
        // Check if cache is still valid (within cache duration)
        if (DateTime.now().difference(cachedTimestamp) < _cacheDuration && locationData != null) {
          _logger.i("Loading location from cache");
          LatLng? userLocation;
          
          if (locationData.containsKey('latLng') && 
              locationData['latLng'] != null &&
              locationData['latLng'].containsKey('latitude') &&
              locationData['latLng'].containsKey('longitude')) {
            userLocation = LatLng(
              locationData['latLng']['latitude'],
              locationData['latLng']['longitude']
            );
          } else if (locationData.containsKey('latitude') && 
                     locationData.containsKey('longitude')) {
            userLocation = LatLng(
              locationData['latitude'], 
              locationData['longitude']
            );
          }
          
          
          if (mounted) {
            setState(() {
              _currentLocation = userLocation;
              // Keep loading states true as we'll fetch destinations next
            });
          }
          
          _logger.i("Location set from cache: $userLocation");
          
          // If we have a location, fetch destinations (might use cache)
          if (userLocation != null) {
            await _fetchPlacesByCategory(userLocation);
            return;  // Return early, we have successfully loaded from cache
          }
        }
      }
      
      // If we get here, cache was invalid or incomplete - load from database
      _logger.i("Cache miss or invalid for location, loading from database");
      await _loadUserLocationFromDatabase();
    } catch (e) {
      _logger.e("Error loading location from cache: $e");
      // Fallback to database
      await _loadUserLocationFromDatabase();
    }
  }

  // Load location data from database (moved from previous _loadUserLocationAndData)
  Future<void> _loadUserLocationFromDatabase() async {
    if (mounted) {
      setState(() {
        // Set these to true at the beginning to show loading indicators
        _isLoadingRestaurants = true;
        _isLoadingCoffeeShops = true;
      });
    }

    try {
      // Get user location from Firestore database
      final locationData = await _locationService.fetchCurrentUserLocationFromDB();
      
      if (locationData != null) {
        _logger.i("Retrieved location data from database successfully");
        
        // Extract location from location data
        LatLng? userLocation;
        if (locationData.containsKey('latLng')) {
          userLocation = locationData['latLng'];
        } else if (locationData.containsKey('location') && locationData['location'] is GeoPoint) {
          GeoPoint geoPoint = locationData['location'];
          userLocation = LatLng(geoPoint.latitude, geoPoint.longitude);
        } else if (locationData.containsKey('latitude') && 
                   locationData.containsKey('longitude')) {
          userLocation = LatLng(
            locationData['latitude'], 
            locationData['longitude']
          );
        }
        
        // Extract location and neighborhood
        
        if (mounted) {
          setState(() {
            _currentLocation = userLocation;
            // Keep loading states true as we'll fetch destinations next
          });
        }
        
        _logger.i("Location set from database to: $userLocation");
        
        // Cache the location data
        _cachelocationData(locationData);
        
        // If we have location, fetch destinations
        if (userLocation != null) {
          await _fetchPlacesByCategory(userLocation);
        } else {
          // No location found in location data - leave lists empty
          _logger.w("No location in location data from database, leaving lists empty");
          if (mounted) {
            setState(() {
              _isLoadingRestaurants = false;
              _isLoadingCoffeeShops = false;
              _isFirstLoad = false;
            });
          }
        }
      } else {
        // No location data found in database - leave lists empty
        _logger.w("No location data found in database, leaving lists empty");
        if (mounted) {
          setState(() {
            _currentLocation = null; // Don't set default location
            _isLoadingRestaurants = false;
            _isLoadingCoffeeShops = false;
            _isFirstLoad = false;
          });
        }
      }
    } catch (e) {
      _logger.e("Error loading location data from database: $e");
      // Error case - leave lists empty
      if (mounted) {
        setState(() {
          _currentLocation = null; // Don't set default location
          _isLoadingRestaurants = false;
          _isLoadingCoffeeShops = false;
          _isFirstLoad = false;
        });
      }
    }
  }

  // Cache location data using SharedPreferences
  Future<void> _cachelocationData(Map<String, dynamic> locationData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'data': locationData,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await prefs.setString(_locationCacheKey, jsonEncode(cacheData));
      _logger.i("location data cached successfully");
    } catch (e) {
      _logger.e("Error caching location data: $e");
    }
  }

  Future<void> _fetchUsername() async {
    final username = await _userService.getUsername();
    final name = await _userService.getName();
    if (mounted) {
      setState(() {
        _username = username;
        _name = name ?? '';
      });
    }
  }

  // Updated method to fetch destinations by category, using cache when possible
  Future<void> _fetchPlacesByCategory(LatLng location, {bool bypassCache = false}) async {
    _logger.i("Fetching destinations by category at location: $location, bypassCache: $bypassCache");
    // Fetch selections along with nearby destinations (or keep it separate if preferred)
    // await _fetchSayyrSelections(); // Already called in initState and handleAddressChanged
    await Future.wait([
      _fetchNearbyRestaurants(location, bypassCache: bypassCache),
      _fetchNearbyCoffeeShops(location, bypassCache: bypassCache),
    ]);
    
    if (mounted) {
      setState(() {
        _isFirstLoad = false;
      });
    }
  }

  // Location key for caching (based on rounded coordinates for slight area grouping)
  String _getLocationKey(LatLng location) {
    // Round to 4 decimal destinations (approximately 11 meters precision)
    return '${location.latitude.toStringAsFixed(4)},${location.longitude.toStringAsFixed(4)}';
  }

  // Updated to use cache when possible and allow bypass
  Future<void> _fetchNearbyRestaurants(LatLng location, {bool bypassCache = false}) async {
    if (mounted) {
      setState(() {
        _isLoadingRestaurants = true;
      });
    }
    
    try {
      final locationKey = _getLocationKey(location);
      
      // Check cache only if bypassCache is false
      if (!bypassCache) {
        // Check in-memory cache first
        if (ExploreTab.restaurantsCache.containsKey(locationKey) && 
            ExploreTab.restaurantsCache[locationKey]!.isValid()) {
          _logger.i("Using in-memory cache for restaurants at: $locationKey");
          
          if (mounted) {
            setState(() {
              _nearbyRestaurants = ExploreTab.restaurantsCache[locationKey]!.data;
              _isLoadingRestaurants = false;
            });
          }
          return;
        }

        // Check SharedPreferences cache
        final prefs = await SharedPreferences.getInstance();
        final cachedDataJson = prefs.getString('$_restaurantsCacheKey:$locationKey');
        
        if (cachedDataJson != null) {
          final cacheData = jsonDecode(cachedDataJson);
          final cachedTimestamp = DateTime.parse(cacheData['timestamp']);
          
          // Check if cache is still valid
          if (DateTime.now().difference(cachedTimestamp) < _cacheDuration) {
            _logger.i("Using SharedPreferences cache for restaurants at: $locationKey");
            final List<dynamic> cachedList = cacheData['data'];
            final List<Map<String, dynamic>> restaurants = 
                cachedList.map((item) => Map<String, dynamic>.from(item)).toList();
            
            // Update in-memory cache
            ExploreTab.restaurantsCache[locationKey] = CachedData(restaurants);
            
            if (mounted) {
              setState(() {
                _nearbyRestaurants = restaurants;
                _isLoadingRestaurants = false;
              });
            }
            return;
          }
        }
      } // End of cache check block
      
      // No valid cache or bypassCache is true, fetch from service
      _logger.i("Fetching nearby restaurants from service at: $location (bypassCache: $bypassCache)");
      final restaurants = await _destinationService.getNearbyRestaurants(location);
      _logger.i("Received ${restaurants.length} nearby restaurants");
      
      // Cache the results regardless of bypassCache flag
      ExploreTab.restaurantsCache[locationKey] = CachedData(restaurants);
      
      // Also cache to SharedPreferences
      final prefs = await SharedPreferences.getInstance(); // Ensure prefs is available here
      final cacheData = {
        'data': restaurants,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await prefs.setString('$_restaurantsCacheKey:$locationKey', jsonEncode(cacheData));
      
      if (mounted) {
        setState(() {
          _nearbyRestaurants = restaurants;
          _isLoadingRestaurants = false;
        });
      }
    } catch (e) {
      _logger.e('Error fetching nearby restaurants: $e');
      if (mounted) {
        setState(() {
          _isLoadingRestaurants = false;
        });
      }
    }
  }

  // Updated to use cache when possible and allow bypass
  Future<void> _fetchNearbyCoffeeShops(LatLng location, {bool bypassCache = false}) async {
    if (mounted) {
      setState(() {
        _isLoadingCoffeeShops = true;
      });
    }
    
    try {
      final locationKey = _getLocationKey(location);
      
      // Check cache only if bypassCache is false
      if (!bypassCache) {
        // Check in-memory cache first
        if (ExploreTab.coffeeShopsCache.containsKey(locationKey) && 
            ExploreTab.coffeeShopsCache[locationKey]!.isValid()) {
          _logger.i("Using in-memory cache for coffee shops at: $locationKey");
          
          if (mounted) {
            setState(() {
              _nearbyCoffeeShops = ExploreTab.coffeeShopsCache[locationKey]!.data;
              _isLoadingCoffeeShops = false;
            });
          }
          return;
        }
        
        // Check SharedPreferences cache
        final prefs = await SharedPreferences.getInstance();
        final cachedDataJson = prefs.getString('$_coffeeShopsCacheKey:$locationKey');
        
        if (cachedDataJson != null) {
          final cacheData = jsonDecode(cachedDataJson);
          final cachedTimestamp = DateTime.parse(cacheData['timestamp']);
          
          // Check if cache is still valid
          if (DateTime.now().difference(cachedTimestamp) < _cacheDuration) {
            _logger.i("Using SharedPreferences cache for coffee shops at: $locationKey");
            final List<dynamic> cachedList = cacheData['data'];
            final List<Map<String, dynamic>> coffeeShops = 
                cachedList.map((item) => Map<String, dynamic>.from(item)).toList();
            
            // Update in-memory cache
            ExploreTab.coffeeShopsCache[locationKey] = CachedData(coffeeShops);
            
            if (mounted) {
              setState(() {
                _nearbyCoffeeShops = coffeeShops;
                _isLoadingCoffeeShops = false;
              });
            }
            return;
          }
        }
      } // End of cache check block
      
      // No valid cache or bypassCache is true, fetch from service
      _logger.i("Fetching nearby coffee shops from service at: $location (bypassCache: $bypassCache)");
      final coffeeShops = await _destinationService.getNearbyCoffeeShops(location);
      _logger.i("Received ${coffeeShops.length} nearby coffee shops");
      
      // Cache the results regardless of bypassCache flag
      ExploreTab.coffeeShopsCache[locationKey] = CachedData(coffeeShops);
      
      // Also cache to SharedPreferences
      final prefs = await SharedPreferences.getInstance(); // Ensure prefs is available here
      final cacheData = {
        'data': coffeeShops,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await prefs.setString('$_coffeeShopsCacheKey:$locationKey', jsonEncode(cacheData));
      
      if (mounted) {
        setState(() {
          _nearbyCoffeeShops = coffeeShops;
          _isLoadingCoffeeShops = false;
        });
      }
    } catch (e) {
      _logger.e('Error fetching nearby coffee shops: $e');
      if (mounted) {
        setState(() {
          _isLoadingCoffeeShops = false;
        });
      }
    }
  }

  // Fetch Sayyr's Selections, allow bypass
  Future<void> _fetchSayyrSelections({bool bypassCache = false}) async {
    if (mounted) {
      setState(() {
        _isLoadingSelections = true;
      });
    }

    try {
      // Check cache only if bypassCache is false
      if (!bypassCache) {
        // Check in-memory cache first
        if (ExploreTab.selectionsCache.containsKey(_selectionsCacheKey) &&
            ExploreTab.selectionsCache[_selectionsCacheKey]!.isValid()) {
          _logger.i("Using in-memory cache for Sayyr's Selections");
          if (mounted) {
            setState(() {
              _sayyrSelections = ExploreTab.selectionsCache[_selectionsCacheKey]!.data;
              _isLoadingSelections = false;
            });
          }
          return;
        }

        // Check SharedPreferences cache
        final prefs = await SharedPreferences.getInstance();
        final cachedDataJson = prefs.getString(_selectionsCacheKey);

        if (cachedDataJson != null) {
          final cacheData = jsonDecode(cachedDataJson);
          final cachedTimestamp = DateTime.parse(cacheData['timestamp']);

          // Check if cache is still valid
          if (DateTime.now().difference(cachedTimestamp) < _cacheDuration) {
            _logger.i("Using SharedPreferences cache for Sayyr's Selections");
            final List<dynamic> cachedList = cacheData['data'];
            final List<Map<String, dynamic>> selections =
                cachedList.map((item) => Map<String, dynamic>.from(item)).toList();

            // Update in-memory cache
            ExploreTab.selectionsCache[_selectionsCacheKey] = CachedData(selections);
            
            if (mounted) {
              setState(() {
                _sayyrSelections = selections;
                _isLoadingSelections = false;
              });
            }
            return;
          }
        }
      } // End of cache check block

      // No valid cache or bypassCache is true, fetch from service
      _logger.i("Fetching Sayyr's Selections from service (bypassCache: $bypassCache)");
      
      // Fetch all place details concurrently to reduce total load time
      final futures = _selectionPlaceIds.map((placeId) async {
        try {
          final details = await _destinationService.getDestinationDetails(placeId);
          if (details.containsKey('id') && !details.containsKey('error')) {
            if (_currentLocation != null) details['userLocation'] = _currentLocation;
            return details;
          } else {
            _logger.w("Failed to fetch details for selection place ID: $placeId - Error: ${details['error']}");
          }
        } catch (e) {
          _logger.e("Error fetching details for selection place ID: $placeId - $e");
        }
        return null;
      }).toList();
      final results = await Future.wait(futures);
      final selections = results.whereType<Map<String, dynamic>>().toList();
      _logger.i("Received ${selections.length} Sayyr's Selections");

      // Cache the results regardless of bypassCache flag
      ExploreTab.selectionsCache[_selectionsCacheKey] = CachedData(selections);

      // Also cache to SharedPreferences
      final prefs = await SharedPreferences.getInstance(); // Ensure prefs is available here
      final cacheData = {
        'data': selections,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await prefs.setString(_selectionsCacheKey, jsonEncode(cacheData));

      if (mounted) {
        setState(() {
          _sayyrSelections = selections;
          _isLoadingSelections = false;
        });
      }
    } catch (e) {
      _logger.e('Error fetching Sayyr\'s Selections: $e');
      if (mounted) {
        setState(() {
          _isLoadingSelections = false;
        });
      }
    }
  }

  // Handle location change from the app bar
  void _handleLocationChanged(LatLng location, String address, String neighborhood) {
    _logger.i("location changed in app bar: $location, $neighborhood, $location");
    
    if (mounted) { // Check if mounted before calling setState
      setState(() {
        _currentLocation = location;
        _isLoadingRestaurants = true;
        _isLoadingCoffeeShops = true;
        // Optionally reload selections if details might change based on location context
        _isLoadingSelections = true; 
      });
    }
    
    // Clear location-specific caches and fetch new data
    final locationKey = _getLocationKey(location);
    ExploreTab.restaurantsCache.remove(locationKey);
    ExploreTab.coffeeShopsCache.remove(locationKey);
    // Selections cache is not location-specific, but we refetch it anyway
    ExploreTab.selectionsCache.remove(_selectionsCacheKey); // Clear in-memory selection cache too
    
    // Fetch all data including selections - don't bypass cache here, 
    // as it's a new location or first load for this location
    _fetchSayyrSelections(); 
    _fetchPlacesByCategory(location);
  }

  // Fixed method to navigate to place details while preserving navigation stack
  Future<void> _navigateToDestinationDetails(Map<String, dynamic> place) async {
    if (place['isCustomDining'] == true) {
      await _openDiningPlaceDetails(place);
      return;
    }

    // Access the AppRouter state
    final navigationState = context.findAncestorStateOfType<AppRouterState>();
    if (navigationState != null) {
      // Create the details screen
      final detailsScreen = DestinationDetailsScreen(
        place: place,
        userLocation: _currentLocation,
      );
      
      // Add it to the current tab's navigation stack
      navigationState.pushToCurrentTab(detailsScreen);
    } else {
      // Fallback to traditional navigation if AppRouterState isn't found
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DestinationDetailsScreen(
            place: place,
            userLocation: _currentLocation,
          ),
        ),
      );
    }
  }

  Future<void> _openDiningPlaceDetails(Map<String, dynamic> place) async {
    final navigationState = context.findAncestorStateOfType<AppRouterState>();
    if (navigationState != null) {
      navigationState.pushToCurrentTab(DiningPlaceDetailsPage(place: place));
    } else {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DiningPlaceDetailsPage(place: place),
        ),
      );
    }
  }

  // Method to navigate to category list screen
  Future<void> _navigateToCategoryList(String categoryType, String categoryTitle, List<Map<String, dynamic>> data) async {
    // Access the AppRouter state
    final navigationState = context.findAncestorStateOfType<AppRouterState>();
    if (navigationState != null) {
      // Create the category list screen
      final categoryScreen = CategoryListScreen(
        categoryTitle: categoryTitle,
        categoryType: categoryType,
        userLocation: _currentLocation,
        initialData: data,
      );
      
      // Add it to the current tab's navigation stack
      navigationState.pushToCurrentTab(categoryScreen);
    } else {
      // Fallback to traditional navigation if AppRouterState isn't found
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CategoryListScreen(
            categoryTitle: categoryTitle,
            categoryType: categoryType,
            userLocation: _currentLocation,
            initialData: data,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
      height: 260,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: 5,  // Show 5 skeleton items while loading
        itemBuilder: (context, index) {
          return _buildSkeletonCard();
        },
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Shimmer.fromColors(
      baseColor: ThemeUtils.getPlaceholderColor(context),
      highlightColor: ThemeUtils.getPlaceholderColorLight(context),
      child: Container(
        width: 280,
        margin: EdgeInsets.only(right: 16, bottom: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          color: ThemeUtils.getPlaceholderColorLight(context),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 10,
              spreadRadius: -2,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder with top rounded corners
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
              child: Container(
                height: 130,
                width: double.infinity,
                color: ThemeUtils.getPlaceholderColor(context),
              ),
            ),
            
            // Content placeholders
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title placeholder
                  Container(
                    width: 180,
                    height: 18,
                    decoration: BoxDecoration(
                      color: ThemeUtils.getPlaceholderColorLight(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(height: 8),
                  
                  // location placeholder
                  Container(
                    width: 240,
                    height: 14,
                    decoration: BoxDecoration(
                      color: ThemeUtils.getPlaceholderColorLight(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  // Rating and arrow placeholder
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 14,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColorLight(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Spacer(),
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColorLight(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // Add a section title skeleton for use in initial load
  Widget _buildSkeletonSectionTitle() {
    return Shimmer.fromColors(
      baseColor: ThemeUtils.getPlaceholderColor(context),
      highlightColor: ThemeUtils.getPlaceholderColorLight(context),
      child: Container(
        width: 120,
        height: 24,
        margin: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: ThemeUtils.getPlaceholderColorLight(context),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  // Method to show skeleton UI for the entire explore tab during initial load
  Widget _buildFullScreenSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Greeting skeleton
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Shimmer.fromColors(
                baseColor: ThemeUtils.getPlaceholderColor(context),
                highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                child: Container(
                  width: 80,
                  height: 14,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              SizedBox(height: 8),
              Shimmer.fromColors(
                baseColor: ThemeUtils.getPlaceholderColor(context),
                highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                child: Container(
                  width: 150,
                  height: 24,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              SizedBox(height: 8),
              Shimmer.fromColors(
                baseColor: ThemeUtils.getPlaceholderColor(context),
                highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                child: Container(
                  width: 200,
                  height: 16,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        
        // Sayyr's Selections section skeleton
        _buildSkeletonSectionTitle(),
        SizedBox(height: 12),
        _buildLoadingIndicator(),
        SizedBox(height: 20),
        
        // Restaurants section skeleton
        _buildSkeletonSectionTitle(),
        SizedBox(height: 12),
        _buildLoadingIndicator(),
        SizedBox(height: 20),
        
        // Coffee Shops section skeleton
        _buildSkeletonSectionTitle(),
        SizedBox(height: 12),
        _buildLoadingIndicator(),
      ],
    );
  }

  // Method to handle pull-to-refresh
  Future<void> _handleRefresh() async {
    _logger.i("Pull to refresh triggered - bypassing cache");
    
    // Set loading states
    if (mounted) {
      setState(() {
        _isLoadingRestaurants = true;
        _isLoadingCoffeeShops = true;
        _isLoadingSelections = true;
      });
    }
    
    // Clear in-memory caches to ensure fresh fetch
    ExploreTab.restaurantsCache.clear();
    ExploreTab.coffeeShopsCache.clear();
    ExploreTab.selectionsCache.clear();
    
    // Fetch user location from DB first to ensure location is current
    await _loadUserLocationFromDatabase(); 
    
    // Check if location is available after loading location
    if (_currentLocation != null) {
      // Fetch data, explicitly bypassing cache
      await Future.wait([
        _fetchSayyrSelections(bypassCache: true),
        _fetchPlacesByCategory(_currentLocation!, bypassCache: true),
      ]);
    } else {
      // If location is still null after refresh attempt, set loading to false
      _logger.w("Refresh failed to get location, cannot fetch destinations.");
       if (mounted) {
         setState(() {
           _isLoadingRestaurants = false;
           _isLoadingCoffeeShops = false;
           _isLoadingSelections = false; // Also set selections loading to false
         });
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show full screen skeleton during first load when we don't have any data yet
    if (_isFirstLoad && _currentLocation == null) {
      // Wrap skeleton view in RefreshIndicator as well
      return RefreshIndicator(
        onRefresh: _handleRefresh,
        child: CustomScrollView(
          // Add physics to allow scrolling even when content is small (for refresh)
          physics: const AlwaysScrollableScrollPhysics(), 
          slivers: [
            PrimaryAppBar(
              showLocationSelector: true,
              onLocationChanged: _handleLocationChanged,
              showSearch: true,
            ),
            SliverToBoxAdapter(
              child: _buildFullScreenSkeleton(),
            ),
          ],
        ),
      );
    }
    
    // Wrap the main content in RefreshIndicator
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: CustomScrollView(
        // Add physics to allow scrolling even when content is small (for refresh)
        physics: const AlwaysScrollableScrollPhysics(), 
        slivers: [
          PrimaryAppBar(
            showLocationSelector: true,
            onLocationChanged: _handleLocationChanged,
            showSearch: true,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting section
                  Text(
                    _getGreeting(context),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  Text(
                    '${_name.isNotEmpty ? _name : _username} 👋',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.whereDoYouWantToExplore,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.zero,
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Sayyr's Selections Section (Added)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: _buildSectionTitle(
                    AppLocalizations.of(context)!.sayyrSelections,
                    onArrowTap: () => _navigateToCategoryList('selections', AppLocalizations.of(context)!.sayyrSelections, _sayyrSelections),
                  ), // Title for selections
                ),
                SizedBox(height: 12),
                _isLoadingSelections
                    ? _buildLoadingIndicator()
                    : _buildPlacesHorizontalList([
                        ..._customDiningCardsForLocale(context),
                        ..._sayyrSelections,
                      ]),
                SizedBox(height: 20), // Spacing after selections

                // Games and Activities Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: _buildSectionTitle(
                    AppLocalizations.of(context)!.gamesAndActivities,
                    onArrowTap: () => _navigateToCategoryList('games_activities', AppLocalizations.of(context)!.gamesAndActivities, _gamesAndActivities),
                  ),
                ),
                SizedBox(height: 12),
                // Show loading or horizontal activity cards for games and activities
                _isLoadingSelections
                    ? _buildLoadingIndicator()
                    : HorizontalActivityCards(
                        activities: _gamesAndActivities,
                        onTap: _navigateToDestinationDetails,
                      ),
                SizedBox(height: 20),

                // AlQiddiya News Section (standalone)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: _buildSectionTitle(
                    AppLocalizations.of(context)!.alqiddiyaNews,
                    onArrowTap: () => _navigateToCategoryList('alqiddiya_news', AppLocalizations.of(context)!.alqiddiyaNews, _alqiddiyaNews),
                  ),
                ),
                SizedBox(height: 12),
                _isLoadingSelections
                    ? _buildLoadingIndicator()
                  : HorizontalActivityCards(
                    activities: _alqiddiyaNews,
                    showTitle: true,
                    titleFontSize: 18,
                    onTap: _openQiddiyaNewsDetails,
                    ),
                SizedBox(height: 20),

                // Nearby Restaurants Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: _buildSectionTitle(
                    AppLocalizations.of(context)!.nearbyRestaurants,
                    onArrowTap: () => _navigateToCategoryList('restaurants', AppLocalizations.of(context)!.nearbyRestaurants, _nearbyRestaurants),
                  ),
                ),
                SizedBox(height: 12),
                _isLoadingRestaurants
                    ? _buildLoadingIndicator()
                    : _nearbyRestaurants.isEmpty
                        ? _buildEmptyPlaceholder(AppLocalizations.of(context)!.noNearbyRestaurants)
                        : _buildPlacesHorizontalList(_nearbyRestaurants),
                SizedBox(height: 20),
                
                // Coffee Shops Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: _buildSectionTitle(
                    AppLocalizations.of(context)!.nearbyCoffeeShops,
                    onArrowTap: () => _navigateToCategoryList('coffee_shops', AppLocalizations.of(context)!.nearbyCoffeeShops, _nearbyCoffeeShops),
                  ),
                ),
                SizedBox(height: 12),
                _isLoadingCoffeeShops
                    ? _buildLoadingIndicator()
                    : _nearbyCoffeeShops.isEmpty
                        ? _buildEmptyPlaceholder(AppLocalizations.of(context)!.noNearbyCoffeeShops)
                        : _buildPlacesHorizontalList(_nearbyCoffeeShops),
                // Quick action tiles: Hotel Booking & Ticket Booking (placed at bottom)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HotelBookingPage(),
                              ),
                            );
                          },
                          child: _buildQuickActionTile(
                            icon: Icons.hotel,
                            title: AppLocalizations.of(context)!.hotelBooking,
                            margin: EdgeInsets.only(right: 8),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TicketBookingPage(),
                              ),
                            );
                          },
                          child: _buildQuickActionTile(
                            icon: Icons.confirmation_number,
                            title: AppLocalizations.of(context)!.ticketBooking,
                            margin: EdgeInsets.only(left: 8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 120),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPlaceholder(String message) {
    // Improve empty state with retry button (conditionally)
    final l10n = AppLocalizations.of(context)!;
    bool canRetryNearby = !_isFirstLoad && _currentLocation != null;
    bool isSelectionsMessage = message == l10n.noSelectionsAvailable; // Check if it's the selections placeholder

    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(message, style: TextStyle(fontFamily: 'ThmanyahSans')), // Ensure font
            // Only show retry for nearby sections if applicable, not for fixed selections
            if (!isSelectionsMessage && canRetryNearby) 
              TextButton.icon(
                onPressed: () {
                  if (_currentLocation != null) {
                    // Retry fetching for the current location, bypass cache for retry button too?
                    // Let's bypass cache for retry button click for consistency with pull-to-refresh
                    _logger.i("Retry button pressed - bypassing cache");
                    setState(() { // Set loading states for the specific sections being retried
                       if (message == l10n.noNearbyRestaurants) _isLoadingRestaurants = true;
                       if (message == l10n.noNearbyCoffeeShops) _isLoadingCoffeeShops = true;
                    });
                    _fetchPlacesByCategory(_currentLocation!, bypassCache: true); 
                  }
                },
                icon: Icon(Icons.refresh),
                label: Text(l10n.retry, style: TextStyle(fontFamily: 'ThmanyahSans')), // Ensure font
              ),
            // Add retry for selections if needed
             if (isSelectionsMessage)
               TextButton.icon(
                 onPressed: () {
                   _logger.i("Retry button pressed for Selections - bypassing cache");
                   setState(() { _isLoadingSelections = true; });
                   _fetchSayyrSelections(bypassCache: true);
                 },
                 icon: Icon(Icons.refresh),
                 label: Text(l10n.retry, style: TextStyle(fontFamily: 'ThmanyahSans')), // Ensure font
               ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required String title,
    EdgeInsetsGeometry margin = EdgeInsets.zero,
  }) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? [BoxShadow(color: Colors.black12, blurRadius: 6)]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(fontFamily: 'ThmanyahSans', fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPlacesHorizontalList(List<Map<String, dynamic>> destinations) {
    
    return SizedBox(
      height: 248, // Keep enough room for card content to avoid overflow
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: destinations.length,
        itemBuilder: (context, index) {
          final place = destinations[index];
          
          // Add userLocation to place data for distance calculations if needed
          if (_currentLocation != null && !place.containsKey('userLocation')) {
            place['userLocation'] = _currentLocation;
          }

          return TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(milliseconds: 500 + (index * 50)), // Stagger animation
            curve: Curves.easeOutCubic, // Smoother curve
            builder: (context, double value, child) {
              return Transform.translate(
                 offset: Offset(0, 50 * (1 - value)), // Slide up effect
                 child: Opacity(
                   opacity: value,
                   child: child,
                 ),
               );
            },
            child: Container(
              width: 280,
              margin: EdgeInsets.only(right: 16, bottom: 4),
              child: DestinationCard(
                place: place,
                userLocation: _currentLocation,
                onTap: _navigateToDestinationDetails,
                showChevron: true,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, {VoidCallback? onArrowTap}) {
    return GestureDetector(
      onTap: onArrowTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'ThmanyahSans',
                ),
              ),
            ),
            if (onArrowTap != null)
              Icon(
                Icons.arrow_forward_ios,
                size: 20,
                color: Theme.of(context).iconTheme.color,
              ),
          ],
        ),
      ),
    );
  }

  void _openQiddiyaNewsDetails(Map<String, dynamic> news) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QiddiyaNewsDetailsPage(
          title: news['title'] as String? ?? AppLocalizations.of(context)!.alqiddiyaNews,
          imagePath: news['image'] as String? ?? 'assets/MBS_Stadium.jpg',
          newsText: news['subtitle'] as String? ?? '',
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _defaultQiddiyaNews() {
    return [
      {
        'title': 'Mohammad bin Salman Stadium',
        'subtitle': 'يحتضن استاد الأمير محمد بن سلمان أول مبارياته في كأس العالم للمنتخبات',
        'image': 'assets/MBS_Stadium.jpg',
      },
      {
        'title': 'AMG',
        'subtitle': 'افتتاح عالم مرسيدس AMG في القدية… تجربة سرعة وسباقات أسطورية بجانب الحلبة مباشرة',
        'image': 'assets/AMG.jpg',
      },
      {
        'title': 'Speed Park',
        'subtitle': 'ينطلق سبيد بارك في القدية ليأخذ عشاق السرعة إلى عالم مليء بالحماس والتحديات وتجارب السباقات الاستثنائية',
        'image': 'assets/Speed_Park.jpg',
      },
    ];
  }

  List<Map<String, dynamic>> _customDiningCardsForLocale(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return [
      {
        'id': 'qiddiya_upper_plateau_restaurant',
        'isCustomDining': true,
        'name': isArabic ? 'مطعم الهضبة العليا' : 'Upper Plateau Restaurant',
        'nameAr': 'مطعم الهضبة العليا',
        'slogan': isArabic ? 'عندما تلامس القدية السماء.' : 'When Qiddiya touches the sky.',
        'sloganAr': 'عندما تلامس القدية السماء.',
        'address': isArabic ? 'عندما تلامس القدية السماء.' : 'When Qiddiya touches the sky.',
        'description': 'At the highest peaks of Qiddiya, where the city lights meet the horizon, and luxury blends with breathtaking views, a new dining experience begins at Upper Plateau Restaurant. Panoramic views, elegant atmosphere, and unforgettable sunsets… because some places are not just visited, they are experienced.',
        'descriptionAr': 'في أعلى قمم القدية، حيث تمتد الأضواء إلى الأفق، ويمتزج الهدوء بعظمة المشهد، تأتيك تجربة استثنائية من مطعم الهضبة العليا. إطلالة بانورامية، أجواء فاخرة، وغروب لا يُنسى… لأن بعض الأماكن لا تُشاهد فقط، بل تُعاش.',
        'assetImage': 'assets/Qiddiya Upper Plateau.png',
        'primaryType': 'restaurant',
      },
      {
        'id': 'qiddiya_speed_cafe',
        'isCustomDining': true,
        'name': isArabic ? 'مقهى السرعة' : 'Speed Café',
        'nameAr': 'مقهى السرعة',
        'slogan': isArabic ? 'حين تتحول السرعة إلى شعور.' : 'Where speed becomes a feeling.',
        'sloganAr': 'حين تتحول السرعة إلى شعور.',
        'address': isArabic ? 'حين تتحول السرعة إلى شعور.' : 'Where speed becomes a feeling.',
        'description': 'Beside the roar of engines, and under the lights of Speed Park, a new experience comes to life for those who love adrenaline and atmosphere. Speed Café is more than coffee, it’s a front-row seat to the energy of the race. Signature drinks, racing vibes, and unforgettable nights… where every cup comes with a pulse of speed.',
        'descriptionAr': 'بجانب أصوات المحركات، وعلى امتداد أضواء Speed Park، يولد مكان صُمم لعشاق الأدرينالين والهدوء معًا. مقهى السرعة ليس مجرد قهوة، بل تجربة تعيش فيها نبض السباق بإطلالة مباشرة على الحلبة وأجواء لا تنام. قهوتك… على وقع السرعة.',
        'assetImage': 'assets/Speed Café.png',
        'primaryType': 'cafe',
      },
    ];
  }
}

// Helper class for in-memory caching with expiration
class CachedData<T> {
  final T data;
  final DateTime timestamp;
  static const Duration validity = Duration(minutes: 60); // Cache validity: 60 minutes
  
  CachedData(this.data) : timestamp = DateTime.now();
  
  bool isValid() {
    return DateTime.now().difference(timestamp) < validity;
  }
}