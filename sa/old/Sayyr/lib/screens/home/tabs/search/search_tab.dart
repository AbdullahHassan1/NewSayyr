import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/theme_utils.dart';
import '../../../../widgets/primary_app_bar.dart';
import '../../../../widgets/search_bar.dart';
import '../../../../services/destination_service.dart';
import '../../../../services/location_service.dart';
import '../../../../services/gemini_service.dart'; // Import GeminiService
import '../../../../utils/custom_dining_places.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../destination_details.dart'; // Import DestinationDetailsScreen
import '../../../../app/router.dart'; // Import AppRouter for accessing AppRouterState
import 'dart:math'; // Import for distance calculation
import '../../../../widgets/destination_card.dart'; // Add this import for the DestinationCard
import '../explore/dining_place_details_page.dart';
import 'category_page.dart'; // Import CategoryPage

// Add ShimmerEffect widget for skeleton UI
class ShimmerEffect extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color highlightColor;
  final Duration duration;

  const ShimmerEffect({
    super.key,
    required this.child,
    this.baseColor = const Color(0xFFE0E0E0),
    this.highlightColor = const Color(0xFFF5F5F5),
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  ShimmerEffectState createState() => ShimmerEffectState();
}

class ShimmerEffectState extends State<ShimmerEffect> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
    
    _animation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine)
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                widget.baseColor,
                widget.highlightColor,
                widget.baseColor,
              ],
              stops: const [0.0, 0.5, 1.0],
              begin: Alignment(_animation.value - 1, 0.0),
              end: Alignment(_animation.value, 0.0),
              tileMode: TileMode.clamp,
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => SearchTabState();
}

// Make the state class public so it can be accessed from AppRouter
class SearchTabState extends State<SearchTab> with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();
  final DestinationService _destinationService = DestinationService();
  final LocationService _locationService = LocationService();
  final FocusNode _searchFocusNode = FocusNode();
  final GeminiService _geminiService = GeminiService();
  
  String _searchQuery = '';
  String _selectedCategory = '';  // Changed from 'الكل' to empty string
  bool _isLoading = false;
  bool _isSearching = false;
  bool _isLocating = true;
  List<String> _searchHistory = [];
  bool _showSearchHistory = false;
  
  // AI search toggle
  final bool _aiSearchEnabled = true;
  String _originalQuery = '';
  
  // Debounce timer
  Timer? _debounceTimer;

  // Animation controller for AI icon spin
  late AnimationController _aiIconAnimationController; // Renamed for clarity

  // User's current location
  LatLng? _userLocation;

  // Default location for Riyadh center (fallback)
  final LatLng _defaultLocation = const LatLng(24.7136, 46.6753);

  // Map categories to API types
  final Map<String, String> _categoryToApiType = {
    'المطاعم': 'restaurant',
    'المقاهي': 'cafe',
    'المتنزهات': 'park',
    'التسوق': 'shopping_mall',
    'المعالم السياحية': 'tourist_attraction',
    'الترفيه': 'amusement_park',
    'الصحة والجمال': 'spa',
    'الخدمات': 'bank',
  };

  List<Map<String, dynamic>> _searchResults = [];
  bool _hasSearched = false;

  // Add timeouts for API requests
  final Duration _apiTimeout = const Duration(seconds: 10);
  
  // Add cache for search results
  final Map<String, List<Map<String, dynamic>>> _resultsCache = {};
  
  // Add timestamp for cache expiration
  DateTime? _lastCacheUpdate;

  // Get current location to use for searches
  LatLng get _searchLocation => _userLocation ?? _defaultLocation;

  List<Map<String, dynamic>> get _filteredDestinations {
    if (_searchResults.isEmpty) {
      return [];
    }

    if (_selectedCategory.isEmpty) {
      return _searchResults;
    }

    String apiCategory = _categoryToApiType[_selectedCategory] ?? '';
    if (apiCategory.isEmpty) {
      return _searchResults;
    }

    // Regular filtering for other categories
    return _searchResults.where((place) {
      if (place['types'] != null) {
        List<dynamic> types = place['types'];
        return types.contains(apiCategory);
      }
      return false;
    }).toList();
  }

  // Get the user's current location with higher priority for database location
  Future<void> _getUserLocation() async {
    setState(() {
      _isLocating = true;
    });

    try {
      // Try to get location from shared preferences first (fastest)
      final prefs = await SharedPreferences.getInstance();
      final double? lat = prefs.getDouble('user_lat');
      final double? lng = prefs.getDouble('user_lng');
      
      if (lat != null && lng != null) {
        setState(() {
          _userLocation = LatLng(lat, lng);
          _isLocating = false;
        });
        debugPrint('Using cached location from SharedPreferences: $lat, $lng');
        
        // Continue background refresh from Firebase/GPS in parallel
        _refreshLocationInBackground();
        return;
      }
      
      // First try to get the location from Firebase using LocationService
      final userLocationData = await _locationService.fetchCurrentUserLocationFromDB();

      // Use direct database fetch for most accurate data
      if (userLocationData != null && userLocationData.containsKey('latLng')) {
        setState(() {
          _userLocation = userLocationData['latLng'] as LatLng;
          _isLocating = false;
        });
        debugPrint('Using fresh user location from Firebase: ${_userLocation!.latitude}, ${_userLocation!.longitude}');
        
        // Save to shared preferences for faster future loading
        await prefs.setDouble('user_lat', _userLocation!.latitude);
        await prefs.setDouble('user_lng', _userLocation!.longitude);
        return;
      }
      
      // Try cached version as fallback
      final cachedlocationData = await _locationService.getCurrentLocation();
      if (cachedlocationData != null && cachedlocationData.containsKey('latLng')) {
        setState(() {
          _userLocation = cachedlocationData['latLng'] as LatLng;
          _isLocating = false;
        });
        debugPrint('Using cached location from Firebase: ${_userLocation!.latitude}, ${_userLocation!.longitude}');
        return;
      }
      
      // If no location in Firebase, try to get the device's current location
      final permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
            ));

        final currentLocation = LatLng(position.latitude, position.longitude);
        
        setState(() {
          _userLocation = currentLocation;
          _isLocating = false;
        });

        debugPrint('Using device location: ${_userLocation!.latitude}, ${_userLocation!.longitude}');
      } else {
        throw Exception('Location permission denied');
      }
    } catch (e) {
      debugPrint('Error getting user location: $e');
      setState(() {
        _userLocation = _defaultLocation;
        _isLocating = false;
      });
      debugPrint('Using default location: ${_defaultLocation.latitude}, ${_defaultLocation.longitude}');
    }
  }
  
  // Refresh location in background without blocking UI
  Future<void> _refreshLocationInBackground() async {
    try {
      final userLocationData = await _locationService.fetchCurrentUserLocationFromDB();
      
      if (userLocationData != null && userLocationData.containsKey('latLng')) {
        final location = userLocationData['latLng'] as LatLng;
        
        if (mounted) {
          setState(() {
            _userLocation = location;
          });
          
          // Update cache
          final prefs = await SharedPreferences.getInstance();
          await prefs.setDouble('user_lat', location.latitude);
          await prefs.setDouble('user_lng', location.longitude);
        }
        debugPrint('Background location update successful');
      }
    } catch (e) {
      debugPrint('Background location update failed: $e');
    }
  }

  // Load search history from SharedPreferences
  Future<void> _loadSearchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _searchHistory = prefs.getStringList('search_history') ?? [];
      });
    } catch (e) {
      debugPrint('Error loading search history: $e');
    }
  }

  // Save search to history
  Future<void> _saveToSearchHistory(String query) async {
    if (query.isEmpty) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Add to history, remove duplicates, and keep only most recent searches
      _searchHistory.remove(query);
      _searchHistory.insert(0, query);
      
      // Keep only last 10 searches
      if (_searchHistory.length > 10) {
        _searchHistory = _searchHistory.sublist(0, 10);
      }
      
      await prefs.setStringList('search_history', _searchHistory);
    } catch (e) {
      debugPrint('Error saving search history: $e');
    }
  }

  // Clear search history
  Future<void> _clearSearchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('search_history');
      setState(() {
        _searchHistory = [];
        _showSearchHistory = false;
      });
    } catch (e) {
      debugPrint('Error clearing search history: $e');
    }
  }

  // Load initial recommended places with better location accuracy
  Future<void> _loadInitialPlaces() async {
    // Skip loading initial places completely - we'll just show the empty state
    setState(() {
      _isLoading = false;
      _searchResults = [];  // Ensure results are empty initially
    });
  }
  
  void _refreshPlaces() {
    _clearCache();
    _loadInitialPlaces();
  }

  // Handle search with debouncing
  void _handleSearchInput(String query) {
    setState(() {
      _searchQuery = query;
      _showSearchHistory = query.isEmpty;
    });

    _debounceTimer?.cancel();
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
        _selectedCategory = '';
      });
      _saveClearedSearchState(); // Save the cleared state
      _loadInitialPlaces();
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && _searchQuery.trim().isNotEmpty) {
        _searchDestinations();
      }
    });
  }

  // Improved search functionality with suggestions
  Future<void> _searchDestinations() async {
    if (_searchQuery.isEmpty) {
      // If search is cleared, load recommended places
      _loadInitialPlaces();
      return;
    }

    setState(() {
      _isSearching = true;
      _hasSearched = true;
      _showSearchHistory = false;
      _originalQuery = _searchQuery;
    });

    try {
      final customMatches = searchCustomDiningPlaces(_searchQuery, Localizations.localeOf(context).languageCode);
      if (customMatches.isNotEmpty) {
        final sortedCustom = _addDistanceAndSort(customMatches);
        if (mounted) {
          setState(() {
            _searchResults = sortedCustom;
            _isSearching = false;
          });
        }
        return;
      }

      List<Map<String, dynamic>> results = [];

      final String rawCacheKey = 'raw_search_${_searchQuery.trim().toLowerCase()}_${_searchLocation.latitude.toStringAsFixed(4)}_${_searchLocation.longitude.toStringAsFixed(4)}';
      if (_resultsCache.containsKey(rawCacheKey) &&
          _lastCacheUpdate != null &&
          DateTime.now().difference(_lastCacheUpdate!) < const Duration(minutes: 5)) {
        results = _resultsCache[rawCacheKey]!;
      } else {
        results = await _destinationService.searchPlacesByQuery(
          location: _searchLocation,
          query: _searchQuery,
          radius: 5000,
        ).timeout(_apiTimeout, onTimeout: () {
          debugPrint('Raw query search request timed out for: $_searchQuery');
          return [];
        });
        results = results.take(10).toList();
        _resultsCache[rawCacheKey] = results;
        _lastCacheUpdate = DateTime.now();
      }

      if (results.isNotEmpty) {
        results = _addDistanceAndSort(results);

        if (results.isNotEmpty) {
          await _saveToSearchHistory(_originalQuery);
        }

        if (mounted) {
          setState(() {
            _searchResults = results;
            _isSearching = false;
          });

          if (results.isNotEmpty) {
            _saveSearchState();
          }
        }
        return;
      }

      String? placeType;
      String? searchKeyword;

      // Use AI as a fallback to refine the search when raw text search returns no results
      try {
        final aiParamsString = await _geminiService.convertToKeywords(
          _searchQuery, 
          userLocation: _userLocation
        );
        
        // Parse the parameters from the returned string
        if (aiParamsString.contains('type=') && aiParamsString.contains('&keyword=')) {
          placeType = RegExp(r'type=([a-z_]+)').firstMatch(aiParamsString)?.group(1);
          searchKeyword = RegExp(r'keyword=([a-zA-Z0-9\+_]+)').firstMatch(aiParamsString)?.group(1);
          
          if (placeType != null && searchKeyword != null) {
            searchKeyword = searchKeyword.replaceAll('+', ' ');
            
            debugPrint('Original query: $_searchQuery');
            debugPrint('Using type: $placeType, keywords: $searchKeyword');
          }
        } else {
          debugPrint('AI conversion did not return the expected format. Using original query.');
        }
      } catch (e) {
        debugPrint('Error converting query to keywords: $e');
      } finally {
      }
      
      // If we have valid AI parameters, search using type and keyword parameters
      if (_aiSearchEnabled && placeType != null && searchKeyword != null) {
        // Use nearbysearch with the extracted parameters, like the example URL format
        // Example: https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=25.276987,55.296249&radius=1500&type=cafe&keyword=quiet&key=YOUR_API_KEY
        
        // Create cache key specifically for this AI-powered search
        final String cacheKey = 'ai_search_${placeType}_${searchKeyword}_${_searchLocation.latitude.toStringAsFixed(4)}_${_searchLocation.longitude.toStringAsFixed(4)}';
        
        if (_resultsCache.containsKey(cacheKey) &&
            _lastCacheUpdate != null &&
            DateTime.now().difference(_lastCacheUpdate!) < const Duration(minutes: 5)) {
          debugPrint('Using cached AI search results for type: $placeType, keyword: $searchKeyword');
          results = _resultsCache[cacheKey]!;
        } else {
          // Call the Location Service with the type and keyword parameters
          results = await _destinationService.getNearbyDestinations(
            location: _searchLocation,
            type: placeType,
            radius: 5000,
            keyword: searchKeyword.replaceAll('+', ' ') // Convert + back to spaces for the API call
          ).timeout(_apiTimeout, onTimeout: () {
            debugPrint('AI search request timed out for type: $placeType, keyword: $searchKeyword');
            return [];
          });
          
          // Limit to 10 results
          results = results.take(10).toList();
          
          // Cache search results
          _resultsCache[cacheKey] = results;
          _lastCacheUpdate = DateTime.now();
        }
      } else {
        // no AI params: fall back to type‐based search
        await _trySearchByType(_originalQuery);
        return;
      }

      // Sort results by distance to user's location if possible
      results = _addDistanceAndSort(results);

      // Save successful search to history (always save the original user query)
      if (results.isNotEmpty) {
        await _saveToSearchHistory(_originalQuery); 
      }

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
        
        // Save search state after successful search
        if (results.isNotEmpty) {
          _saveSearchState();
        }
      }
      
      // If we got no results with the enhanced search, try search by type
      // Use the original query for type inference, not the keywords
      if (results.isEmpty) {
        _trySearchByType(_originalQuery); 
      }
    } catch (e) {
      debugPrint('Error searching places: $e');
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }
  
  // New method to try searching by inferring the type from the query
  Future<void> _trySearchByType(String query) async {
    try {
      String inferredType = '';
      String arabicCategory = '';
      
      // Try to infer a place type from the query
      if (query.toLowerCase().contains('restaurant') || query.toLowerCase().contains('food') || 
          query.contains('مطعم') || query.contains('طعام')) {
        inferredType = 'restaurant';
        arabicCategory = 'المطاعم';
      } else if (query.toLowerCase().contains('cafe') || query.toLowerCase().contains('coffee') || 
                query.contains('مقهى') || query.contains('قهوة')) {
        inferredType = 'cafe';
        arabicCategory = 'المقاهي';
      } else if (query.toLowerCase().contains('park') || query.toLowerCase().contains('garden') || 
                query.contains('متنزه') || query.contains('حديقة')) {
        inferredType = 'park';
        arabicCategory = 'المتنزهات';
      } else if (query.toLowerCase().contains('mall') || query.toLowerCase().contains('shopping') || 
                query.contains('تسوق') || query.contains('مول')) {
        inferredType = 'shopping_mall';
        arabicCategory = 'التسوق';
      } else if (query.toLowerCase().contains('tourist') || query.toLowerCase().contains('attraction') || 
                query.contains('سياحية') || query.contains('معلم')) {
        inferredType = 'tourist_attraction';
        arabicCategory = 'المعالم السياحية';
      } else if (query.toLowerCase().contains('entertainment') || query.toLowerCase().contains('fun') || 
                query.contains('ترفيه') || query.contains('ألعاب')) {
        inferredType = 'amusement_park';
        arabicCategory = 'الترفيه';
      } else if (query.toLowerCase().contains('spa') || query.toLowerCase().contains('beauty') || 
                query.contains('صحة') || query.contains('جمال')) {
        inferredType = 'spa';
        arabicCategory = 'الصحة والجمال';
      } else if (query.toLowerCase().contains('bank') || query.toLowerCase().contains('service') || 
                query.contains('بنك') || query.contains('خدمة')) {
        inferredType = 'bank';
        arabicCategory = 'الخدمات';
      }
      
      if (inferredType.isNotEmpty && arabicCategory.isNotEmpty) {
        // Update category selection
        setState(() {
          _selectedCategory = arabicCategory;
        });
        
        // Fetch results for this type
        final results = await _destinationService.getNearbyDestinations(
          location: _searchLocation,
          type: inferredType,
          radius: 5000,
        ).timeout(_apiTimeout, onTimeout: () {
          debugPrint('Typed search request timed out');
          return [];
        });
        
        if (results.isNotEmpty && mounted) {
          final sortedResults = _addDistanceAndSort(results);
          
          setState(() {
            _searchResults = sortedResults;
            _isSearching = false;
          });
          
          // Save search state after successful type-based search
          _saveSearchState();
        }
      }
    } catch (e) {
      debugPrint('Error in typed search fallback: $e');
    }
  }
  
  // Clear cache to force refresh
  void _clearCache() {
    _resultsCache.clear();
    _lastCacheUpdate = null;
  }

  // Calculate distance between two points
  double _calculateDistance(LatLng point1, LatLng point2) {
    // Using the Haversine formula to calculate distance between two points on Earth
    const double earthRadius = 6371000; // Earth's radius in meters
    
    // Convert latitude and longitude from degrees to radians
    final double lat1 = point1.latitude * (pi / 180);
    final double lon1 = point1.longitude * (pi / 180);
    final double lat2 = point2.latitude * (pi / 180);
    final double lon2 = point2.longitude * (pi / 180);
    
    // Haversine formula
    final double dLat = lat2 - lat1;
    final double dLon = lon2 - lon1;
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final double distance = earthRadius * c;
    
    return distance; // Returns distance in meters
  }
  
  // Add distance information to places and sort by proximity
  List<Map<String, dynamic>> _addDistanceAndSort(List<Map<String, dynamic>> places) {
    if (_userLocation == null || places.isEmpty) {
      return places;
    }
    
    // Create a new list to avoid modifying the original
    final placesWithDistance = places.map((place) {
      // Create a new map with all existing properties
      final newPlace = Map<String, dynamic>.from(place);
      
      // Calculate distance if place has coordinates
      if (place.containsKey('latLng') && place['latLng'] is LatLng) {
        final distance = _calculateDistance(_userLocation!, place['latLng']);
        newPlace['distance'] = distance;
      } else if (place.containsKey('latitude') && place.containsKey('longitude') && 
                 place['latitude'] != null && place['longitude'] != null) {
        final placeLocation = LatLng(place['latitude'], place['longitude']);
        final distance = _calculateDistance(_userLocation!, placeLocation);
        newPlace['distance'] = distance;
        if (newPlace['latLng'] == null) {
          newPlace['latLng'] = placeLocation;
        }
      }
      
      return newPlace;
    }).where((place) {
      // Filter out places that are more than 50km away
      if (place.containsKey('distance')) {
        final distance = place['distance'] as double;
        return distance <= 50000; // 50km in meters
      }
      return true; // Keep places without distance information
    }).toList();
    
    // First check if results have relevance scores from the search service
    final hasRelevanceScores = places.any((place) => place.containsKey('relevanceScore'));
    
    if (hasRelevanceScores && _hasSearched) {
      // If searching, prioritize relevance over distance
      placesWithDistance.sort((a, b) {
        // First compare relevance scores
        int relevanceComparison = (b['relevanceScore'] ?? 0).compareTo(a['relevanceScore'] ?? 0);
        if (relevanceComparison != 0) return relevanceComparison;
        
        // If same relevance, compare by distance
        if (a.containsKey('distance') && b.containsKey('distance')) {
          return (a['distance'] as double).compareTo(b['distance'] as double);
        } else if (a.containsKey('distance')) {
          return -1;
        } else if (b.containsKey('distance')) {
          return 1;
        } else {
          // Fall back to rating
          return (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0);
        }
      });
    } else {
      // For general browsing, use a balanced approach of distance and rating
      placesWithDistance.sort((a, b) {
        // Get distances, defaulting to max value if not available
        double distanceA = a.containsKey('distance') ? a['distance'] : double.maxFinite;
        double distanceB = b.containsKey('distance') ? b['distance'] : double.maxFinite;
        
        // Get ratings, defaulting to 0 if not available
        double ratingA = a['rating'] ?? 0.0;
        double ratingB = b['rating'] ?? 0.0;
        
        // Create a score that balances distance and rating
        // For places within 2km, rating matters more
        // For places farther away, distance matters more
        double scoreA = distanceA < 2000 ? (ratingA * 500) - distanceA : 5000 - distanceA + (ratingA * 100);
        double scoreB = distanceB < 2000 ? (ratingB * 500) - distanceB : 5000 - distanceB + (ratingB * 100);
        
        return scoreB.compareTo(scoreA);
      });
    }
    
    return placesWithDistance;
  }

  // Add a method to handle focus changes
  void _onFocusChange() {
    setState(() {
      // Update state when focus changes to rebuild the border
      if (_searchFocusNode.hasFocus && _searchController.text.isEmpty) {
        _showSearchHistory = true;
      }
      // No need to explicitly set _showSearchHistory to false here,
      // other interactions handle that.
    });
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      // Only update the query and show history, do not trigger search while typing
      setState(() {
        _searchQuery = _searchController.text;
        _showSearchHistory = _searchController.text.isEmpty && _searchFocusNode.hasFocus; // Show history only if focused and empty
      });
    });
    // Add the focus listener
    _searchFocusNode.addListener(_onFocusChange);
    setState(() {
      _isLocating = true;
      _isLoading = false;
    });
    _getUserLocation();
    _loadSearchHistory();
    
    // Restore previous search state if exists
    _restoreSearchState();

    // Initialize animation controller for AI icon
    _aiIconAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    // Define rotation animation (0 to 360 degrees)
  }

  @override
  void dispose() {
    _searchController.dispose();
    // Remove the focus listener
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    // Dispose animation controller
    _aiIconAnimationController.dispose();
    super.dispose();
  }

  // Enhanced _buildSearchBar with autocomplete suggestions and AI toggle
  Widget _buildSearchBar() {
    final l10n = AppLocalizations.of(context)!;
    return CustomSearchBar(
      controller: _searchController,
      focusNode: _searchFocusNode,
      searchQuery: _searchQuery,
      showSearchHistory: _showSearchHistory,
      isSearching: _isSearching,
      hasSearched: _hasSearched,
      hintText: l10n.searchHint,
      onClear: () {
        _searchController.clear();
        // Keep focus if user clears text while focused
        // _searchFocusNode.requestFocus(); // Optional: keep focus
        setState(() {
          _searchQuery = '';
          _searchResults = [];
          _hasSearched = false;
          _showSearchHistory = _searchFocusNode.hasFocus; // Show history if focused
          _selectedCategory = '';
        });
        // Save the cleared search state
        _saveClearedSearchState();
        _loadInitialPlaces();
      },
      onChanged: _handleSearchInput, // Only update query, do not search
      onSubmitted: (_) => _searchDestinations(), // Only search on submit/enter
      categoryGrid: _buildCategoryGrid(),
    );
  }

  // Category grid widget for browsing
  Widget _buildCategoryGrid() {
    final l10n = AppLocalizations.of(context)!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Browse Categories Header
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 16),
          child: Text(
            l10n.browseCategories,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.titleLarge?.color,
              fontFamily: 'ThmanyahSans',
            ),
          ),
        ),
        // Category Grid
        _buildCategoryGridView(),
      ],
    );
  }

  // Separated category grid view
  Widget _buildCategoryGridView() {
    final l10n = AppLocalizations.of(context)!;
    
    final categories = [
      {
        'key': 'restaurants',
        'title': l10n.categoryRestaurants,
        'subtitle': l10n.categoryRestaurantsSubtitle,
        'icon': Icons.restaurant,
        'color': const Color(0xFFFF6B6B),
        'type': 'restaurant',
        'gradient': [const Color(0xFFFF6B6B), const Color(0xFFFF8E8E)],
      },
      {
        'key': 'cafes',
        'title': l10n.categoryCafes,
        'subtitle': l10n.categoryCafesSubtitle,
        'icon': Icons.coffee,
        'color': const Color(0xFF4ECDC4),
        'type': 'cafe',
        'gradient': [const Color(0xFF4ECDC4), const Color(0xFF6FE9E0)],
      },
      {
        'key': 'parks',
        'title': l10n.categoryParks,
        'subtitle': l10n.categoryParksSubtitle,
        'icon': Icons.park,
        'color': const Color(0xFF45B7D1),
        'type': 'park',
        'gradient': [const Color(0xFF45B7D1), const Color(0xFF6BC8E0)],
      },
      {
        'key': 'shopping',
        'title': l10n.categoryShopping,
        'subtitle': l10n.categoryShoppingSubtitle,
        'icon': Icons.shopping_bag,
        'color': const Color(0xFF96CEB4),
        'type': 'shopping_mall',
        'gradient': [const Color(0xFF96CEB4), const Color(0xFFADD8C7)],
      },
      {
        'key': 'tourist_attractions',
        'title': l10n.categoryTouristAttractions,
        'subtitle': l10n.categoryTouristAttractionsSubtitle,
        'icon': Icons.tour,
        'color': const Color(0xFFFECA57),
        'type': 'tourist_attraction',
        'gradient': [const Color(0xFFFECA57), const Color(0xFFFFD675)],
      },
      {
        'key': 'entertainment',
        'title': l10n.categoryEntertainment,
        'subtitle': l10n.categoryEntertainmentSubtitle,
        'icon': Icons.sports_esports,
        'color': const Color(0xFFBA68C8),
        'type': 'amusement_park',
        'gradient': [const Color(0xFFBA68C8), const Color(0xFFC782D1)],
      },
      {
        'key': 'health_beauty',
        'title': l10n.categoryHealthBeauty,
        'subtitle': l10n.categoryHealthBeautySubtitle,
        'icon': Icons.spa,
        'color': const Color(0xFFFF7043),
        'type': 'spa',
        'gradient': [const Color(0xFFFF7043), const Color(0xFFFF8A65)],
      },
      {
        'key': 'services',
        'title': l10n.categoryServices,
        'subtitle': l10n.categoryServicesSubtitle,
        'icon': Icons.business,
        'color': const Color(0xFF42A5F5),
        'type': 'bank',
        'gradient': [const Color(0xFF42A5F5), const Color(0xFF64B5F6)],
      },
    ];

    return Padding(
      padding: EdgeInsets.zero,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.6,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return _buildCategoryCard(category);
        },
      ),
    );
  }

  // Category card widget
  Widget _buildCategoryCard(Map<String, dynamic> category) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Darken gradient colors in dark mode
    List<Color> gradientColors = (category['gradient'] as List<Color>).map((color) {
      if (isDark) {
        // Reduce brightness and saturation for dark mode
        final hslColor = HSLColor.fromColor(color);
        return hslColor.withLightness((hslColor.lightness * 0.4).clamp(0.0, 1.0))
                      .withSaturation((hslColor.saturation * 0.7).clamp(0.0, 1.0))
                      .toColor();
      }
      return color;
    }).toList();
    
    return GestureDetector(
      onTap: () {
        // Navigate to category page using AppRouter to preserve tab bar
        final routerState = AppRouter.of(context);
        final categoryScreen = CategoryPage(
          category: category,
          userLocation: _userLocation,
        );
        routerState?.pushToCurrentTab(categoryScreen);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : category['color']).withOpacity(isDark ? 0.5 : 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background pattern
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark ? Colors.white : Colors.white).withAlpha((isDark ? 5 : (0.1 * 255).round())),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -30,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark ? Colors.white : Colors.white).withAlpha((isDark ? 3 : (0.05 * 255).round())),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          category['title'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'ThmanyahSans',
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          category['icon'],
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    category['subtitle'],
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withAlpha((0.9 * 255).round()),
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Handle address selection from app bar
  void _handleLocationChanged(LatLng location, String address, String neighborhood) {
    debugPrint("Address changed in search tab: $location, $neighborhood, $address");
    
    setState(() {
      _userLocation = location;
      // Save to shared preferences for faster future loading
      _saveLocationToPrefs(location);
    });
    
    // Clear search results when location changes
    if (_searchResults.isNotEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
      });
      
      // Clear cache to force new searches with updated location
      _clearCache();
      
      // Show a toast message indicating location change
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تغيير الموقع إلى $neighborhood'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.only(bottom: 20, right: 20, left: 20),
        ),
      );
    }
  }
  
  // Helper method to save location to shared preferences
  Future<void> _saveLocationToPrefs(LatLng location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('user_lat', location.latitude);
      await prefs.setDouble('user_lng', location.longitude);
    } catch (e) {
      debugPrint('Error saving location to SharedPreferences: $e');
    }
  }

  // Also move up the no results state
  Widget _buildNoResultsState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Transform.translate(
        offset: const Offset(0, -60), // Move up by 60 pixels
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ThemeUtils.getPlaceholderColorLight(context),
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 64,
                color: ThemeUtils.getSecondaryTextColor(context),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.noResults,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color,
                fontFamily: 'ThmanyahSans',
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n.tryOtherKeywordsOrSuggestions,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: ThemeUtils.getSecondaryTextColor(context),
                  fontFamily: 'ThmanyahSans',
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Suggestion to try different search
            TextButton.icon(
              onPressed: () {
                _searchController.clear();
                FocusScope.of(context).requestFocus(_searchFocusNode);
                setState(() {
                  _hasSearched = false;
                  _selectedCategory = '';
                });
              },
              icon: Icon(Icons.refresh, color: AppColors.primaryColor),
              label: Text(
                l10n.newSearch,
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontFamily: 'ThmanyahSans',
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                backgroundColor: AppColors.primaryColor.withAlpha((0.1 * 255).round()),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: GestureDetector(
        onTap: () {
          // Hide search history when tapping elsewhere
          if (_showSearchHistory) {
            setState(() {
              _showSearchHistory = false;
            });
          }
          // Dismiss keyboard
          FocusScope.of(context).unfocus();
        },
        child: RefreshIndicator(
          onRefresh: () async {
            _refreshPlaces();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              PrimaryAppBar(
                showLocationSelector: true,
                onLocationChanged: _handleLocationChanged,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchBar(),
                      if (_isLocating && !_showSearchHistory)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'جاري تحديد موقعك...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ThemeUtils.getSecondaryTextColor(context),
                                  fontFamily: 'ThmanyahSans',
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (_showSearchHistory)
                SliverToBoxAdapter(
                  child: _buildSearchHistory(),
                ),
              if (!_showSearchHistory) ...[
                // Replace CircularProgressIndicator with Skeleton Grid
                if (_isLoading || _isSearching)
                  _buildSkeletonGrid(), // Use the skeleton grid here
                // Empty state removed - categories are shown directly in the main content
                if (!_isLoading && !_isSearching && _hasSearched) 
                  _filteredDestinations.isEmpty
                    ? SliverFillRemaining(
                        child: _buildNoResultsState(), // Use the enhanced no results state
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            // Replace the direct call to _buildDestinationCard with the DestinationCard widget
                            (context, index) => DestinationCard(
                              place: _filteredDestinations[index],
                              userLocation: _userLocation,
                              onTap: _navigateToDestinationDetails,
                            ),
                            childCount: _filteredDestinations.length,
                          ),
                        ),
                      ),
              ],
              // Add SliverToBoxAdapter with padding at the bottom of the page
              SliverToBoxAdapter(
                child: SizedBox(height: 120), // Same 120px padding as in explore_tab.dart
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // New method to build the skeleton grid
  Widget _buildSkeletonGrid() {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildSkeletonCard(),
          childCount: 6, // Display 6 skeleton cards
        ),
      ),
    );
  }

  // Updated method to build a single skeleton card with shimmer effect
  Widget _buildSkeletonCard() {
    final skeletonBaseColor = ThemeUtils.getPlaceholderColor(context);

    return Container(
      decoration: BoxDecoration(
        color: ThemeUtils.getCardColor(context),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: ThemeUtils.getCardShadowColor(context),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Placeholder with rounded corners and shimmer effect
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            child: ShimmerEffect(
              child: Container(
                height: 120,
                width: double.infinity,
                color: skeletonBaseColor,
              ),
            ),
          ),
          
          // Place Details skeleton
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Place name skeleton
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: ShimmerEffect(
                            child: Container(
                              height: 14,
                              color: skeletonBaseColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  
                  // Location icon + address skeleton
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: ShimmerEffect(
                          child: Container(
                            height: 12,
                            width: 12,
                            color: skeletonBaseColor,
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: ShimmerEffect(
                            child: Container(
                              height: 12,
                              color: skeletonBaseColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  
                  // Place type and rating chips skeleton
                  Row(
                    children: [
                      // Type chip skeleton
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: ShimmerEffect(
                          child: Container(
                            height: 20,
                            width: 60,
                            color: skeletonBaseColor,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      
                      // Rating chip skeleton
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: ShimmerEffect(
                          child: Container(
                            height: 20,
                            width: 40,
                            color: skeletonBaseColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHistory() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      // Keep the outer container styling
      margin: const EdgeInsets.only(top: 8, left: 16, right: 16), // Added horizontal margin to match padding
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0), // Adjusted padding
      decoration: BoxDecoration(
        color: ThemeUtils.getCardColor(context),
        borderRadius: BorderRadius.circular(20), // Slightly reduced radius
        boxShadow: [
          BoxShadow(
            color: ThemeUtils.getCardShadowColor(context),
            blurRadius: 8, // Reduced blur
            offset: const Offset(0, 4), // Adjusted offset
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // Make column take minimum space
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.searchHistory,
                style: TextStyle(
                  fontSize: 15, // Slightly smaller
                  fontWeight: FontWeight.bold,
                  fontFamily: 'ThmanyahSans',
                  color: Theme.of(context).textTheme.titleMedium?.color,
                ),
              ),
              if (_searchHistory.isNotEmpty)
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size(50, 30), // Ensure button is tappable
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    alignment: Alignment.centerRight,
                  ),
                  onPressed: _clearSearchHistory,
                  child: Text(
                    l10n.clearAll,
                    style: TextStyle(
                      color: AppColors.primaryColor.withAlpha((0.8 * 255).round()), // Slightly faded color
                      fontFamily: 'ThmanyahSans',
                      fontSize: 13, // Slightly smaller
                    ),
                  ),
                ),
            ],
          ),
          // Add a divider if there are history items
          if (_searchHistory.isNotEmpty)
            Divider(height: 16, thickness: 0.5, color: ThemeUtils.getDividerColor(context)), 
          
          if (_searchHistory.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0), // Increased padding
              child: Center(
                child: Text(
                  l10n.noPreviousSearches,
                  style: TextStyle(
                    color: ThemeUtils.getSecondaryTextColor(context),
                    fontFamily: 'ThmanyahSans',
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          
          // Use Column instead of ListView for short lists
          if (_searchHistory.isNotEmpty)
            Column(
              children: List.generate(_searchHistory.length, (index) {
                final query = _searchHistory[index];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Icons.history, color: ThemeUtils.getSecondaryTextColor(context), size: 20), // Smaller icon
                      title: Text(
                        query,
                        style: TextStyle(fontFamily: 'ThmanyahSans', fontSize: 14), // Consistent font size
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Icon(Icons.north_west, color: ThemeUtils.getSecondaryTextColor(context), size: 16), // Add a small arrow icon
                      onTap: () {
                        _searchController.text = query;
                        setState(() {
                          _searchQuery = query;
                          _showSearchHistory = false;
                        });
                        _searchDestinations();
                      },
                      contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 4), // Reduced padding
                      dense: true,
                    ),
                    // Add divider except for the last item
                    if (index < _searchHistory.length - 1)
                      Divider(height: 1, thickness: 0.5, color: ThemeUtils.getDividerColor(context), indent: 40, endIndent: 10), // Indented divider
                  ],
                );
              }),
            ),
        ],
      ),
    );
  }

  // Add navigation method similar to explore tab
  Future<void> _navigateToDestinationDetails(Map<String, dynamic> place) async {
    // Save current search state before navigating
    await _saveSearchState();

    if (!mounted) return;

    if (place['isCustomDining'] == true) {
      final routerState = AppRouter.of(context);
      final detailsScreen = DiningPlaceDetailsPage(place: place);
      routerState?.pushToCurrentTab(detailsScreen);
      return;
    }
    
    final routerState = AppRouter.of(context);
    final detailsScreen = DestinationDetailsScreen(
      place: place,
      userLocation: _userLocation,
    );
    // always push into the current tab stack
    routerState?.pushToCurrentTab(detailsScreen);
  }

  // Save search state to SharedPreferences
  Future<void> _saveSearchState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_search_query', _searchQuery);
      await prefs.setString('last_selected_category', _selectedCategory);
      await prefs.setBool('last_has_searched', _hasSearched);
      await prefs.setBool('search_was_cleared', false); // Mark as not cleared
      
      // Convert search results to JSON strings for storage
      if (_searchResults.isNotEmpty) {
        final List<String> resultStrings = _searchResults.map((result) {
          return '${result['name'] ?? ''}_${result['placeId'] ?? result['id'] ?? ''}';
        }).toList();
        await prefs.setStringList('last_search_results_keys', resultStrings);
      }
    } catch (e) {
      debugPrint('Error saving search state: $e');
    }
  }

  // Save cleared search state to SharedPreferences
  Future<void> _saveClearedSearchState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_search_query', '');
      await prefs.setString('last_selected_category', '');
      await prefs.setBool('last_has_searched', false);
      await prefs.setBool('search_was_cleared', true); // Mark as explicitly cleared
      await prefs.remove('last_search_results_keys');
    } catch (e) {
      debugPrint('Error saving cleared search state: $e');
    }
  }

  // Restore search state from SharedPreferences
  Future<void> _restoreSearchState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastQuery = prefs.getString('last_search_query') ?? '';
      final lastCategory = prefs.getString('last_selected_category') ?? '';
      final lastHasSearched = prefs.getBool('last_has_searched') ?? false;
      final wasCleared = prefs.getBool('search_was_cleared') ?? false;
      
      if (wasCleared) {
        // Restore the cleared state
        setState(() {
          _searchQuery = '';
          _selectedCategory = '';
          _hasSearched = false;
          _searchResults = [];
          _searchController.text = '';
          _showSearchHistory = false;
        });
        _loadInitialPlaces();
      } else if (lastQuery.isNotEmpty && lastHasSearched) {
        setState(() {
          _searchQuery = lastQuery;
          _selectedCategory = lastCategory;
          _hasSearched = lastHasSearched;
          _searchController.text = lastQuery;
        });
        
        // Re-trigger the search to restore results
        await _searchDestinations();
      }
    } catch (e) {
      debugPrint('Error restoring search state: $e');
    }
  }

  // Add method to clear search results when tab becomes inactive
  void clearSearchResults() {
    if (mounted) {
      setState(() {
        _searchResults = [];
        _searchQuery = '';
        _selectedCategory = '';
        _hasSearched = false;
        _isSearching = false;
        _showSearchHistory = false;
      });
      
      // Clear the search controller
      _searchController.clear();
      
      // Clear cached results
      _clearCache();
      
      // Save the cleared search state
      _saveClearedSearchState();
      
      // Remove focus from search field
      _searchFocusNode.unfocus();
    }
  }

  // AutomaticKeepAliveClientMixin implementation to preserve search state
  @override
  bool get wantKeepAlive => true;
} // End of SearchTabState

// New Typing Indicator Widget
class TypingIndicator extends StatefulWidget {
  final Color dotColor;
  final double dotSize;
  final Duration duration;

  const TypingIndicator({
    super.key,
    this.dotColor = Colors.grey,
    this.dotSize = 8.0,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  TypingIndicatorState createState() => TypingIndicatorState();
}

class TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation1;
  late Animation<double> _animation2;
  late Animation<double> _animation3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();

    final interval = widget.duration.inMilliseconds / 6; // Divide duration for staggered effect

    _animation1 = _createAnimation(0.0, interval * 2);
    _animation2 = _createAnimation(interval, interval * 3);
    _animation3 = _createAnimation(interval * 2, interval * 4);
  }

  Animation<double> _createAnimation(double beginMs, double endMs) {
    return TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50.0,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50.0,
      ),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(
        beginMs / widget.duration.inMilliseconds,
        endMs / widget.duration.inMilliseconds,
        curve: Curves.linear,
      ),
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildDot(Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Container(
          width: widget.dotSize,
          height: widget.dotSize,
          margin: EdgeInsets.symmetric(horizontal: widget.dotSize * 0.25),
          decoration: BoxDecoration(
            color: widget.dotColor,
            shape: BoxShape.circle,
          ),
          transform: Matrix4.translationValues(0, -animation.value * (widget.dotSize * 0.5), 0),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDot(_animation1),
        _buildDot(_animation2),
        _buildDot(_animation3),
      ],
    );
  }
}
