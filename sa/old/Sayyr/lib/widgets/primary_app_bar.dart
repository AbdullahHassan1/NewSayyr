import 'package:flutter/material.dart';
import 'package:sayyr/screens/home/add_location.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/services/location_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sayyr/services/user_service.dart';
import 'package:logger/logger.dart';
import 'package:sayyr/app/router.dart';
import 'package:sayyr/screens/home/profile/profile.dart'; // Import ProfileScreen directly
import 'package:sayyr/screens/home/tabs/search/search_tab.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

class PrimaryAppBar extends StatefulWidget {
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final bool floating;
  final bool pinned;
  final Widget? leading;
  final Function()? onLeadingPressed;
  final bool showLocationSelector;
  final Function(LatLng, String, String)? onLocationChanged;
  final bool showProfilePicture; // Add this property
  final bool showSearch; // show search icon
  final Widget? profileAdjacentAction; // icon shown next to profile icon

  const PrimaryAppBar({
    super.key,
    this.actions,
    this.automaticallyImplyLeading = false,
    this.floating = true,
    this.pinned = true,
    this.leading,
    this.onLeadingPressed,
    this.showLocationSelector = false,
    this.onLocationChanged,
    this.showProfilePicture = true, // Default to showing profile picture
    this.showSearch = false,
    this.profileAdjacentAction,
  });

  @override
  State<PrimaryAppBar> createState() => _PrimaryAppBarState();
}

class _PrimaryAppBarState extends State<PrimaryAppBar> {
  final LocationService _locationService = LocationService();
  final UserService _userService = UserService();
  final Logger _logger = Logger();

  bool _isLoadingLocation = true;
  String _address = '';
  String _neighborhood = '';
  LatLng? _currentLocation;
  String? _profileImageUrl; // Add variable for profile image
  bool _isLoadingProfile = true; // Add loading state for profile

  static const Duration _cacheDuration = Duration(minutes: 60);
  
  String get _locationCacheKey => 'user_location_cache_${_userService.currentUserId ?? "guest"}';

  // Static variables to persist address data across all app bars in the session
  static String? _cachedAddress;
  static String? _cachedNeighborhood;
  static LatLng? _cachedLocation;
  static bool _addressLoaded = false;
  static String? _cachedProfileImageUrl; // Add static cache for profile image

  @override
  void initState() {
    super.initState();
    if (widget.showLocationSelector) {
      // If already loaded in memory, use it directly
      if (_addressLoaded && _cachedAddress != null && _cachedLocation != null) {
        setState(() {
          _address = _cachedAddress!;
          _neighborhood = _cachedNeighborhood ?? '';
          _currentLocation = _cachedLocation;
          _isLoadingLocation = false;
        });
      } else {
        _loadUserLocation();
      }
    }
    
    // Load profile image if needed
    if (widget.showProfilePicture) {
      _loadProfileImage();
    }
  }

  // Add method to load profile image
  Future<void> _loadProfileImage() async {
    if (!mounted) return;
    
    setState(() {
      _isLoadingProfile = true;
    });
    
    try {
      // Check if we have cached profile image
      if (_cachedProfileImageUrl != null) {
        if (mounted) {
          setState(() {
            _profileImageUrl = _cachedProfileImageUrl;
            _isLoadingProfile = false;
          });
        }
        return;
      }
      
      // Otherwise fetch from UserService
      final profileUrl = await _userService.getProfileImageUrl();
      
      // Cache the result
      _cachedProfileImageUrl = profileUrl;
      
      if (mounted) {
        setState(() {
          _profileImageUrl = profileUrl;
          _isLoadingProfile = false;
        });
      }
    } catch (e) {
      _logger.e("Error loading profile image: $e");
      if (mounted) {
        setState(() {
          _isLoadingProfile = false;
        });
      }
    }
  }

  // Navigate to profile when profile picture is tapped
  void _navigateToProfile() {
    // Access the AppRouter state
    final navigationState = context.findAncestorStateOfType<AppRouterState>();
    if (navigationState != null) {
      // Profile is no longer a bottom tab; push it into current tab stack.
      navigationState.pushToCurrentTab(
        ProfileScreen(
          showTabBar: false,
        ),
      );
    } else {
      // Fallback to traditional navigation if AppRouterState isn't found
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProfileScreen(
            showTabBar: true, // Show tab bar in standalone mode
            onTabSelected: (index) {
              // Find and use AppRouter if available
              final mainNav = AppRouter.of(context);
              if (mainNav != null) {
                mainNav.setCurrentIndex(index);
              }
            },
          )
        ),
      );
    }
  }

  // Navigate to search when search icon is tapped
  void _navigateToSearch() {
    final navigationState = context.findAncestorStateOfType<AppRouterState>();
    if (navigationState != null) {
      navigationState.pushToCurrentTab(const SearchTab());
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SearchTab()),
      );
    }
  }

  Future<void> _loadUserLocation() async {
    if (!mounted) return;
    
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // First try to load from cache
      await _loadLocationFromCache();
    } catch (e) {
      _logger.e("Error loading location: $e");
      if (mounted) {
        setState(() {
          _address = AppLocalizations.of(context)!.selectYourLocation;
          _neighborhood = '';
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _loadLocationFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationDataJson = prefs.getString(_locationCacheKey);
      
      if (locationDataJson != null) {
        final cacheData = jsonDecode(locationDataJson);
        final cachedTimestamp = DateTime.parse(cacheData['timestamp']);
        final locationData = cacheData['data'];
        
        if (DateTime.now().difference(cachedTimestamp) < _cacheDuration && locationData != null) {
          _logger.i("Loading address to app bar from cache");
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
          
          String address = locationData['address'] ?? '';
          String neighborhood = locationData['neighborhood'] ?? '';

          // Store in static memory for session persistence
          _cachedAddress = address;
          _cachedNeighborhood = neighborhood;
          _cachedLocation = userLocation;
          _addressLoaded = true;
          
          if (mounted) {
            setState(() {
              _address = address;
              _neighborhood = neighborhood;
              _currentLocation = userLocation;
              _isLoadingLocation = false;
            });
          }
          return;
        }
      }
      
      // Cache not valid, load from database
      await _loadLocationFromDatabase();
    } catch (e) {
      _logger.e("Error loading location from cache: $e");
      await _loadLocationFromDatabase();
    }
  }

  Future<void> _loadLocationFromDatabase() async {
    try {
      final locationData = await _locationService.fetchCurrentUserLocationFromDB();
      
      if (locationData != null) {
        _logger.i("Retrieved location data for app bar from database");
        
        // Extract location from address data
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
        
        String address = locationData['address'] ?? '';
        String neighborhood = locationData['neighborhood'] ?? '';
        
        // Cache the address data
        _cachelocationData(locationData);

        // Store in static memory for session persistence
        _cachedAddress = address;
        _cachedNeighborhood = neighborhood;
        _cachedLocation = userLocation;
        _addressLoaded = true;
        
        if (mounted) {
          setState(() {
            _address = address;
            _neighborhood = neighborhood;
            _currentLocation = userLocation;
            _isLoadingLocation = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _address = AppLocalizations.of(context)!.selectYourLocation;
            _neighborhood = '';
            _isLoadingLocation = false;
          });
        }
      }
    } catch (e) {
      _logger.e("Error loading location from database: $e");
      if (mounted) {
        setState(() {
          _address = AppLocalizations.of(context)!.selectYourLocation;
          _neighborhood = '';
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _cachelocationData(Map<String, dynamic> locationData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'data': locationData,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await prefs.setString(_locationCacheKey, jsonEncode(cacheData));
    } catch (e) {
      _logger.e("Error caching location data in app bar: $e");
    }
  }

  Future<void> _selectAddress() async {
    // Navigate to AddLocationScreen and wait for the result
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddLocationScreen()),
    );

    // Check if the user selected an address
    if (result != null && result is Map<String, dynamic> && mounted) {
      LatLng selectedLocation = result['location'];
      String selectedAddress = result['address'];
      String selectedNeighborhood = result['neighborhood'] ?? selectedAddress.split(',').first.trim();
      
      // Update address locally
      setState(() {
        _address = selectedAddress;
        _neighborhood = selectedNeighborhood;
        _currentLocation = selectedLocation;
      });

      // Store in static memory for session persistence
      _cachedAddress = selectedAddress;
      _cachedNeighborhood = selectedNeighborhood;
      _cachedLocation = selectedLocation;
      _addressLoaded = true;
      
      // Update in firebase
      try {
        final userId = _userService.currentUserId;
        if (userId != null) {
          await _locationService.saveUserLocation(
            userId, 
            selectedAddress, 
            selectedLocation, 
            neighborhood: selectedNeighborhood
          );
          
          // Cache the updated location data
          final locationData = {
            'address': selectedAddress,
            'neighborhood': selectedNeighborhood,
            'latLng': {
              'latitude': selectedLocation.latitude,
              'longitude': selectedLocation.longitude
            }
          };
          await _cachelocationData(locationData);
        }
      } catch (e) {
        _logger.e("Error saving selected location: $e");
      }
      
      // Notify the parent widget about the location change
      if (widget.onLocationChanged != null && _currentLocation != null) {
        widget.onLocationChanged!(
          _currentLocation!, 
          _address, 
          _neighborhood
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: widget.pinned,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor.withAlpha(230),
      elevation: 0,
      leading: widget.leading != null
          ? IconButton(
              icon: widget.leading!,
              onPressed: widget.onLeadingPressed,
            )
          : null,
      flexibleSpace: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Check if the current locale is RTL (Arabic)
          final isRTL = Directionality.of(context) == TextDirection.rtl;
          
          return SafeArea(
            child: SizedBox(
              height: widget.showLocationSelector ? 70 : 56,
              child: Stack(
                children: [
                  // Centered logo using absolute positioning
                  Positioned.fill(
                    child: Center(
                      child: Image.asset(
                        Theme.of(context).brightness == Brightness.dark
                            ? 'assets/Dark_T_Sayyr _Logo.png'
                            : 'assets/T_Sayyr_Logo.png',
                        height: 38,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  
                  // Address selector - right side for RTL (Arabic), left side for LTR (English)
                  if (widget.showLocationSelector)
                    Positioned(
                      right: isRTL ? 16 : null,
                      left: isRTL ? null : 16,
                      top: 0,
                      bottom: 0,
                      child: InkWell(
                        onTap: _isLoadingLocation ? null : _selectAddress,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 18,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 4),
                              _isLoadingLocation 
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  )
                                : Text(
                                    _neighborhood.isEmpty 
                                      ? AppLocalizations.of(context)!.selectYourLocation 
                                      : _neighborhood,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'ThmanyahSans',
                                      color: Theme.of(context).textTheme.bodyLarge?.color,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down,
                                size: 16,
                                color: Theme.of(context).iconTheme.color,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                  // Profile picture - left side for RTL (Arabic), right side for LTR (English)
                  if (widget.showProfilePicture)
                    Positioned(
                      left: isRTL ? 16 : null,
                      right: isRTL ? null : 16,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: GestureDetector(
                          onTap: _navigateToProfile,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(context).primaryColor.withAlpha((0.3 * 255).toInt()),
                                width: 2,
                              ),
                            ),
                            child: _isLoadingProfile
                              ? SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                )
                              : CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Theme.of(context).primaryColor.withAlpha((0.1 * 255).toInt()),
                                  backgroundImage: _profileImageUrl != null && _profileImageUrl!.isNotEmpty
                                    ? NetworkImage(_profileImageUrl!)
                                    : null,
                                  child: _profileImageUrl == null || _profileImageUrl!.isEmpty
                                    ? Icon(
                                        Icons.person,
                                        size: 18,
                                        color: Theme.of(context).primaryColor,
                                      )
                                    : null,
                                ),
                          ),
                        ),
                      ),
                    ),
                  // Optional custom action next to profile icon
                  if (widget.profileAdjacentAction != null)
                    Positioned(
                      left: isRTL ? 68 : null,
                      right: isRTL ? null : 68,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: widget.profileAdjacentAction!,
                      ),
                    ),
                  // Search icon positioned next to profile (mirrors profile placement)
                  if (widget.showSearch)
                    Positioned(
                      left: isRTL
                          ? (widget.profileAdjacentAction != null ? 112 : 68)
                          : null,
                      right: isRTL
                          ? null
                          : (widget.profileAdjacentAction != null ? 112 : 68),
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: IconButton(
                          icon: Icon(
                            Icons.search,
                            color: Theme.of(context).iconTheme.color,
                          ),
                          onPressed: _navigateToSearch,
                          tooltip: AppLocalizations.of(context)!.search,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }
      ),
      toolbarHeight: widget.showLocationSelector ? 70 : 56,
      actions: [
        if (widget.actions != null) ...widget.actions!,
      ],
      floating: widget.floating,
      automaticallyImplyLeading: widget.automaticallyImplyLeading,
    );
  }
}