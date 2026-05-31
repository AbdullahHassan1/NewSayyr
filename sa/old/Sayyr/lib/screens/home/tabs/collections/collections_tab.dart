import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/app/router.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/widgets/primary_app_bar.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sayyr/services/favorites_service.dart';
import 'package:sayyr/services/collections_service.dart';
import 'package:sayyr/screens/home/tabs/collections/collection_details.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sayyr/constants/app_icons.dart'; // Import constants
import 'package:sayyr/widgets/create_collection_sheet.dart'; // Import the collection sheet widget

class CollectionsTab extends StatefulWidget {
  final Function? setCurrentTabIndex; // Add this parameter to receive the navigation function

  // Remove const if setCurrentTabIndex is not always constant
  const CollectionsTab({super.key, this.setCurrentTabIndex});

  @override
  State<CollectionsTab> createState() => _CollectionsTabState();
}

class _CollectionsTabState extends State<CollectionsTab> {
  LatLng? _selectedLocation;

  final FavoritesService _favoritesService = FavoritesService();
  final CollectionsService _collectionsService = CollectionsService();
  List<Map<String, dynamic>> _collections = [];
  List<Map<String, dynamic>> _filteredCollections = []; // For search results
  bool _isLoadingCollections = true;

  // Search related variables
  bool _isSearchActive = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadSavedLocation();
    _loadLibrary();

    // Add listener for search text changes
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // Helper method to get localized collection name
  String _getLocalizedCollectionName(Map<String, dynamic> collection) {
    final l10n = AppLocalizations.of(context)!;
    // Check if this is the default favorites collection
    if (collection['isDefault'] == true || collection['name'] == 'المفضلة') {
      return l10n.favorites;
    }
    return collection['name'] ?? '';
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      _filterCollections();
    });
  }

  TextDirection _getTextDirection(String text) {
    if (text.isEmpty) return TextDirection.ltr;
    
    // Check if the first character is Arabic
    final firstChar = text.codeUnitAt(0);
    // Arabic Unicode range: 0x0600 to 0x06FF
    if (firstChar >= 0x0600 && firstChar <= 0x06FF) {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }

  void _filterCollections() {
    if (_searchQuery.isEmpty) {
      _filteredCollections = List.from(_collections);
    } else {
      _filteredCollections = _collections.where((collection) {
        final name = collection['name'].toString().toLowerCase();
        return name.contains(_searchQuery);
      }).toList();
    }
  }

  void _toggleSearchMode() {
    setState(() {
      _isSearchActive = !_isSearchActive;
      if (!_isSearchActive) {
        // Clear search when exiting search mode
        _searchController.clear();
        _searchQuery = '';
        _filterCollections(); // Reset filter
      } else {
        // Initialize filtered collections when entering search mode
        _filterCollections(); // Ensure filter is applied if query exists
        // Focus search field when entering search mode
        // Use FocusScope.of(context).requestFocus() if you have a FocusNode attached
        // For simplicity, autofocus: true on TextField is often sufficient
      }
    });
  }

  Future<void> _loadSavedLocation() async {
    // ... (existing _loadSavedLocation implementation) ...
     try {
      final prefs = await SharedPreferences.getInstance();
      final double? lat = prefs.getDouble('user_lat');
      final double? lng = prefs.getDouble('user_lng');

      if (lat != null && lng != null) {
        if (mounted) { // Check mounted before setState
          setState(() {
            _selectedLocation = LatLng(lat, lng);
          });
        }
        debugPrint('Library tab loaded location: $lat, $lng');
      }
    } catch (e) {
      debugPrint('Error loading location in library tab: $e');
    }
  }

  void _handleLocationChanged(LatLng location, String address, String neighborhood) async {
    // ... (existing _handleLocationChanged implementation) ...
    debugPrint("Address changed in library tab: $location, $neighborhood, $address");

    // Capture state before async gap
    final messenger = ScaffoldMessenger.of(context);
    final isMounted = mounted; // Check mounted status

    if (isMounted) {
      setState(() {
        _selectedLocation = location;
      });
    }

    await _saveLocationToPrefs(location); // Async gap

    // Check if widget is still mounted before showing SnackBar
    if (!isMounted) return;

    messenger.showSnackBar( // Use captured messenger
      SnackBar(
        content: Text('تم تغيير الموقع إلى $neighborhood'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: EdgeInsets.all(20),
      ),
    );
  }

  Future<void> _saveLocationToPrefs(LatLng location) async {
    // ... (existing _saveLocationToPrefs implementation) ...
     try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('user_lat', location.latitude);
      await prefs.setDouble('user_lng', location.longitude);
    } catch (e) {
      debugPrint('Error saving location to SharedPreferences: $e');
    }
  }

  // Load collections, plans, and favorites
  Future<void> _loadLibrary() async {
    if (!mounted) return;

    setState(() {
      _isLoadingCollections = true;
    });

    try {
      // Load collections
      final collections = await _collectionsService.getCollections();
      final favs = await _favoritesService.getFavorites();

      if (!mounted) return;

      // Create a list for all items (collections and plans)
      List<Map<String, dynamic>> allItems = [];
      
      // Add collections to the list
      allItems.addAll(collections.map((collection) {
        final uiMap = collection.toUiMap();
        if (collection.id == 'favorites') {
          uiMap['count'] = favs.length;
        }
        return uiMap;
      }));

      setState(() {
        _collections = allItems;
        _filterCollections(); // Apply current search filter
        _isLoadingCollections = false;
      });
    } catch (e) {
      debugPrint('Error loading collections, plans and favorites: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingCollections = false;
        _collections = [{
          'id': 'favorites',
          'name': 'المفضلة',
          'iconIdentifier': 'favorite',
          'color': Colors.red,
          'count': 0,
          'isDefault': true,
        }];
        _filterCollections(); // Apply filter even on error
      });
    }
  }

  // Navigate to the appropriate screen based on item type
  void _navigateToCollection(Map<String, dynamic> item) {
    final appRouterState = AppRouter.of(context);
    if (appRouterState != null) {
      // Push into the current tab's stack so the bottom navigation remains visible
      appRouterState.pushToCurrentTab(
        CollectionDetailsScreen(
          collection: item,
          userLocation: _selectedLocation,
          favoritesService: _favoritesService,
          onFavoritesUpdated: _loadLibrary,
          onCollectionDeleted: _loadLibrary,
          navigateToExplore: () {
            if (widget.setCurrentTabIndex != null) {
              widget.setCurrentTabIndex!(0);
              return;
            }
            final ar = AppRouter.of(context);
            if (ar != null) {
              ar.setCurrentIndex(0);
            }
          },
        ),
      );
    } else {
      // Fallback to a normal push if AppRouter isn't available
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CollectionDetailsScreen(
            collection: item,
            userLocation: _selectedLocation,
            favoritesService: _favoritesService,
            onFavoritesUpdated: _loadLibrary,
            onCollectionDeleted: _loadLibrary,
            navigateToExplore: () {
              if (widget.setCurrentTabIndex != null) {
                widget.setCurrentTabIndex!(0);
                return;
              }
              final ar = AppRouter.of(context);
              if (ar != null) {
                ar.setCurrentIndex(0);
              }
            },
          ),
        ),
      );
    }
  }

  // REMOVED: _showValidationErrorInSheet - it's now inside CreateCollectionSheet

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          PrimaryAppBar(
            showLocationSelector: true,
            onLocationChanged: _handleLocationChanged,
            actions: [], // Keep actions empty or add relevant ones
            profileAdjacentAction: IconButton(
              tooltip: AppLocalizations.of(context)!.back,
              onPressed: () {
                final ar = AppRouter.of(context);
                if (ar != null) {
                  // Return to previous page in the tab stack (Profile).
                  ar.popFromCurrentTab();
                } else {
                  Navigator.pop(context);
                }
              },
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color.fromRGBO(0, 0, 0, 0.3),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.1),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
        body: _isLoadingCollections
          ? _buildSkeletonLoading()
          : _buildLibrary(),
      ),
    );
  }

  Widget _buildLibrary() {
    return ListView(
      padding: EdgeInsets.only(bottom: 100), // Padding for bottom nav bar
      children: [
        // Title or Search bar
        Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 0), // Adjusted padding
          child: _isSearchActive
            ? _buildSearchBar()
            : _buildLibraryHeader(),
        ),

        // Collections grid view
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 24), // Added top padding
          child: _filteredCollections.isEmpty && _searchQuery.isNotEmpty
            ? SizedBox(
                height: MediaQuery.of(context).size.height - 300, // Take up available space
                child: _buildNoSearchResults(),
              )
            : GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14.0,
                  mainAxisSpacing: 14.0,
                  childAspectRatio: 0.9, // Adjust aspect ratio as needed
                ),
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: _filteredCollections.length,
                itemBuilder: (context, index) {
                  final collection = _filteredCollections[index];
                  return _buildCollectionGridItem(collection);
                },
              ),
        ),
      ],
    );
  }

  Widget _buildLibraryHeader() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.yourCollections,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'ThmanyahSans',
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.search, color: Theme.of(context).iconTheme.color),
              onPressed: _toggleSearchMode, // Corrected reference
            ),
            IconButton(
              icon: Icon(Icons.add, color: Theme.of(context).iconTheme.color),
              onPressed: () {
                // directly open collection creation sheet
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (sheetContext) => CreateCollectionSheet(
                    collectionsService: _collectionsService,
                    onCollectionCreated: _loadLibrary,
                    onNavigateToCollection: (newCollection) {
                      _navigateToCollection(newCollection);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: _toggleSearchMode, // Corrected reference
        ),
        Expanded(
          child: TextField(
            controller: _searchController, // Corrected reference
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.searchInCollections,
              hintStyle: TextStyle(fontFamily: 'ThmanyahSans'),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 15),
            ),
            textDirection: _getTextDirection(_searchController.text),
          ),
        ),
        _searchQuery.isNotEmpty // Corrected reference
          ? IconButton(
              icon: Icon(Icons.clear, color: Colors.black54),
              onPressed: () {
                _searchController.clear(); // Corrected reference
              },
            )
          : SizedBox.shrink(),
      ],
    );
  }

  Widget _buildNoSearchResults() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated container with icon
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (context, double value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        ThemeUtils.getPlaceholderColorLight(context),
                        ThemeUtils.getPlaceholderColor(context),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: ThemeUtils.getCardShadowColor(context),
                        blurRadius: 20,
                        spreadRadius: 5,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.search_off_rounded,
                    size: 50,
                    color: ThemeUtils.getSecondaryTextColor(context),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 30),
          // Main title
          Text(
            l10n.noSearchResults,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.titleLarge?.color,
              fontFamily: 'ThmanyahSans',
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 12),
          // Subtitle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              l10n.tryDifferentSearchTerms,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: ThemeUtils.getSecondaryTextColor(context),
                fontFamily: 'ThmanyahSans',
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionGridItem(Map<String, dynamic> item) {
    final l10n = AppLocalizations.of(context)!;
    // Ensure color is a Color object
    Color itemColor = Colors.grey; // Default color
    if (item['color'] is Color) {
      itemColor = item['color'];
    } else if (item['color'] is int) {
      itemColor = Color(item['color']); // Handle color stored as int
    }

    // Get icon identifier and IconData
    String itemIconIdentifier = item['iconIdentifier'] ?? 'folder';
    IconData itemIconData = kAvailableIconsMap[itemIconIdentifier] ?? Icons.folder; // Use map

    // Get the count of destinations in the collection
    int itemCount = item['count'] ?? 0;
    // Format the destination count text based on the number
    String destinationsText = itemCount == 0 
        ? l10n.noDestinationsYet
        : itemCount == 1 
          ? l10n.singleDestination
          : l10n.destinationsCount(itemCount);

    return InkWell(
      onTap: () => _navigateToCollection(item), // We'll update this method later to handle plans
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: ThemeUtils.getCardColor(context),
          boxShadow: [
            BoxShadow(
              color: itemColor.withAlpha(50), // Softer shadow
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Icon area
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: itemColor.withAlpha(38), // Lighter background
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Center(
                  child: Icon(
                    itemIconData, // Use IconData from map
                    size: 48, // Adjust size as needed
                    color: itemColor,
                  ),
                ),
              ),
            ),

            // Details area
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ThemeUtils.getCardColor(context),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getLocalizedCollectionName(item),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'ThmanyahSans',
                      fontSize: 15,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    destinationsText, // Display the formatted count instead of static "مجموعة"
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
    );
  }

  // Skeleton loading UI for collections
  Widget _buildSkeletonLoading() {
    return ListView(
      padding: EdgeInsets.only(bottom: 100),
      children: [
        // Skeleton for header
        Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 16), // Consistent padding
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Shimmer.fromColors(
                baseColor: ThemeUtils.getPlaceholderColor(context),
                highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                child: Container(
                  width: 120,
                  height: 30,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context), // Needs a color for shimmer
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              Row(
                children: [
                  Shimmer.fromColors(
                    baseColor: ThemeUtils.getPlaceholderColor(context),
                    highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                    child: CircleAvatar(radius: 18, backgroundColor: ThemeUtils.getPlaceholderColorLight(context)), // Placeholder for icon button
                  ),
                  SizedBox(width: 10),
                  Shimmer.fromColors(
                    baseColor: ThemeUtils.getPlaceholderColor(context),
                    highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                    child: CircleAvatar(radius: 18, backgroundColor: ThemeUtils.getPlaceholderColorLight(context)), // Placeholder for icon button
                  ),
                ],
              ),
            ],
          ),
        ),

        // Skeleton for collections grid
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 24), // Consistent padding
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14.0,
              mainAxisSpacing: 14.0,
              childAspectRatio: 0.9,
            ),
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: 6, // Show 6 skeleton items
            itemBuilder: (context, index) {
              return _buildSkeletonGridItem();
            },
          ),
        ),
      ],
    );
  }

  // Single skeleton grid item
  Widget _buildSkeletonGridItem() {
    return Shimmer.fromColors(
      baseColor: ThemeUtils.getPlaceholderColor(context),
      highlightColor: ThemeUtils.getPlaceholderColorLight(context),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: ThemeUtils.getPlaceholderColorLight(context), // Needs a color for shimmer
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Skeleton for icon area
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: ThemeUtils.getPlaceholderColor(context), // Placeholder color
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
              ),
            ),

            // Skeleton for text area
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ThemeUtils.getPlaceholderColorLight(context),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: double.infinity, height: 14, color: ThemeUtils.getPlaceholderColor(context)), // Placeholder line
                  SizedBox(height: 8),
                  Container(width: 60, height: 12, color: ThemeUtils.getPlaceholderColor(context)), // Placeholder line
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}
