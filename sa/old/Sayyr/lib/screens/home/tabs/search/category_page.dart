import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/theme_utils.dart';
import '../../../../services/destination_service.dart';
import '../../../../widgets/destination_card.dart';
import '../../../../widgets/secondary_app_bar.dart';
import '../../../../widgets/search_bar.dart';
import '../../destination_details.dart';
import '../../../../app/router.dart';
import 'dart:math';

class CategoryPage extends StatefulWidget {
  final Map<String, dynamic> category;
  final LatLng? userLocation;

  const CategoryPage({
    super.key,
    required this.category,
    required this.userLocation,
  });

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final DestinationService _destinationService = DestinationService();
  
  // Sort option constants
  static const String sortByDistance = 'distance';
  static const String sortByRating = 'rating';
  static const String sortByNewest = 'newest';
  
  List<Map<String, dynamic>> _places = [];
  bool _isLoading = true;
  String _selectedFilter = '';
  String _sortOption = sortByDistance; // Default sort option
  
  // Get filter options for each category based on localization
  List<String> _getCategoryFilters(BuildContext context, String categoryKey) {
    final l10n = AppLocalizations.of(context)!;
    
    switch (categoryKey) {
      case 'restaurants':
        return [l10n.all, l10n.filterArabic, l10n.filterItalian, l10n.filterAsian, l10n.filterAmerican, l10n.filterDesserts];
      case 'cafes':
        return [l10n.all, l10n.filterSpecialtyCoffee, l10n.filterPopularCafes, l10n.filterQuietCafes, l10n.filterWorkCafes];
      case 'parks':
        return [l10n.all, l10n.filterPublicGardens, l10n.filterPlaygrounds, l10n.filterPicnicAreas, l10n.filterNaturalGardens];
      case 'shopping':
        return [l10n.all, l10n.filterMalls, l10n.filterTraditionalMarkets, l10n.filterSpecialtyStores, l10n.filterOutlets];
      case 'tourist_attractions':
        return [l10n.all, l10n.filterHistorical, l10n.filterCultural, l10n.filterNatural, l10n.filterRecreational];
      case 'entertainment':
        return [l10n.all, l10n.filterGames, l10n.filterCinema, l10n.filterBowling, l10n.filterKarting, l10n.filterTrampoline];
      case 'health_beauty':
        return [l10n.all, l10n.filterSalons, l10n.filterBeautyCenters, l10n.filterMassage, l10n.filterGyms];
      case 'services':
        return [l10n.all, l10n.filterBanks, l10n.filterATMs, l10n.filterHospitals, l10n.filterPharmacies, l10n.filterPostOffices];
      default:
        return [l10n.all];
    }
  }

  // Default location for Riyadh center (fallback)
  final LatLng _defaultLocation = const LatLng(24.7136, 46.6753);

  // Get current location for searches
  LatLng get _searchLocation => widget.userLocation ?? _defaultLocation;

  late TextEditingController _categorySearchController;
  late FocusNode _categorySearchFocusNode;
  String _categorySearchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCategoryPlaces();
    _categorySearchController = TextEditingController();
    _categorySearchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _categorySearchController.dispose();
    _categorySearchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadCategoryPlaces() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String apiType = _getApiTypeForCategory(widget.category['key'] ?? '');
      List<Map<String, dynamic>> results = [];

      if (apiType.isNotEmpty) {
        switch (apiType) {
          case 'restaurant':
            results = await _destinationService.getNearbyDestinations(
              location: _searchLocation,
              type: 'restaurant',
              radius: 10000, // Increased radius for category pages
            );
            break;
          case 'cafe':
            results = await _destinationService.getNearbyDestinations(
              location: _searchLocation,
              type: 'cafe',
              radius: 10000,
            );
            break;
          case 'tourist_attraction':
            results = await _destinationService.getTopRatedDestinations(_searchLocation);
            break;
          default:
            results = await _destinationService.getNearbyDestinations(
              location: _searchLocation,
              type: apiType,
              radius: 10000,
            );
        }

        // Add distance information and sort
        results = _addDistanceAndSort(results);
        
        // Apply selected sorting
        results = _applySorting(results);
      }

      if (mounted) {
        setState(() {
          _places = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading category places: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getApiTypeForCategory(String categoryKey) {
    final Map<String, String> categoryToApiType = {
      'restaurants': 'restaurant',
      'cafes': 'cafe',
      'parks': 'park',
      'shopping': 'shopping_mall',
      'tourist_attractions': 'tourist_attraction',
      'entertainment': 'amusement_park',
      'health_beauty': 'spa',
      'services': 'bank',
    };
    return categoryToApiType[categoryKey] ?? '';
  }

  // Calculate distance between two points
  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371000; // Earth's radius in meters
    
    final double lat1 = point1.latitude * (pi / 180);
    final double lon1 = point1.longitude * (pi / 180);
    final double lat2 = point2.latitude * (pi / 180);
    final double lon2 = point2.longitude * (pi / 180);
    
    final double dLat = lat2 - lat1;
    final double dLon = lon2 - lon1;
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final double distance = earthRadius * c;
    
    return distance;
  }

  // Add distance information to places and sort by proximity
  List<Map<String, dynamic>> _addDistanceAndSort(List<Map<String, dynamic>> places) {
    if (widget.userLocation == null || places.isEmpty) {
      return places;
    }
    
    final placesWithDistance = places.map((place) {
      final newPlace = Map<String, dynamic>.from(place);
      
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
    
    // Sort by a combination of distance and rating
    placesWithDistance.sort((a, b) {
      double distanceA = a.containsKey('distance') ? a['distance'] : double.maxFinite;
      double distanceB = b.containsKey('distance') ? b['distance'] : double.maxFinite;
      
      double ratingA = a['rating'] ?? 0.0;
      double ratingB = b['rating'] ?? 0.0;
      
      // Create a score that balances distance and rating
      double scoreA = distanceA < 2000 ? (ratingA * 500) - distanceA : 5000 - distanceA + (ratingA * 100);
      double scoreB = distanceB < 2000 ? (ratingB * 500) - distanceB : 5000 - distanceB + (ratingB * 100);
      
      return scoreB.compareTo(scoreA);
    });
    
    return placesWithDistance;
  }

  Future<void> _navigateToDestinationDetails(Map<String, dynamic> place) async {
    if (!mounted) return;
    
    final routerState = AppRouter.of(context);
    final detailsScreen = DestinationDetailsScreen(
      place: place,
      userLocation: widget.userLocation,
    );
    routerState?.pushToCurrentTab(detailsScreen);
  }

  Widget _buildFilterChips() {
    final l10n = AppLocalizations.of(context)!;
    final categoryKey = widget.category['key'] ?? '';
    final filters = _getCategoryFilters(context, categoryKey);
    
    // Map sort options to their localized labels
    final sortOptions = {
      sortByDistance: l10n.sortByDistance,
      sortByRating: l10n.sortByRating,
      sortByNewest: l10n.sortByNewest,
    };
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ThemeUtils.getCardColor(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ThemeUtils.getCardShadowColor(context),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Single header for both filter and sort
          Row(
            children: [
              Icon(
                Icons.tune,
                size: 20,
                color: AppColors.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.sortAndFilter,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ThmanyahSans',
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
            
          // Filter chips row
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              itemCount: filters.length,
              itemBuilder: (context, index) {
                final filter = filters[index];
                final isSelected = _selectedFilter == filter;
                
                return Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 6, 
                    right: index == filters.length - 1 ? 0 : 6
                  ),
                  child: Material(
                    elevation: isSelected ? 4 : 0,
                    shadowColor: AppColors.primaryColor.withAlpha((0.3 * 255).round()),
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isSelected 
                          ? LinearGradient(
                              colors: [
                                AppColors.primaryColor,
                                AppColors.primaryColor.withAlpha((0.8 * 255).round()),
                              ],
                            )
                          : null,
                        color: isSelected ? null : ThemeUtils.getCardColor(context),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isSelected 
                            ? AppColors.primaryColor 
                            : ThemeUtils.getBorderColor(context),
                          width: isSelected ? 0 : 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            // If the filter is already selected, deselect it (set to "All")
                            // Otherwise, select the new filter
                            _selectedFilter = isSelected ? l10n.all : filter;
                          });
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected) ...[
                                Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                filter,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                                  fontFamily: 'ThmanyahSans',
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Sort chips row
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              itemCount: sortOptions.length,
              itemBuilder: (context, index) {
                final sortKey = sortOptions.keys.elementAt(index);
                final sortLabel = sortOptions[sortKey]!;
                final isSelected = _sortOption == sortKey;
                
                return Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 6,
                    right: index == sortOptions.length - 1 ? 0 : 6
                  ),
                  child: Material(
                    elevation: isSelected ? 4 : 0,
                    shadowColor: Colors.orange.withAlpha((0.3 * 255).round()),
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isSelected 
                          ? LinearGradient(
                              colors: [
                                Colors.orange,
                                Colors.orange.withAlpha((0.8 * 255).round()),
                              ],
                            )
                          : null,
                        color: isSelected ? null : ThemeUtils.getCardColor(context),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isSelected 
                            ? Colors.orange 
                            : ThemeUtils.getBorderColor(context),
                          width: isSelected ? 0 : 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _sortOption = sortKey;
                            _places = _applySorting(_places);
                          });
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sort,
                                size: 16,
                                color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                sortLabel,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                                  fontFamily: 'ThmanyahSans',
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Show filter bottom sheet
  void _showFilterBottomSheet() {
    final l10n = AppLocalizations.of(context)!;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: ThemeUtils.getBottomSheetColor(context),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ThemeUtils.getDividerColor(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Title
            Text(
              l10n.filterOptions,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'ThmanyahSans',
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 20),
            
            // Sort options
            Text(
              l10n.sortByLabel,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'ThmanyahSans',
                color: Theme.of(context).textTheme.titleMedium?.color,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                {
                  'key': sortByDistance,
                  'label': AppLocalizations.of(context)!.sortByDistance
                },
                {
                  'key': sortByRating,
                  'label': AppLocalizations.of(context)!.sortByRating
                },
                {
                  'key': sortByNewest,
                  'label': AppLocalizations.of(context)!.sortByNewest
                },
              ].map((sortOption) {
                final sortKey = sortOption['key'] as String;
                final sortLabel = sortOption['label'] as String;
                final isSelected = _sortOption == sortKey;
                return FilterChip(
                  label: Text(
                    sortLabel,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.primaryColor,
                      fontFamily: 'ThmanyahSans',
                      fontSize: 13,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _sortOption = sortKey;
                      _places = _applySorting(_places);
                    });
                    Navigator.pop(context);
                  },
                  selectedColor: AppColors.primaryColor,
                  backgroundColor: ThemeUtils.getCardColor(context),
                  side: BorderSide(color: AppColors.primaryColor, width: 1),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            
            const SizedBox(height: 20),
            
            // Filter by subtype
            Text(
              l10n.filterByType,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'ThmanyahSans',
                color: Theme.of(context).textTheme.titleMedium?.color,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _getCategoryFilters(context, widget.category['key'] ?? '').map((filter) {
                final isSelected = _selectedFilter == filter;
                return FilterChip(
                  label: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.primaryColor,
                      fontFamily: 'ThmanyahSans',
                      fontSize: 13,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      // If the filter is already selected, deselect it (set to "All")
                      // Otherwise, select the new filter
                      _selectedFilter = isSelected ? l10n.all : filter;
                    });
                    Navigator.pop(context);
                  },
                  selectedColor: AppColors.primaryColor,
                  backgroundColor: ThemeUtils.getCardColor(context),
                  side: BorderSide(color: AppColors.primaryColor, width: 1),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Apply sorting to places list
  List<Map<String, dynamic>> _applySorting(List<Map<String, dynamic>> places) {
    switch (_sortOption) {
      case sortByRating:
        places.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
        break;
      case sortByNewest:
        // For newest, we could use creation date if available, for now just random
        places.shuffle();
        break;
      case sortByDistance:
      default:
        // Distance sorting is already applied in _addDistanceAndSort
        break;
    }
    return places;
  }

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Darken gradient colors in dark mode
    List<Color> gradientColors = (widget.category['gradient'] as List<Color>).map((color) {
      if (isDark) {
        // Reduce brightness and saturation for dark mode
        final hslColor = HSLColor.fromColor(color);
        return hslColor.withLightness((hslColor.lightness * 0.4).clamp(0.0, 1.0))
                      .withSaturation((hslColor.saturation * 0.7).clamp(0.0, 1.0))
                      .toColor();
      }
      return color;
    }).toList();
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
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
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? Colors.white : Colors.white).withAlpha((isDark ? 3 : (0.05 * 255).round())),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha((0.2 * 255).round()),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        widget.category['icon'],
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.category['title'],
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'ThmanyahSans',
                            ),
                          ),
                          Text(
                            widget.category['subtitle'],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withAlpha((0.9 * 255).round()),
                              fontFamily: 'ThmanyahSans',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha((0.2 * 255).round()),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.placesFound(_filteredPlaces.length),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withAlpha((0.9 * 255).round()),
                          fontFamily: 'ThmanyahSans',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (widget.userLocation != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 12,
                              color: Colors.white.withAlpha((0.9 * 255).round()),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.nearYou,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withAlpha((0.9 * 255).round()),
                                fontFamily: 'ThmanyahSans',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingGrid() {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => Container(
          decoration: BoxDecoration(
            color: ThemeUtils.getPlaceholderColor(context),
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        childCount: 6,
      ),
    );
  }

  // Get filtered places based on search query and selected filter
  List<Map<String, dynamic>> get _filteredPlaces {
    List<Map<String, dynamic>> filtered = _places;
    
    // Apply search filter
    if (_categorySearchQuery.isNotEmpty) {
      filtered = filtered.where((place) {
        final name = place['name']?.toString().toLowerCase() ?? '';
        final query = _categorySearchQuery.toLowerCase();
        return name.contains(query);
      }).toList();
    }
    
    // Apply category filter
    final l10n = AppLocalizations.of(context)!;
    if (_selectedFilter != l10n.all && _selectedFilter.isNotEmpty) {
      filtered = filtered.where((place) {
        return _placeMatchesFilter(place, _selectedFilter);
      }).toList();
    }
    
    return filtered;
  }

  // Check if a place matches the selected filter
  bool _placeMatchesFilter(Map<String, dynamic> place, String filter) {
    final placeName = place['name']?.toString().toLowerCase() ?? '';
    final placeTypes = place['types'] as List<dynamic>? ?? [];
    final placeTypesString = placeTypes.map((type) => type.toString().toLowerCase()).join(' ');
    
    // Get the category key for context
    final categoryKey = widget.category['key'] ?? '';
    
    switch (categoryKey) {
      case 'restaurants':
        return _filterRestaurant(placeName, placeTypesString, filter);
      case 'cafes':
        return _filterCafe(placeName, placeTypesString, filter);
      case 'parks':
        return _filterPark(placeName, placeTypesString, filter);
      case 'shopping':
        return _filterShopping(placeName, placeTypesString, filter);
      case 'tourist_attractions':
        return _filterTourism(placeName, placeTypesString, filter);
      case 'entertainment':
        return _filterEntertainment(placeName, placeTypesString, filter);
      case 'health_beauty':
        return _filterHealthBeauty(placeName, placeTypesString, filter);
      case 'services':
        return _filterServices(placeName, placeTypesString, filter);
      default:
        return true;
    }
  }

  // Restaurant filtering logic
  bool _filterRestaurant(String name, String types, String filter) {
    final l10n = AppLocalizations.of(context)!;
    
    if (filter == l10n.filterArabic) {
      return name.contains('شاورما') || name.contains('كباب') || name.contains('فلافل') || 
             name.contains('منسف') || name.contains('عربي') || name.contains('شرقي') ||
             name.contains('مندي') || name.contains('مظبي') || name.contains('كبسة') ||
             types.contains('middle_eastern') || types.contains('arabic');
    } else if (filter == l10n.filterItalian) {
      return name.contains('بيتزا') || name.contains('باستا') || name.contains('إيطالي') ||
             types.contains('italian') || types.contains('pizza');
    } else if (filter == l10n.filterAsian) {
      return name.contains('صيني') || name.contains('ياباني') || name.contains('تايلاندي') ||
             name.contains('آسيوي') || name.contains('سوشي') || name.contains('رامن') ||
             types.contains('chinese') || types.contains('japanese') || 
             types.contains('thai') || types.contains('asian');
    } else if (filter == l10n.filterAmerican) {
      return name.contains('برجر') || name.contains('أمريكي') || name.contains('ستيك') ||
             name.contains('بارب') || types.contains('american') || 
             types.contains('burger') || types.contains('barbecue');
    } else if (filter == l10n.filterDesserts) {
      return name.contains('حلويات') || name.contains('كيك') || name.contains('آيس كريم') ||
             name.contains('دونتس') || name.contains('شوكولاتة') ||
             types.contains('dessert') || types.contains('ice_cream') || 
             types.contains('bakery') || types.contains('candy');
    }
    return true;
  }

  // Cafe filtering logic  
  bool _filterCafe(String name, String types, String filter) {
    final l10n = AppLocalizations.of(context)!;
    
    if (filter == l10n.filterSpecialtyCoffee) {
      return name.contains('سبشالتي') || name.contains('مختصة') || name.contains('specialty') ||
             name.contains('third wave') || name.contains('single origin') ||
             types.contains('specialty_coffee');
    } else if (filter == l10n.filterPopularCafes) {
      return name.contains('شعبي') || name.contains('بلدي') || name.contains('تراثي') ||
             name.contains('عربي') || name.contains('traditional');
    } else if (filter == l10n.filterQuietCafes) {
      return name.contains('هادئ') || name.contains('quiet') || name.contains('peaceful') ||
             name.contains('library') || name.contains('study');
    } else if (filter == l10n.filterWorkCafes) {
      return name.contains('عمل') || name.contains('work') || name.contains('coworking') ||
             name.contains('wifi') || name.contains('laptop') || name.contains('business');
    }
    return true;
  }

  // Park filtering logic
  bool _filterPark(String name, String types, String filter) {
    final l10n = AppLocalizations.of(context)!;
    
    if (filter == l10n.filterPublicGardens) {
      return types.contains('park') && !name.contains('أطفال') && !name.contains('ملعب');
    } else if (filter == l10n.filterPlaygrounds) {
      return name.contains('أطفال') || name.contains('ملعب') || name.contains('children') ||
             types.contains('playground');
    } else if (filter == l10n.filterPicnicAreas) {
      return name.contains('تنزه') || name.contains('picnic') || name.contains('recreation') ||
             types.contains('recreation_area');
    } else if (filter == l10n.filterNaturalGardens) {
      return name.contains('طبيعية') || name.contains('محمية') || name.contains('natural') ||
             types.contains('natural_feature') || types.contains('nature_reserve');
    }
    return true;
  }

  // Shopping filtering logic
  bool _filterShopping(String name, String types, String filter) {
    final l10n = AppLocalizations.of(context)!;
    
    if (filter == l10n.filterMalls) {
      return types.contains('shopping_mall') || name.contains('مول') || name.contains('mall');
    } else if (filter == l10n.filterTraditionalMarkets) {
      return name.contains('سوق') || name.contains('market') || name.contains('bazaar') ||
             name.contains('شعبي') || types.contains('market');
    } else if (filter == l10n.filterSpecialtyStores) {
      return types.contains('store') || types.contains('clothing_store') || 
             types.contains('electronics_store') || types.contains('specialty_store');
    } else if (filter == l10n.filterOutlets) {
      return name.contains('outlet') || name.contains('منفذ') || name.contains('تخفيضات') ||
             types.contains('outlet_store');
    }
    return true;
  }

  // Tourism filtering logic
  bool _filterTourism(String name, String types, String filter) {
    final l10n = AppLocalizations.of(context)!;
    
    if (filter == l10n.filterHistorical) {
      return name.contains('تاريخي') || name.contains('أثري') || name.contains('قديم') ||
             name.contains('heritage') || types.contains('historical') ||
             types.contains('heritage_site');
    } else if (filter == l10n.filterCultural) {
      return name.contains('ثقافي') || name.contains('متحف') || name.contains('معرض') ||
             name.contains('cultural') || types.contains('museum') || 
             types.contains('art_gallery');
    } else if (filter == l10n.filterNatural) {
      return name.contains('طبيعي') || name.contains('جبل') || name.contains('وادي') ||
             name.contains('natural') || types.contains('natural_feature');
    } else if (filter == l10n.filterRecreational) {
      return name.contains('ترفيهي') || name.contains('ملاهي') || name.contains('entertainment') ||
             types.contains('amusement_park') || types.contains('entertainment');
    }
    return true;
  }

  // Entertainment filtering logic
  bool _filterEntertainment(String name, String types, String filter) {
    final l10n = AppLocalizations.of(context)!;
    
    if (filter == l10n.filterGames) {
      return name.contains('ألعاب') || name.contains('games') || name.contains('arcade') ||
             types.contains('amusement_center') || types.contains('arcade');
    } else if (filter == l10n.filterCinema) {
      return name.contains('سينما') || name.contains('cinema') || name.contains('movie') ||
             types.contains('movie_theater');
    } else if (filter == l10n.filterBowling) {
      return name.contains('بولينغ') || name.contains('bowling') ||
             types.contains('bowling_alley');
    } else if (filter == l10n.filterKarting) {
      return name.contains('كارتينغ') || name.contains('karting') || name.contains('racing') ||
             types.contains('go_kart');
    } else if (filter == l10n.filterTrampoline) {
      return name.contains('ترامبولين') || name.contains('trampoline') ||
             types.contains('trampoline_park');
    }
    return true;
  }

  // Health & Beauty filtering logic
  bool _filterHealthBeauty(String name, String types, String filter) {
    final l10n = AppLocalizations.of(context)!;
    
    if (filter == l10n.filterSalons) {
      return name.contains('صالون') || name.contains('salon') || name.contains('hair') ||
             types.contains('hair_care') || types.contains('beauty_salon');
    } else if (filter == l10n.filterBeautyCenters) {
      return name.contains('تجميل') || name.contains('beauty') || name.contains('spa') ||
             types.contains('beauty_salon') || types.contains('spa');
    } else if (filter == l10n.filterMassage) {
      return name.contains('مساج') || name.contains('massage') || name.contains('علاج') ||
             types.contains('spa') || types.contains('massage');
    } else if (filter == l10n.filterGyms) {
      return name.contains('نادي') || name.contains('رياضي') || name.contains('gym') ||
             name.contains('fitness') || types.contains('gym') || 
             types.contains('fitness_center');
    }
    return true;
  }

  // Services filtering logic
  bool _filterServices(String name, String types, String filter) {
    final l10n = AppLocalizations.of(context)!;
    
    if (filter == l10n.filterBanks) {
      return name.contains('بنك') || name.contains('bank') || name.contains('مصرف') ||
             types.contains('bank') || types.contains('finance');
    } else if (filter == l10n.filterATMs) {
      return name.contains('صراف') || name.contains('atm') || name.contains('نقد') ||
             types.contains('atm');
    } else if (filter == l10n.filterHospitals) {
      return name.contains('مستشفى') || name.contains('hospital') || name.contains('طبي') ||
             types.contains('hospital') || types.contains('medical');
    } else if (filter == l10n.filterPharmacies) {
      return name.contains('صيدلية') || name.contains('pharmacy') || name.contains('دواء') ||
             types.contains('pharmacy');
    } else if (filter == l10n.filterPostOffices) {
      return name.contains('بريد') || name.contains('post') || name.contains('mail') ||
             types.contains('post_office');
    }
    return true;
  }

  Widget _buildPlacesGrid() {
    final l10n = AppLocalizations.of(context)!;
    final filteredPlaces = _filteredPlaces;
    
    if (filteredPlaces.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _categorySearchQuery.isNotEmpty ? Icons.search_off : widget.category['icon'],
                size: 64,
                color: ThemeUtils.getSecondaryTextColor(context),
              ),
              const SizedBox(height: 16),
              Text(
                _categorySearchQuery.isNotEmpty 
                  ? l10n.noResultsFor(_categorySearchQuery)
                  : l10n.noPlacesInCategory,
                style: TextStyle(
                  fontSize: 18,
                  color: ThemeUtils.getSecondaryTextColor(context),
                  fontFamily: 'ThmanyahSans',
                ),
              ),
              Text(
                _categorySearchQuery.isNotEmpty
                  ? l10n.tryOtherKeywords
                  : l10n.tryOtherArea,
                style: TextStyle(
                  fontSize: 14,
                  color: ThemeUtils.getSecondaryTextColor(context),
                  fontFamily: 'ThmanyahSans',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final place = filteredPlaces[index];
          return DestinationCard(
            place: place,
            userLocation: widget.userLocation,
            onTap: _navigateToDestinationDetails,
          );
        },
        childCount: filteredPlaces.length,
      ),
    );
  }

  Widget _buildCategorySearchBar() {
    final l10n = AppLocalizations.of(context)!;
    
    return CustomSearchBar(
      controller: _categorySearchController,
      focusNode: _categorySearchFocusNode,
      searchQuery: _categorySearchQuery,
      showSearchHistory: false,
      isSearching: false,
      hasSearched: _categorySearchQuery.isNotEmpty,
      hintText: l10n.searchInCategory(widget.category['title']),
      onClear: () {
        setState(() {
          _categorySearchController.clear();
          _categorySearchQuery = '';
        });
      },
      onChanged: (value) {
        setState(() {
          _categorySearchQuery = value;
        });
      },
      onSubmitted: (value) {
        setState(() {
          _categorySearchQuery = value;
        });
      },
    );
  }

  // Debug function to test filtering (can be removed in production)

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _loadCategoryPlaces,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            // Secondary App Bar
            SecondaryAppBar(
              title: widget.category['title'],
              backgroundColor: AppColors.primaryColor,
              actions: [
                SecondaryAppBarAction(
                  icon: Icons.tune,
                  tooltip: l10n.filterOptionsTooltip,
                  onPressed: () {
                    _showFilterBottomSheet();
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),

            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _buildHeader(),
              ),
            ),

            // Filter chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _buildFilterChips(),
              ),
            ),

            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _buildCategorySearchBar(),
              ),
            ),

            // Results
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: _isLoading ? _buildLoadingGrid() : _buildPlacesGrid(),
            ),

            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 120),
            ),
          ],
        ),
      ),
    );
  }
}
