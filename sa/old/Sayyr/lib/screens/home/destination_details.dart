import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import 'package:sayyr/services/destination_service.dart';
import 'package:sayyr/services/location_service.dart';
import 'package:sayyr/services/collections_service.dart';
import 'package:sayyr/services/collection_items_service.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'dart:async';
import 'package:sayyr/widgets/add_to_collection_sheet.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart'; // Add this import for SecondaryAppBar
import 'dart:ui' as ui;  // add this
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/utils/theme_utils.dart';

class DestinationDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> place;
  final LatLng? userLocation; // Optional fallback location
  
  const DestinationDetailsScreen({
    super.key,
    required this.place,
    this.userLocation,
  });

  @override
  State<DestinationDetailsScreen> createState() => _DestinationDetailsScreenState();
}

class _DestinationDetailsScreenState extends State<DestinationDetailsScreen> with SingleTickerProviderStateMixin {
  final Logger _logger = Logger();
  final DestinationService _destinationService = DestinationService();
  final LocationService _locationService = LocationService();
  final CollectionsService _collectionsService = CollectionsService();
  final CollectionItemsService _collectionItemsService = CollectionItemsService();
  bool _isInAnyCollection = false;
  
  // Add ScrollController to track scroll position
  final ScrollController _scrollController = ScrollController();
  // Add PageController for controlling photo carousel
  late PageController _pageController;
  // Add timer for auto-scrolling
  Timer? _autoScrollTimer;
  // Timer for updating the progress indicators
  Timer? _progressUpdateTimer;
  // Track whether user is manually interacting with carousel
  bool _isUserInteractingWithCarousel = false;
  // Add timer progress tracking
  double _autoScrollProgress = 0.0;
  
  // Track if title should be shown in app bar
  bool _showAppBarTitle = false;
  // Add opacity animation value for title transition
  double _appBarTitleOpacity = 0.0;
  
  bool _isLoadingDetails = true;
  // Add loading state specifically for travel time updates
  bool _isLoadingTravelTime = false;
  // Track address loading state
  Map<String, dynamic> _destinationDetails = {};
  List<String> _photoUrls = [];
  // Track image loading status for each photo
  final Map<String, bool> _imageLoadingStatus = {};
  // Track if all images have been preloaded
  
  GoogleMapController? _mapController;
  int _currentPhotoIndex = 0;
  
  // User's saved address from database
  LatLng? _userLocation;
  String? _userAddress;
  
  // Animation controller for staggered animations
  late AnimationController _animationController;
  
  // Default map marker position (will be updated with the destination)
  LatLng? _destination;
  final Set<Marker> _markers = {};
  
  // Add new variables for route visualization
  final Set<Polyline> _polylines = {};
  
  // Add flag to indicate we should show route when map is ready
  bool _shouldShowRouteWhenMapIsReady = false;

  // Add properties for tab bar
  BitmapDescriptor? _userLocationIcon; // Add custom user-location icon

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    
    // Initialize page controller for photo carousel
    _pageController = PageController();
    
    // Add scroll listener to track when to show app bar title
    _scrollController.addListener(_scrollListener);
    
    // First load the user's address from the database
    _loadUserLocation().then((_) {
      // Then fetch place details
      _fetchDestinationDetails().then((_) {
        if (mounted) {
          // Check if this place is in favorites
          _checkFavoriteStatus();
          
          // Preload all images after fetching details
          _preloadImages().then((_) {
            _logger.i('All images preloaded successfully');
            if (mounted) {
              setState(() {
              });
            }
          });
          
          _animationController.forward();
          // Start auto-scroll timer after animations are complete
          _startAutoScroll();
        }
      });
    });
    _createUserLocationIcon(); // kick off icon creation
  }
  
  // New method to check if the place is already in favorites
  Future<void> _checkFavoriteStatus() async {
    try {
      if (_destinationDetails.containsKey('id') && _destinationDetails['id'] != null) {
        final placeId = _destinationDetails['id'];
        final collections = await _collectionsService.getCollections();
        bool found = false;
        for (final collection in collections) {
          final inCollection = await _collectionItemsService.isDestinationInCollection(
            collectionId: collection.id,
            placeId: placeId,
          );
          if (inCollection) {
            found = true;
            break;
          }
        }
        if (mounted) {
          setState(() {
            _isInAnyCollection = found;
          });
        }
      }
    } catch (e) {
      _logger.e('Error checking favorite status: $e');
    }
  }
  
  // New method to preload all images
  Future<void> _preloadImages() async {
    if (_photoUrls.isEmpty) {
      _logger.w('No photos to preload');
      return;
    }

    _logger.i('Starting to preload ${_photoUrls.length} images');
    
    // Initialize all images as not loaded
    for (String url in _photoUrls) {
      _imageLoadingStatus[url] = false;
    }
    
    // Create a completer to track when all images are loaded
    final completer = Completer<void>();
    
    // Counter to track how many images have been loaded
    int loadedCount = 0;
    
    // Create a list to store all image loading futures
    List<Future<void>> loadingFutures = [];
    
    // Create a future for each image load
    for (String url in _photoUrls) {
      final imageFuture = _preloadSingleImage(url).then((_) {
        // Update the loading status for this URL
        _imageLoadingStatus[url] = true;
        loadedCount++;
        
        _logger.d('Preloaded image $loadedCount/${_photoUrls.length}: $url');
        
        // If all images are loaded, complete the main completer
        if (loadedCount == _photoUrls.length) {
          completer.complete();
        }
      }).catchError((error) {
        _logger.e('Failed to preload image $url: $error');
        // Mark as loaded even if it failed, to avoid blocking the UI
        _imageLoadingStatus[url] = true;
        loadedCount++;
        
        // Complete the completer even if some images fail
        if (loadedCount == _photoUrls.length) {
          completer.complete();
        }
      });
      
      loadingFutures.add(imageFuture);
    }
    
    // Set a timeout to prevent waiting forever if some images fail to load
    Timer(Duration(seconds: 30), () {
      if (!completer.isCompleted) {
        _logger.w('Image preloading timed out after 30 seconds');
        completer.complete();
      }
    });
    
    // Wait for either all images to load or the timeout
    return completer.future;
  }
  
  // Helper method to preload a single image
  Future<void> _preloadSingleImage(String imageUrl) {
    final completer = Completer<void>();
    
    final imageProvider = NetworkImage(imageUrl);
    final imageStream = imageProvider.resolve(ImageConfiguration());
    
    final listener = ImageStreamListener(
      (info, synchronousCall) {
        // Image loaded successfully
        completer.complete();
      },
      onError: (error, stackTrace) {
        // Image failed to load
        completer.completeError(error);
      },
    );
    
    imageStream.addListener(listener);
    
    return completer.future.whenComplete(() {
      imageStream.removeListener(listener);
    });
  }
  
  // Add auto-scroll functionality
  void _startAutoScroll() {
    // Only start if we have more than one photo
    if (_photoUrls.length <= 1) return;
    
    // Reset progress when starting
    setState(() {
      _autoScrollProgress = 0.0;
    });
    
    // Set up auto-scroll timer (change photo every 5 seconds)
    _autoScrollTimer = Timer.periodic(Duration(seconds: 5), (timer) {
      // Only auto-scroll if the user isn't manually scrolling
      if (!_isUserInteractingWithCarousel && mounted) {
        // Reset progress
        setState(() {
          _autoScrollProgress = 0.0;
        });
        
        // Calculate next page, wrapping around to the beginning if needed
        final nextPage = (_currentPhotoIndex + 1) % _photoUrls.length;
        // Animate to the next page with smoother transition
        _pageController.animateToPage(
          nextPage,
          duration: Duration(milliseconds: 800),
          curve: Curves.easeOutCubic, // Use a smoother curve for transitions
        );
      }
    });
    
    // Use a more frequent update for the progress timer for smoother animation
    // Updates 60 times per second for very smooth animation
    _progressUpdateTimer = Timer.periodic(Duration(milliseconds: 16), (timer) {
      if (!_isUserInteractingWithCarousel && mounted) {
        setState(() {
          // Increment by approximately 0.00333 (takes 5 seconds to reach 1.0 at 60fps)
          _autoScrollProgress = (_autoScrollProgress + 0.00333).clamp(0.0, 1.0);
        });
      }
    });
  }
  
  // Add method to handle user interaction
  void _handleUserInteractionStart() {
    setState(() {
      _isUserInteractingWithCarousel = true;
    });
  }
  
  // Add method to handle end of user interaction
  void _handleUserInteractionEnd() {
    setState(() {
      _isUserInteractingWithCarousel = false;
      // Reset progress when user finishes interacting
      _autoScrollProgress = 0.0;
    });
  }
  
  // Add scroll listener method
  void _scrollListener() {
    if (_scrollController.hasClients) {
      // Start showing title around 300-400px scroll position with a transition zone
      final scrollPosition = _scrollController.offset;
      final showTitle = scrollPosition > 400;
      
      if (showTitle != _showAppBarTitle) {
        setState(() {
          _showAppBarTitle = showTitle;
        });
      }
      
      // Add smooth fade transition between 300-400px scroll
      if (scrollPosition > 300) {
        // Calculate opacity based on scroll position in the transition zone (300-400px)
        final newOpacity = ((scrollPosition - 300) / 100).clamp(0.0, 1.0);
        if (newOpacity != _appBarTitleOpacity) {
          setState(() {
            _appBarTitleOpacity = newOpacity;
          });
        }
      } else if (_appBarTitleOpacity > 0.0) {
        setState(() {
          _appBarTitleOpacity = 0.0;
        });
      }
    }
  }
  
  // New method to load user address from database
  Future<void> _loadUserLocation() async {
    setState(() {
    });
    
    try {
      // Get user address from database
      final userAddress = await _locationService.getCurrentLocation();
      
      if (userAddress != null && userAddress.containsKey('latLng')) {
        setState(() {
          _userLocation = userAddress['latLng'];
          _userAddress = userAddress['address'] ?? userAddress['neighborhood'] ?? 'Your saved location';
          _logger.i('Loaded user address from database: $_userAddress');
        });
      } else {
        // Fallback to current location if provided
        setState(() {
          _userLocation = widget.userLocation;
          _userAddress = 'Current location';
          _logger.w('No saved address found, using current location');
        });
      }
    } catch (e) {
      _logger.e('Error loading user address: $e');
      // Fallback to current location if provided
      setState(() {
        _userLocation = widget.userLocation;
        _userAddress = 'Current location';
      });
    } finally {
      setState(() {
      });
    }
  }

  Future<void> _fetchDestinationDetails() async {
    setState(() {
      _isLoadingDetails = true;
    });

    try {
      // Directly use the place data we already have for initial display
      final destinationData = widget.place;
      
      setState(() {
        _destinationDetails = destinationData;
      });
      
      // Extract photo URL if available
      if (destinationData.containsKey('imageUrl') && destinationData['imageUrl'] != null) {
        _photoUrls = [destinationData['imageUrl']];
      }
      
      // Extract location if available
      if (destinationData.containsKey('location') && destinationData['location'] is LatLng) {
        _destination = destinationData['location'];
      } else if (destinationData.containsKey('latLng') && destinationData['latLng'] is LatLng) {
        _destination = destinationData['latLng'];
      } else if (destinationData.containsKey('latitude') && destinationData.containsKey('longitude')) {
        _destination = LatLng(
          destinationData['latitude'], 
          destinationData['longitude']
        );
      } else if (destinationData.containsKey('geometry') && 
               destinationData['geometry'] is Map && 
               destinationData['geometry'].containsKey('location')) {
        final location = destinationData['geometry']['location'];
        _destination = LatLng(location['lat'], location['lng']);
      }
      
      // Fetch additional details if we have an ID
      if (destinationData.containsKey('id') && destinationData['id'] != null) {
        final placeId = destinationData['id'];
        _logger.i("Fetching detailed information for place ID: $placeId");
        
        final detailedDestination = await _destinationService.getDestinationDetails(placeId);
        _logger.d("Got detailed place data with keys: ${detailedDestination.keys.toList()}");
        
        if (mounted) {
          setState(() {
            // Merge the existing place data with the detailed data
            _destinationDetails = {...destinationData, ...detailedDestination};
            _isLoadingDetails = false;
            
            // Debug log what's in the merged data
            _logger.d("Final place details contains reviews: ${_destinationDetails.containsKey('reviews')}");
            if (_destinationDetails.containsKey('reviews')) {
              _logger.d("Reviews count in final data: ${(_destinationDetails['reviews'] as List).length}");
            }
            
            // Update photos if available
            if (detailedDestination.containsKey('photoUrls') && 
                detailedDestination['photoUrls'] is List && 
                (detailedDestination['photoUrls'] as List).isNotEmpty) {
              _photoUrls = List<String>.from(detailedDestination['photoUrls']);
              _logger.i("Loaded ${_photoUrls.length} photos for the place");
            }
            
            // Update location if it was not available before
            if (_destination == null && detailedDestination.containsKey('latLng') && detailedDestination['latLng'] != null) {
              _destination = detailedDestination['latLng'];
            } else if (_destination == null && 
                      detailedDestination.containsKey('latitude') && 
                      detailedDestination.containsKey('longitude')) {
              _destination = LatLng(
                detailedDestination['latitude'], 
                detailedDestination['longitude']
              );
            }
          });
          
          // Calculate travel times if we have both locations
          _updateTravelTimeIfPossible();
        }
      } else {
        // No ID available, use what we have
        if (mounted) {
          setState(() {
            _isLoadingDetails = false;
          });
          
          // Calculate travel times if we have both locations
          _updateTravelTimeIfPossible();
        }
      }
      
      // Add marker if we have a location
      if (_destination != null && mounted) {
        final fallbackTitle = AppLocalizations.of(context)!.placeTypeDestination;
        _markers.add(
          Marker(
            markerId: MarkerId('place_location'),
            position: _destination!,
            infoWindow: InfoWindow(
              title: _destinationDetails['name'] ?? fallbackTitle,
            ),
          ),
        );
      }
    } catch (e) {
      _logger.e('Error fetching place details: $e');
      if (mounted) {
        setState(() {
          _isLoadingDetails = false;
        });
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء تحميل تفاصيل الوجهة')),
        );
      }
    }
  }
  
  // New method to update travel time if both locations are available
  Future<void> _updateTravelTimeIfPossible() async {
    if (mounted && _userLocation != null && _destination != null) {
      // Show subtle loading indicator for travel time
      setState(() {
        _isLoadingDetails = true;
      });
      
      try {
        await _updateTravelTimeWithMode('driving');
        
        // Set flag to show route when map is ready
        setState(() {
          _shouldShowRouteWhenMapIsReady = true;
        });
        
        // Try to show route immediately if map controller is already available
        if (mounted && _mapController != null && 
            _userLocation != null && _destination != null) {
          await _showRouteOnMap();
        }
      } catch (e) {
        _logger.e('Error calculating initial travel time: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isLoadingDetails = false;
          });
        }
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    
    // If we have flag set to show route and have all required data, show route now
    if (_shouldShowRouteWhenMapIsReady && 
        _userLocation != null && 
        _destination != null) {
      _showRouteOnMap();
    }
  }

  // Method to open in Google Maps
  Future<void> _openInGoogleMaps() async {
    if (_destination != null) {
      final url = 'https://www.google.com/maps/search/?api=1&query=${_destination!.latitude},${_destination!.longitude}';
      
      if (_destinationDetails.containsKey('id') && !_destinationDetails['id'].toString().startsWith('places/')) {
        // Legacy Places API ID format
        final placeId = _destinationDetails['id'];
        final urlWithPlaceId = 'https://www.google.com/maps/search/?api=1&query=${_destination!.latitude},${_destination!.longitude}&query_place_id=$placeId';
        
        try {
          await launchUrlString(urlWithPlaceId, mode: LaunchMode.externalApplication);
          return;
        } catch (e) {
          _logger.e('Could not launch Google Maps with Place ID: $e');
          // Fall back to basic URL
        }
      }
      
      try {
        await launchUrlString(url, mode: LaunchMode.externalApplication);
      } catch (e) {
        _logger.e('Could not launch Google Maps: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.failedToOpenWebsite)),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.destinationNotAvailable)),
      );
    }
  }
  
  // Handle calling the place if phone number is available
  Future<void> _callPlace() async {
    final phoneNumber = _destinationDetails['phoneNumber'];
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      final url = 'tel:$phoneNumber';
      try {
        await launchUrlString(url);
      } catch (e) {
        _logger.e('Could not launch phone dialer: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.failedToCall)),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.phoneNotAvailable)),
        );
      }
    }
  }
  
  // Open place website if available
  Future<void> _openWebsite() async {
    final website = _destinationDetails['website'];
    if (website != null && website.isNotEmpty) {
      try {
        await launchUrlString(website, mode: LaunchMode.externalApplication);
      } catch (e) {
        _logger.e('Could not launch website: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.failedToOpenWebsite)),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.websiteNotAvailable)),
        );
      }
    }
  }
  
  // Share place information
  Future<void> _sharePlace() async {
    try {
      final name = _destinationDetails['name'] ?? AppLocalizations.of(context)!.unknownDestination;
      String shareText = 'اكتشف $name عبر تطبيق سيّر!\n';
      
      if (_destinationDetails.containsKey('address') && _destinationDetails['address'] != null) {
        shareText += '${_destinationDetails['address']}\n';
      }
      
      if (_destination != null) {
        shareText += 'https://maps.google.com/?q=${_destination!.latitude},${_destination!.longitude}';
      }
      
      await Share.share(shareText);
    } catch (e) {
      _logger.e('Could not share place: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.failedToShareDestination)),
        );
      }
    }
  }
  
  void _showAddToCollectionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: AddToCollectionSheet(
          place: widget.place,
          onSaved: () {
            // After saving to collections, update the UI to reflect favorites status
            _checkFavoriteStatus();
            // Note: Success message is now shown in AddToCollectionSheet itself
          },
        ),
      ),
    );
  }
  
  @override
  void dispose() {
    // Cancel auto-scroll timer to prevent memory leaks
    _autoScrollTimer?.cancel();
    // Cancel progress update timer
    _progressUpdateTimer?.cancel();
    _animationController.dispose();
    _mapController?.dispose();
    _scrollController.dispose(); // Dispose scroll controller
    _pageController.dispose(); // Dispose page controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive design
    final Size screenSize = MediaQuery.of(context).size;
    
    return Scaffold(
      extendBody: true,
      body: _isLoadingDetails 
          ? _buildLoadingPlaceholder(screenSize)
          : CustomScrollView(
              controller: _scrollController,
              physics: BouncingScrollPhysics(),
              slivers: [
                // Use SecondaryAppBar instead of SliverAppBar for better usability and consistent UI
                SecondaryAppBar(
                  title: _destinationDetails['name'] ?? AppLocalizations.of(context)!.unknownDestination,
                  showTitle: _showAppBarTitle,
                  titleOpacity: _appBarTitleOpacity,
                  expandedHeight: screenSize.height * 0.5,
                  backgroundColor: Theme.of(context).primaryColor,
                  actions: [
                    SecondaryAppBarAction(
                      icon: _isInAnyCollection ? Icons.check : Icons.add,
                      onPressed: _showAddToCollectionSheet,
                      tooltip: _isInAnyCollection ? AppLocalizations.of(context)!.addedToCollections : AppLocalizations.of(context)!.saveToCollections,
                    ),
                  ],
                  flexibleSpaceBackground: _photoUrls.isEmpty 
                    ? Container(
                        color: ThemeUtils.getPlaceholderColor(context),
                        child: Center(
                          child: Icon(Icons.place, size: 60, color: ThemeUtils.getSecondaryTextColor(context)),
                        ),
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          // Photo carousel with smoother page transition
                          Listener(
                            onPointerDown: (_) => _handleUserInteractionStart(),
                            onPointerUp: (_) => _handleUserInteractionEnd(),
                            onPointerCancel: (_) => _handleUserInteractionEnd(),
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: _photoUrls.length,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentPhotoIndex = index;
                                  // Reset progress on manual page change
                                  _autoScrollProgress = 0.0;
                                });
                              },
                              // Add smoother page transitions
                              physics: BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                final imageUrl = _photoUrls[index];
                                
                                return Hero(
                                  tag: 'place_image_${_destinationDetails['id']}_$index',
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      // The image itself
                                      Container(
                                        decoration: BoxDecoration(
                                          image: DecorationImage(
                                            image: NetworkImage(imageUrl),
                                            fit: BoxFit.cover,
                                            onError: (exception, stackTrace) {
                                              _logger.e('Error loading image: $exception');
                                            },
                                          ),
                                        ),
                                      ),
                                      
                                      // Gradient overlay for better text visibility
                                      Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Color.fromRGBO(0, 0, 0, 0.3),
                                              Color.fromRGBO(0, 0, 0, 0.7),
                                            ],
                                            stops: [0.6, 0.8, 1.0],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          // Place title overlay - positioned above the page indicator
                          Positioned(
                            bottom: _photoUrls.length > 1 ? 45 : 25, // Position above indicator if it exists
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    _destinationDetails['name'] ?? AppLocalizations.of(context)!.unknownDestination,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'ThmanyahSans',
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 3.0,
                                          color: Color.fromRGBO(0, 0, 0, 0.5),
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  
                                  // Show main category tag, rating and price level in Apple Music style (no background)
                                  Padding(
                                    padding: EdgeInsets.only(top: 8.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        // Main category/type
                                        if (_getMainPlaceType() != null)
                                          Text(
                                            _getMainPlaceType()!,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'ThmanyahSans',
                                              color: Color.fromRGBO(255, 255, 255, 0.9),
                                              shadows: [
                                                Shadow(
                                                  blurRadius: 2.0,
                                                  color: Color.fromRGBO(0, 0, 0, 0.4),
                                                  offset: Offset(0, 1),
                                                ),
                                              ],
                                            ),
                                          ),
                                        
                                        // Dot separator between category and rating
                                        if (_getMainPlaceType() != null && 
                                            (_destinationDetails.containsKey('rating') || _destinationDetails.containsKey('priceLevel')))
                                          Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 8.0),
                                            child: Text(
                                              '•',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Color.fromRGBO(255, 255, 255, 0.9),
                                                shadows: [
                                                  Shadow(
                                                    blurRadius: 2.0,
                                                    color: Color.fromRGBO(0, 0, 0, 0.4),
                                                    offset: Offset(0, 1),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        
                                        // Rating
                                        if (_destinationDetails.containsKey('rating') && 
                                            _destinationDetails['rating'] != null)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.star,
                                                color: Colors.amber,
                                                size: 16,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                '${_destinationDetails['rating']}',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  fontFamily: 'ThmanyahSans',
                                                  color: Color.fromRGBO(255, 255, 255, 0.9),
                                                  shadows: [
                                                    Shadow(
                                                      offset: Offset(0, 1),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        
                                        // Dot separator between rating and price
                                        if (_destinationDetails.containsKey('rating') && 
                                            _destinationDetails['rating'] != null &&
                                            _destinationDetails.containsKey('priceLevel') && 
                                            _destinationDetails['priceLevel'] != null)
                                          Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 8.0),
                                            child: Text(
                                              '•',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Color.fromRGBO(255, 255, 255, 0.9),
                                                shadows: [
                                                  Shadow(
                                                    blurRadius: 2.0,
                                                    color: Color.fromRGBO(0, 0, 0, 0.4),
                                                    offset: Offset(0, 1),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        
                                        // Price level
                                        if (_destinationDetails.containsKey('priceLevel') && 
                                            _destinationDetails['priceLevel'] != null)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              ..._buildPriceLevelIcons(_destinationDetails['priceLevel']),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                  
                                  // Add editorial summary directly under the title if available
                                  if (_destinationDetails.containsKey('editorialSummary') && 
                                      _destinationDetails['editorialSummary'] != null)
                                    Padding(
                                      padding: EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        _destinationDetails['editorialSummary'],
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontFamily: 'ThmanyahSans',
                                          color: Colors.white,
                                          height: 1.3,
                                          shadows: [
                                            Shadow(
                                              blurRadius: 3.0,
                                              color: Color.fromRGBO(0, 0, 0, 0.5),
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Photo indicator with smoother filling animation
                          if (_photoUrls.length > 1)
                            Positioned(
                              bottom: 20,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(_photoUrls.length, (index) {
                                    // Current indicator should show progress
                                    final isActive = index == _currentPhotoIndex;
                                    
                                    return Container(
                                      margin: EdgeInsets.symmetric(horizontal: 3),
                                      // Use AnimatedContainer for smoother width transitions
                                      child: AnimatedContainer(
                                        duration: Duration(milliseconds: 300),
                                        width: isActive ? 24 : 8, // Active indicator is wider
                                        height: 8,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(4),
                                          color: isActive ? Color.fromRGBO(255, 255, 255, 0.4) : Color.fromRGBO(255, 255, 255, 0.25),
                                        ),
                                        child: isActive
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(4),
                                              child: Stack(
                                                children: [
                                                  // Background
                                                  Container(
                                                    width: double.infinity,
                                                    height: double.infinity,
                                                    color: Color.fromRGBO(255, 255, 255, 0.25),
                                                  ),
                                                  // Smoother filling progress indicator
                                                  AnimatedContainer(
                                                    duration: Duration(milliseconds: 50), // Shorter duration for smoother updates
                                                    width: 24 * _autoScrollProgress, // Scale width by progress
                                                    height: double.infinity,
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : SizedBox(), // Empty container for non-active indicators
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                        ],
                      ),
                ),
                
                // Place details with staggered animations
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        
                        // Action buttons row with animated appearance and improved styling (moved up)
                        AnimatedBuilder(
                          animation: _animationController,
                          builder: (context, child) {
                            final delay = 0.2;
                            final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                              CurvedAnimation(
                                parent: _animationController,
                                curve: Interval(delay, 1.0, curve: Curves.easeOut),
                              ),
                            );
                            
                            return Transform.translate(
                              offset: Offset(0, 20 * (1 - animation.value)),
                              child: Opacity(
                                opacity: animation.value,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      // Call button (if phone available)
                                      _buildImprovedActionButton(
                                        icon: Icons.call,
                                        label: AppLocalizations.of(context)!.call,
                                        color: Colors.blue,
                                        onTap: _callPlace,
                                        available: _destinationDetails.containsKey('phoneNumber') && 
                                                  _destinationDetails['phoneNumber'] != null,
                                      ),
                                      
                                      // Directions button
                                      _buildImprovedActionButton(
                                        icon: Icons.directions,
                                        label: AppLocalizations.of(context)!.directions,
                                        color: Colors.green,
                                        onTap: _openInGoogleMaps,
                                        available: _destination != null,
                                      ),
                                      
                                      // Website button (if website available)
                                      _buildImprovedActionButton(
                                        icon: Icons.language,
                                        label: AppLocalizations.of(context)!.website,
                                        color: Colors.purple,
                                        onTap: _openWebsite,
                                        available: _destinationDetails.containsKey('website') && 
                                                  _destinationDetails['website'] != null,
                                      ),
                                      
                                      // Share button
                                      _buildImprovedActionButton(
                                        icon: Icons.share,
                                        label: AppLocalizations.of(context)!.share,
                                        color: Colors.orange,
                                        onTap: _sharePlace,
                                        available: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }
                        ),
                        
                        // Opening hours with better styling (moved down)
                        if (_destinationDetails.containsKey('openingHours') && 
                            _destinationDetails['openingHours'] is List && 
                            (_destinationDetails['openingHours'] as List).isNotEmpty)
                          AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              final delay = 0.3;
                              final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Interval(delay, 1.0, curve: Curves.easeOut),
                                ),
                              );
                              
                              return Transform.translate(
                                offset: Offset(0, 15 * (1 - animation.value)),
                                child: Opacity(
                                  opacity: animation.value,
                                  child: Container(
                                    margin: EdgeInsets.only(bottom: 20),
                                    decoration: BoxDecoration(
                                      color: ThemeUtils.getCardColor(context),
                                      borderRadius: BorderRadius.circular(25),
                                      boxShadow: [
                                        BoxShadow(
                                          color: ThemeUtils.getCardShadowColor(context),
                                          blurRadius: 15,
                                          offset: Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Open now status with color-coded badge
                                        if (_destinationDetails.containsKey('isOpen'))
                                          Container(
                                            width: double.infinity,
                                            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                                            decoration: BoxDecoration(
                                              color: _destinationDetails['isOpen'] 
                                                ? Color.fromRGBO(76, 175, 80, 0.1) : Color.fromRGBO(244, 67, 54, 0.1),
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(25),
                                                topRight: Radius.circular(25),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.access_time_rounded, 
                                                  color: _destinationDetails['isOpen'] ? Colors.green : Colors.red,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  _destinationDetails['isOpen'] ? AppLocalizations.of(context)!.openNow : AppLocalizations.of(context)!.closedNow,
                                                  style: TextStyle(
                                                    color: _destinationDetails['isOpen'] ? Colors.green : Colors.red,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w500,
                                                    fontFamily: 'ThmanyahSans',
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        
                                        // Expandable opening hours with nicer styling
                                        Theme(
                                          data: Theme.of(context).copyWith(
                                            dividerColor: Colors.transparent,
                                          ),
                                          child: ExpansionTile(
                                            title: Text(
                                              AppLocalizations.of(context)!.openingHours,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: 'ThmanyahSans',
                                                color: Theme.of(context).textTheme.bodyLarge?.color,
                                              ),
                                            ),
                                            tilePadding: EdgeInsets.symmetric(horizontal: 16),
                                            childrenPadding: EdgeInsets.only(bottom: 16, left: 16, right: 16),
                                            expandedCrossAxisAlignment: CrossAxisAlignment.start,
                                            children: (_destinationDetails['openingHours'] as List).map<Widget>((day) {
                                              final parts = day.split(':');
                                              final dayName = parts[0];
                                              final hours = parts.length > 1 
                                                  ? parts.sublist(1).join(':').trim() 
                                                  : AppLocalizations.of(context)!.closed;
                                                  
                                              return Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                                                child: Row(
                                                  children: [
                                                    SizedBox(
                                                      width: 100,
                                                      child: Text(
                                                        dayName,
                                                        style: TextStyle(
                                                          fontFamily: 'ThmanyahSans',
                                                          fontWeight: FontWeight.w500,
                                                          color: Theme.of(context).textTheme.bodyLarge?.color,
                                                        ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        hours,
                                                        style: TextStyle(
                                                          fontFamily: 'ThmanyahSans',
                                                          color: hours == AppLocalizations.of(context)!.closed 
                                                              ? Colors.red 
                                                              : Theme.of(context).textTheme.bodyLarge?.color,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }
                          ),
                        
                        // Map title with icon and better styling
                        AnimatedBuilder(
                          animation: _animationController,
                          builder: (context, child) {
                            final delay = 0.4;
                            final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                              CurvedAnimation(
                                parent: _animationController,
                                curve: Interval(delay, 1.0, curve: Curves.easeOut),
                              ),
                            );
                            
                            return Transform.translate(
                              offset: Offset(0, 15 * (1 - animation.value)),
                              child: Opacity(
                                opacity: animation.value,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.map_outlined,
                                        color: Theme.of(context).primaryColor,
                                        size: 24,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        AppLocalizations.of(context)!.locationOnMap,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'ThmanyahSans',
                                          color: Theme.of(context).primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Map view with enhanced styling and connected address card
                SliverToBoxAdapter(
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      final delay = 0.5;
                      final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                        CurvedAnimation(
                          parent: _animationController,
                          curve: Interval(delay, 1.0, curve: Curves.easeOut),
                        ),
                      );
                      
                      return Transform.translate(
                        offset: Offset(0, 25 * (1 - animation.value)),
                        child: Opacity(
                          opacity: animation.value,
                          child: _destination != null
                            ? Container(
                                margin: EdgeInsets.symmetric(horizontal: 20),
                                child: Column(
                                  children: [
                                    // Map container
                                    Container(
                                      height: 220,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(25),
                                          topRight: Radius.circular(25),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: ThemeUtils.getCardShadowColor(context),
                                            blurRadius: 20,
                                            offset: Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(25),
                                          topRight: Radius.circular(25),
                                        ),
                                        child: Stack(
                                          children: [
                                            GoogleMap(
                                              initialCameraPosition: CameraPosition(
                                                target: _destination!,
                                                zoom: 15,
                                              ),
                                              style: Theme.of(context).brightness == Brightness.dark
                                                  ? '''
                                                    [
                                                      {
                                                        "elementType": "geometry",
                                                        "stylers": [{"color": "#242f3e"}]
                                                      },
                                                      {
                                                        "elementType": "labels.text.stroke",
                                                        "stylers": [{"color": "#242f3e"}]
                                                      },
                                                      {
                                                        "elementType": "labels.text.fill",
                                                        "stylers": [{"color": "#746855"}]
                                                      },
                                                      {
                                                        "featureType": "administrative.locality",
                                                        "elementType": "labels.text.fill",
                                                        "stylers": [{"color": "#d59563"}]
                                                      },
                                                      {
                                                        "featureType": "poi",
                                                        "elementType": "labels.text.fill",
                                                        "stylers": [{"color": "#d59563"}]
                                                      },
                                                      {
                                                        "featureType": "poi.park",
                                                        "elementType": "geometry",
                                                        "stylers": [{"color": "#263c3f"}]
                                                      },
                                                      {
                                                        "featureType": "poi.park",
                                                        "elementType": "labels.text.fill",
                                                        "stylers": [{"color": "#6b9a76"}]
                                                      },
                                                      {
                                                        "featureType": "road",
                                                        "elementType": "geometry",
                                                        "stylers": [{"color": "#38414e"}]
                                                      },
                                                      {
                                                        "featureType": "road",
                                                        "elementType": "geometry.stroke",
                                                        "stylers": [{"color": "#212a37"}]
                                                      },
                                                      {
                                                        "featureType": "road",
                                                        "elementType": "labels.text.fill",
                                                        "stylers": [{"color": "#9ca5b3"}]
                                                      },
                                                      {
                                                        "featureType": "road.highway",
                                                        "elementType": "geometry",
                                                        "stylers": [{"color": "#746855"}]
                                                      },
                                                      {
                                                        "featureType": "road.highway",
                                                        "elementType": "geometry.stroke",
                                                        "stylers": [{"color": "#1f2835"}]
                                                      },
                                                      {
                                                        "featureType": "road.highway",
                                                        "elementType": "labels.text.fill",
                                                        "stylers": [{"color": "#f3d19c"}]
                                                      },
                                                      {
                                                        "featureType": "transit",
                                                        "elementType": "geometry",
                                                        "stylers": [{"color": "#2f3948"}]
                                                      },
                                                      {
                                                        "featureType": "transit.station",
                                                        "elementType": "labels.text.fill",
                                                        "stylers": [{"color": "#d59563"}]
                                                      },
                                                      {
                                                        "featureType": "water",
                                                        "elementType": "geometry",
                                                        "stylers": [{"color": "#17263c"}]
                                                      },
                                                      {
                                                        "featureType": "water",
                                                        "elementType": "labels.text.fill",
                                                        "stylers": [{"color": "#515c6d"}]
                                                      },
                                                      {
                                                        "featureType": "water",
                                                        "elementType": "labels.text.stroke",
                                                        "stylers": [{"color": "#17263c"}]
                                                      }
                                                    ]
                                                  '''
                                                  : null,
                                              markers: _markers,
                                              polylines: _polylines,
                                              onMapCreated: _onMapCreated,
                                              myLocationEnabled: true,
                                              myLocationButtonEnabled: false,
                                              zoomControlsEnabled: false,
                                              mapToolbarEnabled: false,
                                            ),
                                            
                                            // Add a subtle gradient at the bottom to help the address card blend better
                                            Positioned(
                                              bottom: 0,
                                              left: 0,
                                              right: 0,
                                              height: 25,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Colors.transparent,
                                                      ThemeUtils.getCardShadowColor(context),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    
                                    // Connected address card with attached style
                                    if (_destinationDetails.containsKey('address') && _destinationDetails['address'] != null)
                                      Container(
                                        padding: EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: ThemeUtils.getCardColor(context),
                                          borderRadius: BorderRadius.only(
                                            bottomLeft: Radius.circular(25),
                                            bottomRight: Radius.circular(25),
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: ThemeUtils.getCardShadowColor(context),
                                              blurRadius: 10,
                                              offset: Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding: EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: Theme.of(context).primaryColor.withAlpha(25),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.location_on,
                                                size: 22,
                                                color: Theme.of(context).primaryColor,
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    AppLocalizations.of(context)!.address,
                                                    style: TextStyle(
                                                      fontFamily: 'ThmanyahSans',
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.bold,
                                                      color: ThemeUtils.getSecondaryTextColor(context),
                                                    ),
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    _destinationDetails['address'],
                                                    style: TextStyle(
                                                      fontFamily: 'ThmanyahSans',
                                                      fontSize: 15,
                                                      height: 1.4,
                                                      color: Theme.of(context).textTheme.bodyLarge?.color,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            : Container(
                                height: 200,
                                margin: EdgeInsets.symmetric(horizontal: 20),
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColor(context),
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.location_off,
                                        color: ThemeUtils.getPlaceholderColorLight(context),
                                        size: 48,
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'الموقع غير متوفر',
                                        style: TextStyle(
                                          color: ThemeUtils.getSecondaryTextColor(context),
                                          fontSize: 16,
                                          fontFamily: 'ThmanyahSans',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ),
                      );
                    }
                  ),
                ),
                
                // Travel time information now directly follows the connected map/address card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Travel time information with updated source location display and loading indicator
                        if (_destinationDetails.containsKey('travelInfo') && 
                            _destinationDetails['travelInfo'] != null)
                          AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              final delay = 0.6; // Increased delay to show after map and address
                              final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Interval(delay, 1.0, curve: Curves.easeOut),
                                ),
                              );
                              
                              return Transform.translate(
                                offset: Offset(0, 15 * (1 - animation.value)),
                                child: Opacity(
                                  opacity: animation.value,
                                  child: Stack(
                                    children: [
                                      InkWell( // Add InkWell here to make the entire container clickable
                                        onTap: () {
                                          _showTransportModeBottomSheet();
                                        },
                                        borderRadius: BorderRadius.circular(25), // Match the container's border radius
                                        child: Container(
                                          margin: EdgeInsets.only(bottom: 16),
                                          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                          decoration: BoxDecoration(
                                            color: Color.fromRGBO(33, 150, 243, 0.08),
                                            borderRadius: BorderRadius.circular(25),
                                            border: Border.all(
                                              color: Color.fromRGBO(33, 150, 243, 0.2),
                                              width: 1,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(
                                                    _getTravelModeIcon(_destinationDetails['travelInfo']['mode'] ?? 'driving'),
                                                    color: Colors.blue,
                                                    size: 22,
                                                  ),
                                                  SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          _buildTravelTimeText(_destinationDetails['travelInfo'], context),
                                                          style: TextStyle(
                                                            fontFamily: 'ThmanyahSans',
                                                            fontSize: 15,
                                                            fontWeight: FontWeight.w500,
                                                            color: Colors.blue[700],
                                                          ),
                                                        ),
                                                        if (_destinationDetails['travelInfo'].containsKey('distance'))
                                                          Text(
                                                            AppLocalizations.of(context)!.distanceLabel(_destinationDetails['travelInfo']['distance']['text']),
                                                            style: TextStyle(
                                                              fontFamily: 'ThmanyahSans',
                                                              fontSize: 13,
                                                              color: ThemeUtils.getSecondaryTextColor(context),
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                  _buildChangeTransportButton(),
                                                ],
                                              ),
                                              // Add location source
                                              if (_destinationDetails['travelInfo'].containsKey('fromLocation'))
                                                Padding(
                                                  padding: const EdgeInsets.only(top: 8.0),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.location_city,
                                                        color: ThemeUtils.getSecondaryTextColor(context),
                                                        size: 16,
                                                      ),
                                                      SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          AppLocalizations.of(context)!.fromLocation(_destinationDetails['travelInfo']['fromLocation']),
                                                          style: TextStyle(
                                                            fontFamily: 'ThmanyahSans',
                                                            fontSize: 13,
                                                            color: ThemeUtils.getSecondaryTextColor(context),
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      
                                      // Add overlay loading indicator specifically for travel time updates
                                      if (_isLoadingTravelTime)
                                        Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: ThemeUtils.getCardColor(context).withAlpha(179),
                                              borderRadius: BorderRadius.circular(25),
                                            ),
                                            child: Center(
                                              child: Padding(
                                                padding: const EdgeInsets.all(16.0),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child: CircularProgressIndicator(
                                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                                        strokeWidth: 2.5,
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    Text(
                                                      'تحديث وقت السفر...',
                                                      style: TextStyle(
                                                        fontFamily: 'ThmanyahSans',
                                                        fontSize: 14,
                                                        color: Colors.blue[700],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }
                          ),
                        if (!_destinationDetails.containsKey('travelInfo') || _destinationDetails['travelInfo'] == null)
                          AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              final delay = 0.6;
                              final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Interval(delay, 1.0, curve: Curves.easeOut),
                                ),
                              );
                              
                              return Transform.translate(
                                offset: Offset(0, 15 * (1 - animation.value)),
                                child: Opacity(
                                  opacity: animation.value,
                                  child: Stack(
                                    children: [
                                      InkWell( // Add InkWell here too for consistency
                                        onTap: () {
                                          _showTransportModeBottomSheet();
                                        },
                                        borderRadius: BorderRadius.circular(25), // Match the container's border radius
                                        child: Container(
                                          margin: EdgeInsets.only(bottom: 16),
                                          padding: EdgeInsets.all(20),
                                          decoration: BoxDecoration(
                                            color: ThemeUtils.getPlaceholderColor(context),
                                            borderRadius: BorderRadius.circular(25),
                                            border: Border.all(
                                              color: ThemeUtils.getBorderColor(context),
                                              width: 1,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              AppLocalizations.of(context)!.travelInfoNotAvailable,
                                              style: TextStyle(
                                                fontFamily: 'ThmanyahSans',
                                                fontSize: 14,
                                                color: ThemeUtils.getSecondaryTextColor(context),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      
                                      // Add overlay loading indicator for the no travel info case
                                      if (_isLoadingTravelTime)
                                        Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).scaffoldBackgroundColor.withAlpha(179),
                                              borderRadius: BorderRadius.circular(25),
                                            ),
                                            child: Center(
                                              child: Padding(
                                                padding: const EdgeInsets.all(16.0),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child: CircularProgressIndicator(
                                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                                        strokeWidth: 2.5,
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    Text(
                                                      'تحديث وقت السفر...',
                                                      style: TextStyle(
                                                        fontFamily: 'ThmanyahSans',
                                                        fontSize: 14,
                                                        color: Colors.blue[700],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }
                          ),
                      ],
                    ),
                  ),
                ),
                
                // Special attributes with improved layout
                if (_destinationDetails.containsKey('attributes') && 
                    _destinationDetails['attributes'] is Map &&
                    (_destinationDetails['attributes'] as Map).isNotEmpty)
                  SliverToBoxAdapter(
                    child: AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        final delay = 0.7;
                        final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                          CurvedAnimation(
                            parent: _animationController,
                            curve: Interval(delay, 1.0, curve: Curves.easeOut),
                          ),
                        );
                        
                        return Transform.translate(
                          offset: Offset(0, 20 * (1 - animation.value)),
                          child: Opacity(
                            opacity: animation.value,
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16.0),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.featured_play_list_outlined,
                                          color: Theme.of(context).primaryColor,
                                          size: 22,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          AppLocalizations.of(context)!.additionalInformation,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'ThmanyahSans',
                                            color: Theme.of(context).primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: ThemeUtils.getCardColor(context),
                                      borderRadius: BorderRadius.circular(25),
                                      boxShadow: [
                                        BoxShadow(
                                          color: ThemeUtils.getCardShadowColor(context),
                                          blurRadius: 10,
                                          offset: Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: _buildImprovedAttributeChips(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                    ),
                  ),
                
                // Reviews section with card layout and added rating header
                if (_destinationDetails.containsKey('reviews') && 
                    _destinationDetails['reviews'] is List && 
                    (_destinationDetails['reviews'] as List).isNotEmpty)
                  SliverToBoxAdapter(
                    child: AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        final delay = 0.8;
                        final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                          CurvedAnimation(
                            parent: _animationController,
                            curve: Interval(delay, 1.0, curve: Curves.easeOut),
                          ),
                        );
                        
                        return Transform.translate(
                          offset: Offset(0, 20 * (1 - animation.value)),
                          child: Opacity(
                            opacity: animation.value,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Enhanced header with rating information
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        color: Colors.amber,
                                        size: 24,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        AppLocalizations.of(context)!.ratingsSection,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'ThmanyahSans',
                                          color: Theme.of(context).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  // Add rating summary box below the section header
                                  if (_destinationDetails.containsKey('rating') && _destinationDetails['rating'] != null)
                                    Container(
                                      margin: EdgeInsets.only(top: 12, bottom: 16),
                                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                      decoration: BoxDecoration(
                                        color: Color.fromRGBO(255, 193, 7, 0.1),
                                        borderRadius: BorderRadius.circular(25),
                                        border: Border.all(
                                          color: Color.fromRGBO(255, 193, 7, 0.3),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          // Rating value with larger font
                                          Container(
                                            padding: EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: Color.fromRGBO(255, 193, 7, 0.15),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Text(
                                              '${_destinationDetails['rating']}',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.amber[800],
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 14),
                                          
                                          // Rating bar and count in column
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    RatingBarIndicator(
                                                      rating: _destinationDetails['rating'].toDouble(),
                                                      itemBuilder: (context, index) => Icon(
                                                        Icons.star_rounded,
                                                        color: Colors.amber,
                                                      ),
                                                      unratedColor: Color.fromRGBO(255, 193, 7, 0.3),
                                                      itemCount: 5,
                                                      itemSize: 20.0,
                                                    ),
                                                  ],
                                                ),
                                                if (_destinationDetails.containsKey('userRatingsTotal') && 
                                                    _destinationDetails['userRatingsTotal'] != null)
                                                  Padding(
                                                    padding: const EdgeInsets.only(top: 5.0),
                                                    child: Text(
                                                      AppLocalizations.of(context)!.ratingsCount(_destinationDetails['userRatingsTotal']),
                                                      style: TextStyle(
                                                        color: ThemeUtils.getSecondaryTextColor(context),
                                                        fontSize: 14,
                                                        fontFamily: 'ThmanyahSans',
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  
                                  ..._buildImprovedReviewsList(),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                    ),
                  ),
                
                // Create a standalone reviews section when no reviews exist but rating exists
                if ((!_destinationDetails.containsKey('reviews') || 
                    _destinationDetails['reviews'] is! List || 
                    (_destinationDetails['reviews'] as List).isEmpty) && 
                    _destinationDetails.containsKey('rating') && 
                    _destinationDetails['rating'] != null)
                  SliverToBoxAdapter(
                    child: AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        final delay = 0.8;
                        final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                          CurvedAnimation(
                            parent: _animationController,
                            curve: Interval(delay, 1.0, curve: Curves.easeOut),
                          ),
                        );
                        
                        return Transform.translate(
                          offset: Offset(0, 20 * (1 - animation.value)),
                          child: Opacity(
                            opacity: animation.value,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Section header
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        color: Colors.amber,
                                        size: 24,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        AppLocalizations.of(context)!.ratingsSection,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'ThmanyahSans',
                                          color: Theme.of(context).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  // Rating summary box
                                  Container(
                                    margin: EdgeInsets.only(top: 12, bottom: 16),
                                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: Color.fromRGBO(255, 193, 7, 0.1),
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color: Color.fromRGBO(255, 193, 7, 0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Rating value with larger font
                                        Container(
                                          padding: EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Color.fromRGBO(255, 193, 7, 0.15),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '${_destinationDetails['rating']}',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.amber[800],
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 14),
                                        
                                        // Rating bar and count in column
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  RatingBarIndicator(
                                                    rating: _destinationDetails['rating'].toDouble(),
                                                    itemBuilder: (context, index) => Icon(
                                                      Icons.star_rounded,
                                                      color: Colors.amber,
                                                    ),
                                                    unratedColor: Color.fromRGBO(255, 193, 7, 0.3),
                                                    itemCount: 5,
                                                    itemSize: 20.0,
                                                  ),
                                                ],
                                              ),
                                              if (_destinationDetails.containsKey('userRatingsTotal') && 
                                                  _destinationDetails['userRatingsTotal'] != null)
                                                Padding(
                                                  padding: const EdgeInsets.only(top: 5.0),
                                                  child: Text(
                                                    AppLocalizations.of(context)!.ratingsCount(_destinationDetails['userRatingsTotal']),
                                                    style: TextStyle(
                                                      color: ThemeUtils.getSecondaryTextColor(context),
                                                      fontSize: 14,
                                                      fontFamily: 'ThmanyahSans',
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  // No reviews message
                                  Container(
                                    padding: EdgeInsets.all(25),
                                    decoration: BoxDecoration(
                                      color: ThemeUtils.getPlaceholderColor(context),
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.rate_review_outlined,
                                            color: ThemeUtils.getPlaceholderColorLight(context),
                                            size: 48,
                                          ),
                                          SizedBox(height: 16),
                                          Text(
                                            AppLocalizations.of(context)!.noReviewsAvailable,
                                            style: TextStyle(
                                              color: ThemeUtils.getSecondaryTextColor(context),
                                              fontFamily: 'ThmanyahSans',
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                    ),
                  ),
                
                // Bottom padding for scrolling
                SliverToBoxAdapter(
                  child: SizedBox(height: 100), // Space for the tab bar
                ),
              ],
            ),
    );
  }
  
  Widget _buildImprovedActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required bool available,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: available ? onTap : () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.notAvailableWith(label)),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: available ? color.withAlpha(25) : ThemeUtils.getPlaceholderColor(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon, 
                    color: available ? color : ThemeUtils.getSecondaryTextColor(context),
                    size: 22,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'ThmanyahSans',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: available ? Theme.of(context).textTheme.bodyLarge?.color : ThemeUtils.getSecondaryTextColor(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Add the missing _buildBackButton method
  
  String _getLocalizedPlaceType(String type) {
    final l10n = AppLocalizations.of(context)!;
    
    // Map common place types to localized strings
    final typeMap = {
      'restaurant': l10n.placeTypeRestaurant,
      'cafe': l10n.placeTypeCafe,
      'bar': l10n.placeTypeBar,
      'food': l10n.placeTypeRestaurant,
      'tourist_attraction': l10n.placeTypeTouristAttraction,
      'landmark': l10n.placeTypeLandmark,
      'point_of_interest': l10n.placeTypePointOfInterest,
      'store': l10n.placeTypeStore,
      'shopping_mall': l10n.placeTypeShoppingMall,
      'lodging': l10n.placeTypeHotel,
      'museum': l10n.placeTypeMuseum,
      'park': l10n.placeTypePark,
      'mosque': l10n.placeTypeMosque,
      'stadium': l10n.placeTypeStadium,
      'gym': l10n.placeTypeGym,
      'beauty_salon': l10n.placeTypeSalon,
      'establishment': l10n.placeTypeDestination,
      'health': l10n.placeTypeHospital,
      'bakery': l10n.placeTypeBakery,
      'supermarket': l10n.placeTypeSupermarket,
      'gas_station': l10n.placeTypeStore,
      'atm': l10n.placeTypeStore,
      'pharmacy': l10n.placeTypePharmacy,
      'doctor': l10n.placeTypeHospital,
      'hospital': l10n.placeTypeHospital,
      'school': l10n.placeTypeSchool,
      'university': l10n.placeTypeUniversity,
      'library': l10n.placeTypeLibrary,
      'book_store': l10n.placeTypeStore,
      'clothing_store': l10n.placeTypeClothing,
      'movie_theater': l10n.placeTypeCinema,
      'night_club': l10n.placeTypeEntertainment,
      'amusement_park': l10n.placeTypeEntertainment,
      'zoo': l10n.placeTypeEntertainment,
      'aquarium': l10n.placeTypeEntertainment,
      'art_gallery': l10n.placeTypeArtGallery,
      'beach': l10n.placeTypePark,
      'campground': l10n.placeTypePark,
      'rv_park': l10n.placeTypePark,
    };
    
    return typeMap[type] ?? type;
  }

  List<Widget> _buildImprovedAttributeChips() {
    final attributes = _destinationDetails['attributes'] as Map;
    final List<Widget> chips = [];
    final l10n = AppLocalizations.of(context)!;
    
    // Map attribute keys to readable localized names
    final Map<String, String> attributeNames = {
      'dineIn': l10n.dineIn,
      'takeout': l10n.takeout,
      'delivery': l10n.delivery,
      'curbsidePickup': l10n.curbsidePickup,
      'reservable': l10n.reservable,
      'servesBreakfast': l10n.servesBreakfast,
      'servesLunch': l10n.servesLunch,
      'servesDinner': l10n.servesDinner,
      'servesBeer': l10n.servesBeer,
      'servesWine': l10n.servesWine,
      'servesBrunch': l10n.servesBrunch,
      'servesVegetarianFood': l10n.servesVegetarianFood,
      'outdoorSeating': l10n.outdoorSeating,
      'liveMusic': l10n.liveMusic,
      'menuForChildren': l10n.menuForChildren,
      'servesCocktails': l10n.servesCocktails,
      'servesDessert': l10n.servesDessert,
      'servesCoffee': l10n.servesCoffee,
      'goodForChildren': l10n.goodForChildren,
      'allowsDogs': l10n.allowsDogs,
      'restroom': l10n.restroom,
      'goodForGroups': l10n.goodForGroups,
      'goodForWatchingSports': l10n.goodForWatchingSports,
      'paymentOptions': l10n.paymentOptions,
      'parkingOptions': l10n.parkingOptions,
      'accessibilityOptions': l10n.accessibilityOptions,
      'wheelchairAccessibleEntrance': l10n.accessibilityOptions,
      'wheelchairAccessibleParking': l10n.accessibilityOptions,
      'wheelchairAccessibleRestroom': l10n.accessibilityOptions,
    };
    
    attributes.forEach((key, value) {
      // Skip empty or null values
      if (value == null || (value is String && value.isEmpty)) {
        return;
      }
      
      // Skip complex objects, we'll handle accessibility options separately
      if (value is Map || value is List) {
        return;
      }
      
      // Only show boolean attributes that are true
      if (value is bool && !value) {
        return;
      }
      
      // Get display name for the attribute
      final displayName = attributeNames[key] ?? key;
      final attributeIcon = _getAttributeIcon(key);
      
      chips.add(
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withAlpha(18),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: Theme.of(context).primaryColor.withAlpha(38),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (attributeIcon != null) ...[
                attributeIcon,
                SizedBox(width: 6),
              ],
              Text(
                displayName,
                style: TextStyle(
                  fontFamily: 'ThmanyahSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).primaryColor.withAlpha(204),
                ),
              ),
            ],
          ),
        ),
      );
    });
    
    // Handle accessibility options with special styling
    if (attributes.containsKey('accessibilityOptions') && 
        attributes['accessibilityOptions'] is Map) {
      final accessibilityOptions = attributes['accessibilityOptions'] as Map;
      
      accessibilityOptions.forEach((key, value) {
        if (value is bool && value) {
          final displayName = attributeNames[key] ?? key;
          
          chips.add(
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Color.fromRGBO(33, 150, 243, 0.07),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: Color.fromRGBO(33, 150, 243, 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.accessible, size: 16, color: Colors.blue),
                  SizedBox(width: 6),
                  Text(
                    displayName,
                    style: TextStyle(
                      fontFamily: 'ThmanyahSans',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue[700],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      });
    }
    
    return chips;
  }
  
  // Get appropriate icon for each attribute
  Widget? _getAttributeIcon(String attributeKey) {
    final iconMap = {
      'dineIn': Icons.restaurant,
      'takeout': Icons.takeout_dining,
      'delivery': Icons.delivery_dining,
      'reservable': Icons.book_online,
      'servesBreakfast': Icons.free_breakfast,
      'servesLunch': Icons.lunch_dining,
      'servesDinner': Icons.dinner_dining,
      'servesBeer': Icons.sports_bar,
      'servesWine': Icons.wine_bar,
      'servesVegetarianFood': Icons.eco,
      'outdoorSeating': Icons.deck,
      'liveMusic': Icons.music_note,
      'goodForChildren': Icons.child_care,
    };
    
    final iconData = iconMap[attributeKey];
    if (iconData != null) {
      return Icon(iconData, size: 16);
    }
    return null;
  }

  List<Widget> _buildImprovedReviewsList() {
    if (!_destinationDetails.containsKey('reviews') || 
        _destinationDetails['reviews'] is! List || 
        (_destinationDetails['reviews'] as List).isEmpty) {
      return [
        Container(
          padding: EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: ThemeUtils.getPlaceholderColor(context),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  color: ThemeUtils.getPlaceholderColorLight(context),
                  size: 48,
                ),
                SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.noReviewsAvailable,
                  style: TextStyle(
                    color: ThemeUtils.getSecondaryTextColor(context),
                    fontFamily: 'ThmanyahSans',
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        )
      ];
    }
    
    final reviews = _destinationDetails['reviews'] as List;
    return reviews.map<Widget>((review) {
      return Container(
        margin: EdgeInsets.only(bottom: 20.0),
        decoration: BoxDecoration(
          color: ThemeUtils.getCardColor(context),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: ThemeUtils.getCardShadowColor(context),
              blurRadius: 15,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Review header with improved layout
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ThemeUtils.getPlaceholderColor(context),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Row(
                children: [
                  // User avatar with decoration
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: ThemeUtils.getCardShadowColor(context),
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      backgroundImage: review['authorPhotoUrl'] != null
                        ? NetworkImage(review['authorPhotoUrl'])
                        : null,
                      backgroundColor: review['authorPhotoUrl'] == null
                        ? Theme.of(context).primaryColor.withAlpha(51)
                        : null,
                      radius: 24,
                      child: review['authorPhotoUrl'] == null
                        ? Text(
                            review['authorName']?.substring(0, 1).toUpperCase() ?? '?',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          )
                        : null,
                    ),
                  ),
                  SizedBox(width: 16),
                  
                  // User name and rating with better spacing
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review['authorName'] ?? AppLocalizations.of(context)!.anonymousUser,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ThmanyahSans',
                            fontSize: 16,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        SizedBox(height: 5),
                        Row(
                          children: [
                            RatingBarIndicator(
                              rating: (review['rating'] ?? 0).toDouble(),
                              itemBuilder: (context, index) => Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                              ),
                              unratedColor: Color.fromRGBO(255, 193, 7, 0.2),
                              itemCount: 5,
                              itemSize: 18.0,
                            ),
                            SizedBox(width: 8),
                            if (review['time'] != null && review['time'].isNotEmpty)
                              Text(
                                review['time'],
                                style: TextStyle(
                                  color: ThemeUtils.getSecondaryTextColor(context),
                                  fontSize: 12,
                                  fontFamily: 'ThmanyahSans',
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
            
            // Review content with better styling
            if (review['text'] != null && review['text'].isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  review['text'],
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    fontFamily: 'ThmanyahSans',
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ),
          ],
        ),
      );
    }).toList();
  }
  
  // Helper function to limit string length
  int min(int a, int b) => a < b ? a : b;

  // Helper method for travel mode icon
  IconData _getTravelModeIcon(String mode) {
    switch (mode) {
      case 'walking':
        return Icons.directions_walk;
      case 'bicycling':
        return Icons.directions_bike;
      case 'transit':
        return Icons.directions_transit;
      case 'driving':
      default:
        return Icons.directions_car;
    }
  }
  
  // Build travel time text with traffic information if available
  String _buildTravelTimeText(Map<String, dynamic> travelInfo, BuildContext context) {
    if (travelInfo.containsKey('trafficText') && travelInfo['trafficText'] != null) {
      return AppLocalizations.of(context)!.arrivalTimeWithTraffic(travelInfo['trafficText']);
    } else {
      return AppLocalizations.of(context)!.arrivalTimeNormal(travelInfo['text']);
    }
  }
  
  // Button to change transport mode (removed route button)
  Widget _buildChangeTransportButton() {
    return IconButton(
      icon: Icon(Icons.swap_horiz, color: Colors.blue),
      tooltip: AppLocalizations.of(context)!.changeTransportMode,
      onPressed: () {
        _showTransportModeBottomSheet();
      },
    );
  }
  
  // Bottom sheet to select transport mode with auto-route display
  void _showTransportModeBottomSheet() {
    if (_userLocation == null || _destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.cannotCalculateTravelTime))
      );
      return;
    }
    
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context)!.selectTransportMode,
              style: TextStyle(
                fontFamily: 'ThmanyahSans',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_userAddress != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  AppLocalizations.of(context)!.fromLocation(_userAddress!),
                  style: TextStyle(
                    fontFamily: 'ThmanyahSans',
                    fontSize: 14,
                    color: ThemeUtils.getSecondaryTextColor(context),
                  ),
                ),
              ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTransportModeOption('driving', Icons.directions_car, AppLocalizations.of(context)!.car),
                _buildTransportModeOption('walking', Icons.directions_walk, AppLocalizations.of(context)!.walking),
                _buildTransportModeOption('transit', Icons.directions_transit, AppLocalizations.of(context)!.transit),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  
  // Individual transport mode option with auto-route display
  Widget _buildTransportModeOption(String mode, IconData icon, String label) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        _updateTravelTimeWithMode(mode).then((_) {
          // No need to manually call _showRouteOnMap here as it will happen automatically
          // due to the flag we set in _updateTravelTimeWithMode
        });
      },
      borderRadius: BorderRadius.circular(25),
      child: Container(
        width: 80,
        padding: EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: ThemeUtils.getPlaceholderColor(context),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 25, color: Theme.of(context).primaryColor),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'ThmanyahSans',
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // Update travel time with new transport mode
  Future<void> _updateTravelTimeWithMode(String mode) async {
    if (_userLocation == null || _destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('لا يمكن حساب وقت السفر، معلومات الموقع غير متوفرة'))
      );
      return;
    }
    
    // Use the travel time specific loading state instead of global loading
    setState(() {
      _isLoadingTravelTime = true;
    });
    
    try {
      _logger.i('Calculating travel time from ${_userLocation!.latitude},${_userLocation!.longitude} to ${_destination!.latitude},${_destination!.longitude} using mode: $mode');
      
      final result = await _destinationService.getTravelTimes(
        origin: _userLocation!,
        destinations: [_destination!],
        mode: mode,
        trafficModel: mode == 'driving',
      );
      
      if (result['status'] == 'OK' && mounted) {
        final element = result['rows'][0]['elements'][0];
        
        if (element['status'] == 'OK') {
          setState(() {
            _destinationDetails['travelInfo'] = {
              'text': element['duration']['text'],
              'value': element['duration']['value'],
              'trafficText': element.containsKey('duration_in_traffic') ? 
                element['duration_in_traffic']['text'] : null,
              'trafficValue': element.containsKey('duration_in_traffic') ? 
                element['duration_in_traffic']['value'] : null,
              'distance': {
                'text': element['distance']['text'],
                'value': element['distance']['value']
              },
              'mode': mode,
              'fromLocation': _userAddress, // Add the location name
            };
            _isLoadingTravelTime = false;
            
            // Set flag to show route when ready
            _shouldShowRouteWhenMapIsReady = true;
          });
          
          // Show route on map right away if map is ready
          if (_mapController != null) {
            _showRouteOnMap();
          }
          
          return;
        }
      }
      
      // Failed to update
      if (mounted) {
        setState(() {
          _isLoadingTravelTime = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('معلومات السفر غير متوفرة'))
        );
      }
    } catch (e) {
      _logger.e('Error updating travel time: $e');
      
      if (mounted) {
        setState(() {
          _isLoadingTravelTime = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('معلومات السفر غير متوفرة'))
        );
      }
    }
  }
  
  // Add route visualization methods
  Future<void> _showRouteOnMap() async {
    if (_userLocation == null || _destination == null || _mapController == null) {
      _logger.w('Cannot show route: missing location or map controller');
      return;
    }
    
    try {
      _logger.i('Showing route on map');
      final directionsData = await _destinationService.getDirections(
        origin: _userLocation!, 
        destination: _destination!,
        mode: _destinationDetails['travelInfo']?['mode'] ?? 'driving',
      );
      
      if (directionsData['status'] == 'OK') {
        // Extract route points
        final route = directionsData['routes'][0];
        
        // Decode polyline
        final points = _decodePolyline(route['overview_polyline']['points']);
        final polylineCoordinates = points.map(
          (point) => LatLng(point[0], point[1])
        ).toList();
        
        // Update UI
        if (mounted) {
          setState(() {
            // Create polyline
            _polylines.clear();
            _polylines.add(
              Polyline(
                polylineId: PolylineId('route'),
                color: Theme.of(context).primaryColor,
                points: polylineCoordinates,
                width: 5,
              ),
            );
            
            // Add start and end markers
            _markers.clear();
            _markers.add(
              Marker(
                markerId: MarkerId('user_location'),
                position: _userLocation!,
                icon: _userLocationIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                infoWindow: InfoWindow(title: 'موقعك'),
              ),
            );
            _markers.add(
              Marker(
                markerId: MarkerId('place_location'),
                position: _destination!,
                infoWindow: InfoWindow(title: _destinationDetails['name']),
              ),
            );
            
            // Reset flag since route has been shown
            _shouldShowRouteWhenMapIsReady = false;
          });
          
          // Create bounds from the route
          LatLngBounds bounds = LatLngBounds(
            southwest: LatLng(
              route['bounds']['southwest']['lat'],
              route['bounds']['southwest']['lng'],
            ),
            northeast: LatLng(
              route['bounds']['northeast']['lat'],
              route['bounds']['northeast']['lng'],
            ),
          );
          
          // Use smaller padding for better view
          double padding = 50.0;
          
          // Adjust camera to show the route without any additional zoom
          _mapController!.animateCamera(
            CameraUpdate.newLatLngBounds(bounds, padding),
          );
          
          _logger.i('Route displayed on map');
        }
      } else {
        _logger.w('Failed to get directions: ${directionsData['status']}');
      }
    } catch (e) {
      _logger.e('Error showing route on map: $e');
    }
  }
  
  // Helper method to decode Google's polyline format
  List<List<double>> _decodePolyline(String encoded) {
    List<List<double>> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add([lat / 1e5, lng / 1e5]);
    }

    return points;
  }

  // Add new method to get the main place type for display
  String? _getMainPlaceType() {
    // First check if we have a pre-determined primary type from the API
    if (_destinationDetails.containsKey('primaryTypeDisplay') && 
        _destinationDetails['primaryTypeDisplay'] != null) {
      return _destinationDetails['primaryTypeDisplay'];
    }
    
    if (_destinationDetails.containsKey('primaryType') && 
        _destinationDetails['primaryType'] != null) {
      return _getLocalizedPlaceType(_destinationDetails['primaryType']);
    }
    
    // If no primary type, try to find the most relevant type from the types list
    if (_destinationDetails.containsKey('types') && 
        _destinationDetails['types'] is List && 
        (_destinationDetails['types'] as List).isNotEmpty) {
      
      // List of type priorities (most descriptive first)
      final typePriorities = [
        'restaurant', 'cafe', 'bar', 'bakery', 'food', 
        'tourist_attraction', 'museum', 'landmark', 'park',
        'mosque', 'church', 'temple', 'zoo', 'aquarium',
        'amusement_park', 'shopping_mall', 'store', 
        'lodging', 'school', 'university',
        'point_of_interest', 'establishment'
      ];
      
      // Try to find the first type that matches our priority list
      for (var priorityType in typePriorities) {
        if ((_destinationDetails['types'] as List).contains(priorityType)) {
          return _getLocalizedPlaceType(priorityType);
        }
      }
      
      // If no priority match, just use the first type
      return _getLocalizedPlaceType((_destinationDetails['types'] as List).first);
    }
    
    return null;
  }

  // Build price level indicator with dollar sign icons
  List<Widget> _buildPriceLevelIcons(int priceLevel) {
    List<Widget> icons = [];
    
    // Handle special case for "Free"
    if (priceLevel == 0) {
      icons.add(
        Text(
          'مجاني',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'ThmanyahSans',
            color: Color.fromRGBO(255, 255, 255, 0.9),
            shadows: [
              Shadow(
                blurRadius: 2.0,
                color: Color.fromRGBO(0, 0, 0, 0.4),
                offset: Offset(0, 1),
              ),
            ],
          ),
        )
      );
      return icons;
    }
    
    // Invalid price level
    if (priceLevel < 1 || priceLevel > 4) {
      return icons;
    }
    
    // Add appropriate number of dollar icons
    for (int i = 0; i < priceLevel; i++) {
      icons.add(
        Icon(
          Icons.attach_money,
          color: Colors.green[300],
          size: 16,
        ),
      );
    }
    
    return icons;
  }

  // Add a new method to build the loading skeleton UI
  Widget _buildLoadingPlaceholder(Size screenSize) {
    return CustomScrollView(
      physics: NeverScrollableScrollPhysics(),
      slivers: [
        // Use SecondaryAppBar for skeleton loading UI to match the actual UI
        SecondaryAppBar(
          title: 'جاري التحميل...',
          showTitle: false,
          titleOpacity: 0,
          expandedHeight: screenSize.height * 0.5,
          backgroundColor: Theme.of(context).primaryColor,
          actions: [
            SecondaryAppBarAction(
              icon: Icons.add,
              onPressed: () {}, // No action during loading
              tooltip: 'حفظ في المجموعات',
            ),
          ],
          flexibleSpaceBackground: Container(
            color: ThemeUtils.getPlaceholderColor(context),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Shimmer effect for image placeholder
                _buildShimmerPlaceholder(),
                
                // Gradient overlay at the bottom (same as actual UI)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 100,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color.fromRGBO(0, 0, 0, 0.3),
                          Color.fromRGBO(0, 0, 0, 0.7),
                        ],
                        stops: [0.6, 0.8, 1.0],
                      ),
                    ),
                  ),
                ),
                
                // Placeholder for title at bottom
                Positioned(
                  bottom: 25,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: 30,
                        width: screenSize.width * 0.6,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColorLight(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        height: 15,
                        width: screenSize.width * 0.4,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColorLight(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // The rest of the skeleton UI remains the same
        // Skeleton for action buttons
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) => 
                _buildSkeletonActionButton()
              ),
            ),
          ),
        ),
        
        // Placeholder for opening hours
        SliverToBoxAdapter(
          child: Container(
            height: 100,
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: ThemeUtils.getCardColor(context),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: ThemeUtils.getCardShadowColor(context),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Open now indicator placeholder
                Container(
                  width: double.infinity,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColor(context),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColorLight(context),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8),
                      Container(
                        width: 100,
                        height: 15,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColorLight(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Map location title placeholder
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 10),
                Container(
                  width: 150,
                  height: 18,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Map placeholder
        SliverToBoxAdapter(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Map container placeholder
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColor(context),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: ThemeUtils.getCardShadowColor(context),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getPlaceholderColorLight(context),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.map,
                        size: 30,
                        color: ThemeUtils.getSecondaryTextColor(context),
                      ),
                    ),
                  ),
                ),
                
                // Address container placeholder
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ThemeUtils.getCardColor(context),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(25),
                      bottomRight: Radius.circular(25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: ThemeUtils.getCardShadowColor(context),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColor(context),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 13,
                              width: 60,
                              decoration: BoxDecoration(
                                color: ThemeUtils.getPlaceholderColorLight(context),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            SizedBox(height: 8),
                            Container(
                              height: 15,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: ThemeUtils.getPlaceholderColorLight(context),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            SizedBox(height: 6),
                            Container(
                              height: 15,
                              width: screenSize.width * 0.5,
                              decoration: BoxDecoration(
                                color: ThemeUtils.getPlaceholderColorLight(context),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Travel time placeholder
        SliverToBoxAdapter(
          child: Container(
            margin: EdgeInsets.fromLTRB(20, 24, 20, 10),
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            height: 80,
            decoration: BoxDecoration(
              color: ThemeUtils.getPlaceholderColor(context),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: ThemeUtils.getBorderColor(context),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 15,
                        width: 150,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColorLight(context),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        height: 13,
                        width: 100,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColorLight(context),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Additional reviews placeholder
        SliverToBoxAdapter(
          child: Container(
            margin: EdgeInsets.fromLTRB(20, 24, 20, 10),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ThemeUtils.getCardColor(context),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: ThemeUtils.getCardShadowColor(context),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title placeholder
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getPlaceholderColorLight(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 10),
                    Container(
                      width: 100,
                      height: 18,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getPlaceholderColorLight(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                
                // Reviews placeholders - two items
                ...List.generate(2, (index) => 
                  Container(
                    margin: EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: ThemeUtils.getPlaceholderColorLight(context),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 16,
                                width: 120,
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColorLight(context),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                height: 10,
                                width: 100,
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColorLight(context),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                ),
              ],
            ),
          ),
        ),
        
        // Bottom padding for scrolling
        SliverToBoxAdapter(
          child: SizedBox(height: 100), // Space for the tab bar
        ),
      ],
    );
  }

  // Helper method for skeleton action button
  Widget _buildSkeletonActionButton() {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: ThemeUtils.getPlaceholderColorLight(context),
              shape: BoxShape.circle,
            ),
            width: 40,
            height: 40,
          ),
          SizedBox(height: 6),
          Container(
            width: 40,
            height: 13,
            decoration: BoxDecoration(
              color: ThemeUtils.getPlaceholderColorLight(context),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
  
  // Shimmer effect placeholder for images
  Widget _buildShimmerPlaceholder() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          colors: isDark 
            ? [Color(0xFF424242), Color(0xFF616161), Color(0xFF424242)]
            : [Color(0xFFE0E0E0), Color(0xFFF5F5F5), Color(0xFFE0E0E0)],
          stops: [0.1, 0.5, 0.9],
          begin: Alignment(-1.0, -0.5),
          end: Alignment(1.0, 0.5),
          tileMode: TileMode.clamp,
        ).createShader(bounds);
      },
      child: Container(
        color: ThemeUtils.getCardColor(context),
      ),
    );
  }

  // create a custom 'you are here' marker
  Future<void> _createUserLocationIcon() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = 40.0; // increased to match destination marker
    final radius = size/2;
    final center = Offset(radius, radius);

    // outer blue circle
    final outer = Paint()..color = Colors.blue.shade700..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, outer);
    // white border
    final border = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 4;
    canvas.drawCircle(center, radius-2, border);
    // inner white core
    final inner = Paint()..color = Colors.white..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius-8, inner);
    // person icon
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.person.codePoint),
        style: TextStyle(
          fontFamily: Icons.person.fontFamily,
          package: Icons.person.fontPackage,
          fontSize: 24,
          color: Colors.blue.shade700,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(center.dx-tp.width/2, center.dy-tp.height/2));

    final pic = recorder.endRecording();
    final img = await pic.toImage(size.toInt(), size.toInt());
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    if (bd != null) {
      _userLocationIcon = BitmapDescriptor.bytes(bd.buffer.asUint8List());
    }
  }
}