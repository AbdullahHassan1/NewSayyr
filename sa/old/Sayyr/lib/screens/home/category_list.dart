import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/services/recommendations_service.dart';
import 'package:sayyr/widgets/destination_card.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:sayyr/screens/home/destination_details.dart';
import 'package:sayyr/app/router.dart';
import 'package:logger/logger.dart';
import 'package:shimmer/shimmer.dart';

class CategoryListScreen extends StatefulWidget {
  final String categoryTitle;
  final String categoryType; // 'restaurants', 'coffee_shops', or 'selections'
  final LatLng? userLocation;
  final List<Map<String, dynamic>>? initialData; // Optional: pass existing data

  const CategoryListScreen({
    super.key,
    required this.categoryTitle,
    required this.categoryType,
    this.userLocation,
    this.initialData,
  });

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  final RecommendationsService _recommendationsService = RecommendationsService();
  final Logger _logger = Logger();
  
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = false;
  
  // Define the same Place IDs for Sayyr's Selections as in explore_tab.dart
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

  @override
  void initState() {
    super.initState();
    
    // Use initial data if provided, otherwise fetch data
    if (widget.initialData != null && widget.initialData!.isNotEmpty) {
      _items = List.from(widget.initialData!);
    } else {
      _fetchData();
    }
  }

  Future<void> _fetchData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      List<Map<String, dynamic>> data = [];
      
      switch (widget.categoryType) {
        case 'restaurants':
          if (widget.userLocation != null) {
            data = await _recommendationsService.getNearbyRestaurants(widget.userLocation!);
          }
          break;
        case 'coffee_shops':
          if (widget.userLocation != null) {
            data = await _recommendationsService.getNearbyCoffeeShops(widget.userLocation!);
          }
          break;
        case 'selections':
          // Fetch Sayyr's Selections
          final futures = _selectionPlaceIds.map((placeId) async {
            try {
              final details = await _recommendationsService.getDestinationDetails(placeId);
              if (details.containsKey('id') && !details.containsKey('error')) {
                if (widget.userLocation != null) details['userLocation'] = widget.userLocation;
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
          data = results.whereType<Map<String, dynamic>>().toList();
          break;
      }

      if (mounted) {
        setState(() {
          _items = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      _logger.e('Error fetching ${widget.categoryType} data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleRefresh() async {
    await _fetchData();
  }

  Future<void> _navigateToDestinationDetails(Map<String, dynamic> place) async {
    // Access the AppRouter state
    final navigationState = context.findAncestorStateOfType<AppRouterState>();
    if (navigationState != null) {
      // Create the details screen
      final detailsScreen = DestinationDetailsScreen(
        place: place,
        userLocation: widget.userLocation,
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
            userLocation: widget.userLocation,
          ),
        ),
      );
    }
  }

  Widget _buildLoadingGrid() {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 120), // Added bottom padding for tab bar
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 6, // Show 6 skeleton items
      itemBuilder: (context, index) {
        return _buildSkeletonCard();
      },
    );
  }

  Widget _buildSkeletonCard() {
    return Shimmer.fromColors(
      baseColor: ThemeUtils.getPlaceholderColor(context),
      highlightColor: ThemeUtils.getPlaceholderColorLight(context),
      child: Container(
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
                height: 120,
                width: double.infinity,
                color: ThemeUtils.getPlaceholderColor(context),
              ),
            ),
            
            // Content placeholders
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title placeholder
                    Container(
                      width: double.infinity,
                      height: 14,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getPlaceholderColorLight(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(height: 6),
                    
                    // Location placeholder
                    Container(
                      width: 100,
                      height: 12,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getPlaceholderColorLight(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Spacer(),
                    
                    // Rating placeholder
                    Container(
                      width: 60,
                      height: 12,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getPlaceholderColorLight(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SecondaryAppBar(
              title: widget.categoryTitle,
              showTitle: true,
              titleOpacity: 1.0,
            ),
          ];
        },
        body: _isLoading 
          ? _buildLoadingGrid()
          : _items.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_off,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'لا توجد عناصر',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                    SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _handleRefresh,
                      icon: Icon(Icons.refresh),
                      label: Text(
                        'إعادة المحاولة',
                        style: TextStyle(fontFamily: 'ThmanyahSans'),
                      ),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _handleRefresh,
                child: GridView.builder(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 120), // Added bottom padding for tab bar
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    
                    // Add userLocation to item data for distance calculations if needed
                    if (widget.userLocation != null && !item.containsKey('userLocation')) {
                      item['userLocation'] = widget.userLocation;
                    }

                    return DestinationCard(
                      place: item,
                      userLocation: widget.userLocation,
                      onTap: _navigateToDestinationDetails,
                      showChevron: true,
                    );
                  },
                ),
              ),
      ),
    );
  }
}
