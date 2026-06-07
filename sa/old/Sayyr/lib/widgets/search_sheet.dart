import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/utils/theme_utils.dart';
import '../services/destination_service.dart';
import '../services/gemini_service.dart';
import '../utils/custom_dining_places.dart';
import '../theme/app_colors.dart';
import 'destination_card.dart';
import '../screens/home/destination_details.dart';
import '../screens/home/tabs/explore/dining_place_details_page.dart';
import 'dart:math';

class SearchSheet extends StatefulWidget {
  final LatLng? userLocation;
  final Function(Map<String, dynamic>)? onDestinationSelected;
  final bool dismissible;

  const SearchSheet({
    super.key,
    this.userLocation,
    this.onDestinationSelected,
    this.dismissible = true,
  });

  // Static method to show the search sheet
  static Future<void> show(
    BuildContext context, {
    LatLng? userLocation,
    Function(Map<String, dynamic>)? onDestinationSelected,
    bool dismissible = true,
  }) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Takes up the full screen
      isDismissible: dismissible,
      enableDrag: dismissible,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchSheet(
        userLocation: userLocation,
        onDestinationSelected: onDestinationSelected,
        dismissible: dismissible,
      ),
    );
  }

  @override
  State<SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<SearchSheet> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final DestinationService _destinationService = DestinationService();
  final FocusNode _searchFocusNode = FocusNode();
  final GeminiService _geminiService = GeminiService();
  
  String _searchQuery = '';
  bool _isSearching = false;
  
  // AI search toggle
  String _originalQuery = '';
  
  // Debounce timer
  Timer? _debounceTimer;

  // Animation controller for sheet animation
  late AnimationController _animationController;
  late Animation<double> _animation;

  // Map categories to API types

  List<Map<String, dynamic>> _searchResults = [];
  bool _hasSearched = false;

  // Add timeouts for API requests
  final Duration _apiTimeout = const Duration(seconds: 10);
  
  // Add cache for search results
  final Map<String, List<Map<String, dynamic>>> _resultsCache = {};
  final DateTime? _lastCacheUpdate = null;

  // Get current location to use for searches
  LatLng get _searchLocation => widget.userLocation ?? const LatLng(24.7136, 46.6753); // Default to Riyadh

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
    
    // Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    
    _animationController.forward();
    
    // Add the focus listener
    _searchFocusNode.addListener(_onFocusChange);
    
    // Auto focus the search field when sheet opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_searchFocusNode);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  // Add a method to handle focus changes
  void _onFocusChange() {
    setState(() {});
  }

  // Handle search input
  void _handleSearchInput(String query) {
    setState(() {
      _searchQuery = query;
    });

    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        _searchDestinations();
      }
    });
  }

  // Improved search functionality with suggestions
  Future<void> _searchDestinations() async {
    if (_searchQuery.isEmpty) {
      return;
    }

    setState(() {
      _isSearching = true;
      _hasSearched = true;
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

      final rawResults = await _destinationService.searchPlacesByQuery(
        location: _searchLocation,
        query: _searchQuery,
        radius: 5000,
      ).timeout(_apiTimeout, onTimeout: () {
        debugPrint('Raw query search request timed out for: $_searchQuery');
        return [];
      });

      if (rawResults.isNotEmpty) {
        final sortedRaw = _addDistanceAndSort(rawResults.take(10).toList());
        if (mounted) {
          setState(() {
            _searchResults = sortedRaw;
            _isSearching = false;
          });
        }
        return;
      }

      String? placeType;
      String? searchKeyword;

      // Use AI only as a fallback when the raw query returns no results
      try {
        final aiParamsString = await _geminiService.convertToKeywords(
          _searchQuery, 
          userLocation: widget.userLocation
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
      }

      List<Map<String, dynamic>> results = [];
      
      // If we have valid AI parameters, search using type and keyword parameters
      if (placeType != null && searchKeyword != null) {
        // Create cache key specifically for this AI-powered search
        final String cacheKey = 'ai_search_${placeType}_${searchKeyword}_${_searchLocation.latitude.toStringAsFixed(4)}_${_searchLocation.longitude.toStringAsFixed(4)}';
        
        if (_resultsCache.containsKey(cacheKey) &&
            _lastCacheUpdate != null &&
            DateTime.now().difference(_lastCacheUpdate) < const Duration(minutes: 5)) {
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
        }
      } else {
        // no AI params: fall back to type-based search
        await _trySearchByType(_originalQuery);
        return;
      }

      // Sort results by distance to user's location if possible
      results = _addDistanceAndSort(results);

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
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
  
  // Try searching by inferring the type from the query
  Future<void> _trySearchByType(String query) async {
    try {
      String inferredType = '';
      
      // Try to infer a place type from the query
      if (query.toLowerCase().contains('restaurant') || query.toLowerCase().contains('food') || 
          query.contains('مطعم') || query.contains('طعام')) {
        inferredType = 'restaurant';
      } else if (query.toLowerCase().contains('cafe') || query.toLowerCase().contains('coffee') || 
                query.contains('مقهى') || query.contains('قهوة')) {
        inferredType = 'cafe';
      } else if (query.toLowerCase().contains('park') || query.toLowerCase().contains('garden') || 
                query.contains('متنزه') || query.contains('حديقة')) {
        inferredType = 'park';
      } else if (query.toLowerCase().contains('mall') || query.toLowerCase().contains('shopping') || 
                query.contains('تسوق') || query.contains('مول')) {
        inferredType = 'shopping_mall';
      }
      
      if (inferredType.isNotEmpty) {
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
        }
      }
    } catch (e) {
      debugPrint('Error in typed search fallback: $e');
    }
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
    if (widget.userLocation == null || places.isEmpty) {
      return places;
    }
    
    // Create a new list to avoid modifying the original
    final placesWithDistance = places.map((place) {
      // Create a new map with all existing properties
      final newPlace = Map<String, dynamic>.from(place);
      
      // Calculate distance if place has coordinates
      if (place.containsKey('latLng') && place['latLng'] is LatLng) {
        final distance = _calculateDistance(widget.userLocation!, place['latLng']);
        newPlace['distance'] = distance;
      } else if (place.containsKey('latitude') && place.containsKey('longitude') && 
                 place['latitude'] != null && place['longitude'] != null) {
        final placeLocation = LatLng(place['latitude'], place['longitude']);
        final distance = _calculateDistance(widget.userLocation!, placeLocation);
        newPlace['distance'] = distance;
        if (newPlace['latLng'] == null) {
          newPlace['latLng'] = placeLocation;
        }
      }
      
      return newPlace;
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
        double scoreA = distanceA < 2000 ? (ratingA * 500) - distanceA : 5000 - distanceA + (ratingA * 100);
        double scoreB = distanceB < 2000 ? (ratingB * 500) - distanceB : 5000 - distanceB + (ratingB * 100);
        
        return scoreB.compareTo(scoreA);
      });
    }
    
    return placesWithDistance;
  }

  // Build the search bar with a clean design
  Widget _buildSearchBar() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: ThemeUtils.getCardColor(context),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: _searchFocusNode.hasFocus ? AppColors.primaryColor : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: ThemeUtils.getCardShadowColor(context),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Row(
          children: [
            // Search TextField
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                textDirection: _getTextDirection(_searchQuery),
                decoration: InputDecoration(
                  hintText: l10n.searchForDestinations,
                  hintStyle: TextStyle(color: ThemeUtils.getSecondaryTextColor(context), fontFamily: 'ThmanyahSans'),
                  suffixIcon: Icon(Icons.search, color: AppColors.primaryColor),
                  prefixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: ThemeUtils.getSecondaryTextColor(context)),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _hasSearched = false;
                          });
                        },
                      )
                    : null,
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
                onChanged: _handleSearchInput,
                onSubmitted: (_) => _searchDestinations(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextDirection _getTextDirection(String text) {
    final trimmed = text.trimLeft();
    if (trimmed.isEmpty) return TextDirection.ltr;
    final first = trimmed.runes.first;
    if (first >= 0x0600 && first <= 0x06FF) return TextDirection.rtl;
    return TextDirection.ltr;
  }

  // Build quick search chips for common queries
  Widget _buildQuickSearchChips() {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildQuickSearchChip(l10n.nearbyRestaurants, 'restaurant', Icons.restaurant),
          _buildQuickSearchChip(l10n.nearbyCafes, 'cafe', Icons.coffee),
          _buildQuickSearchChip(l10n.parks, 'park', Icons.park),
          _buildQuickSearchChip(l10n.shoppingMall, 'shopping_mall', Icons.shopping_bag),
          _buildQuickSearchChip(l10n.touristAttractions, 'tourist_attraction', Icons.tour),
        ],
      ),
    );
  }

  // Quick search chip widget
  Widget _buildQuickSearchChip(String label, String type, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: AppColors.primaryColor),
        label: Text(label),
        backgroundColor: ThemeUtils.getCardColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: ThemeUtils.getBorderColor(context)),
        ),
        onPressed: () {
          setState(() {
            _searchQuery = label;
            _searchController.text = label;
          });
          _searchDestinations();
        },
      ),
    );
  }

  // Handle destination selection
  void _handleDestinationSelected(Map<String, dynamic> place) {
    if (place['isCustomDining'] == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DiningPlaceDetailsPage(place: place),
        ),
      );
      return;
    }

    if (widget.onDestinationSelected != null) {
      widget.onDestinationSelected!(place);
      Navigator.pop(context);
    } else {
      // Default behavior - navigate to details screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DestinationDetailsScreen(
            place: place,
            userLocation: widget.userLocation,
          ),
        ),
      );
    }
  }

  // Build no results state
  Widget _buildNoResultsState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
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
              color: ThemeUtils.getBorderColor(context),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.noResults,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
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
          TextButton.icon(
            onPressed: () {
              _searchController.clear();
              FocusScope.of(context).requestFocus(_searchFocusNode);
              setState(() {
                _hasSearched = false;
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
    );
  }

  // Build loading skeleton grid
  Widget _buildSkeletonGrid() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 4, // Show 4 skeleton items
      itemBuilder: (context, index) {
        return _buildSkeletonCard();
      },
    );
  }

  // Build skeleton card
  Widget _buildSkeletonCard() {
    return Container(
      decoration: BoxDecoration(
        color: ThemeUtils.getCardColor(context),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: ThemeUtils.getCardShadowColor(context),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            child: Container(
              height: 120,
              width: double.infinity,
              color: ThemeUtils.getPlaceholderColor(context),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: double.infinity,
                    color: ThemeUtils.getPlaceholderColor(context),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        height: 12,
                        width: 12,
                        color: ThemeUtils.getPlaceholderColor(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 12,
                          color: ThemeUtils.getPlaceholderColor(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        height: 20,
                        width: 60,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColor(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        height: 20,
                        width: 40,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColor(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return FractionallySizedBox(
          heightFactor: 0.9 * _animation.value, // 90% of screen height
          child: Container(
            decoration: BoxDecoration(
              color: ThemeUtils.getBottomSheetColor(context),
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              boxShadow: [
                BoxShadow(
                  color: ThemeUtils.getCardShadowColor(context),
                  blurRadius: 10,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Column(
        children: [
          // Drag handle at the top
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: ThemeUtils.getDividerColor(context),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          // Search title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.search,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'ThmanyahSans',
                  ),
                ),
                if (widget.dismissible)
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
              ],
            ),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: _buildSearchBar(),
          ),
          // Quick search chips
          if (!_isSearching && !_hasSearched)
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 8),
              child: _buildQuickSearchChips(),
            ),
          // Expanded area for content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _isSearching
                    ? _buildSkeletonGrid()
                    : _hasSearched && _searchResults.isEmpty
                        ? _buildNoResultsState()
                        : _hasSearched
                            ? GridView.builder(
                                padding: const EdgeInsets.only(top: 16, bottom: 24),
                                physics: const BouncingScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.75,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: _searchResults.length,
                                itemBuilder: (context, index) {
                                  return DestinationCard(
                                    place: _searchResults[index],
                                    userLocation: widget.userLocation,
                                    onTap: _handleDestinationSelected,
                                  );
                                },
                              )
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.travel_explore,
                                      size: 80,
                                      color: AppColors.primaryColor.withAlpha((0.4 * 255).round()),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      l10n.smartSearch,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).textTheme.titleLarge?.color,
                                        fontFamily: 'ThmanyahSans',
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      l10n.smartSearchDescription,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: ThemeUtils.getSecondaryTextColor(context),
                                        fontFamily: 'ThmanyahSans',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
            ),
          ),
        ],
      ),
    );
  }
}
