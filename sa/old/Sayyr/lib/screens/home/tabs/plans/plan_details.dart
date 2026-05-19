import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/models/plan.dart';
import 'package:sayyr/screens/home/destination_details.dart';
import 'package:sayyr/services/plans_service.dart';
import 'package:sayyr/services/user_service.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:sayyr/widgets/bottom_menu.dart';
import 'package:sayyr/app/router.dart';
import 'package:sayyr/services/location_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/widgets/search_sheet.dart';
import 'package:sayyr/widgets/route_map.dart';
import 'package:sayyr/widgets/destination_timeline.dart';
import 'package:url_launcher/url_launcher.dart';

class PlanDetailsPage extends StatefulWidget {
  final Plan plan;

  const PlanDetailsPage({
    super.key,
    required this.plan,
  });

  @override
  State<PlanDetailsPage> createState() => _PlanDetailsPageState();
}

class _PlanDetailsPageState extends State<PlanDetailsPage> with TickerProviderStateMixin {
  // Add constant for maximum number of destinations
  static const int _maxDestinations = 5;
  
  late Plan _plan;
  late Plan _originalPlan; // Store the original plan for cancellation
  LatLng? _userLocation;
  String? _userAddress;
  String? _userNeighborhood;
  final LocationService _locationService = LocationService();
  final UserService _userService = UserService(); // Add UserService
  bool _isLoadingLocation = true;
  bool _isEditingMode = false;
  
  // Add user info variables
  String? _userName;
  String? _userProfileUrl;
  bool _isLoadingUserInfo = true;
  
// Track which item is being dragged
// Track potential drop target
  bool _isAnimationsInitialized = false; // Flag to track if animations were initialized
  // Add new flag to track first load completion for more refined UI transitions
  bool _hasCompletedFirstLoad = false;
  
  // Route information for the timeline
  List<Map<String, String>> _routeLegInfo = [];
  bool _isRouteInfoLoading = true;
  
  // Controllers for jiggle animation
  late final List<AnimationController> _animationControllers = [];
  late final List<Animation<double>> _rotationAnimations = [];

  // Add controller and flag for scroll-based title visibility
  late final ScrollController _scrollController;
  bool _showAppBarTitle = false;
  double _appBarTitleOpacity = 0.0; // Add opacity control like in collection details

  @override
  void initState() {
    super.initState();
    _plan = widget.plan;
    _originalPlan = widget.plan; // Store the original plan
    // Initialize scroll controller
    _scrollController = ScrollController()..addListener(_onScroll);
    
    // Fetch location after build completes to avoid jank
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getUserLocation();
      _loadUserInfo(); // Add call to load user info
    });
  }
  
  @override
  void dispose() {
    // Dispose scroll controller
    _scrollController.dispose();
    // Dispose all animation controllers
    for (final controller in _animationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Add method to load user profile information
  Future<void> _loadUserInfo() async {
    try {
      final name = await _userService.getName();
      final profileUrl = await _userService.getProfileImageUrl();
      
      // Add mounted check before calling setState
      if (!mounted) return;
      setState(() {
        _userName = name;
        _userProfileUrl = profileUrl;
        _isLoadingUserInfo = false;
      });
    } catch (e) {
      debugPrint('Error loading user info: $e');
      // Optionally handle error state, checking mounted if using context/setState
      if (mounted) {
        setState(() {
          _isLoadingUserInfo = false;
        });
      }
    }
  }

  // Setup animation controllers for each destination card - now lazy-loaded
  void _setupAnimations() {
    if (_isAnimationsInitialized) return; // Skip if already initialized
    
    // Clear previous animations if any
    for (final controller in _animationControllers) {
      controller.dispose();
    }
    _animationControllers.clear();
    _rotationAnimations.clear();
    
    // Create new animations for current destinations
    for (int i = 0; i < _plan.destinations.length; i++) {
      final controller = AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      );
      
      // Create a rotation animation that goes back and forth
      final rotationAnimation = Tween<double>(
        begin: -0.02,
        end: 0.02,
      ).animate(
        CurvedAnimation(
          parent: controller,
          curve: Curves.easeInOut,
        ),
      );
      
      _animationControllers.add(controller);
      _rotationAnimations.add(rotationAnimation);
    }
    
    _isAnimationsInitialized = true;
    
    // Start animations with small staggered delay only after being fully initialized
    if (_isEditingMode) {
      for (int i = 0; i < _animationControllers.length; i++) {
        Future.delayed(Duration(milliseconds: i * 50), () {
          if (mounted && _isEditingMode) {
            _animationControllers[i].repeat(reverse: true);
          }
        });
      }
    }
  }

  Future<void> _getUserLocation() async {
    try {
      final locationData = await _locationService.getCurrentLocation();
      if (mounted) {
        setState(() {
          _userLocation = locationData != null ? 
              locationData['latLng'] as LatLng? : null;
          _userAddress = locationData != null ? 
              locationData['address'] as String? : null;
          _userNeighborhood = locationData != null ? 
              locationData['neighborhood'] as String? : null;
          _isLoadingLocation = false;
          _hasCompletedFirstLoad = true; // Mark first load as complete
          // Stop route info spinner when fewer than two destinations
          if (_plan.destinations.length < 2) {
            _isRouteInfoLoading = false;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          _hasCompletedFirstLoad = true; // Still mark as complete even on error
          if (_plan.destinations.length < 2) {
            _isRouteInfoLoading = false;
          }
        });
      }
      debugPrint('Error getting location: $e');
    }
  }

  void _toggleEditingMode() {
    // Add haptic feedback
    HapticFeedback.mediumImpact();
    
    setState(() {
      _isEditingMode = !_isEditingMode;
      
      if (_isEditingMode) {
        // Store the current plan state before editing
        _originalPlan = _plan;
        // Only set up animations when needed
        _setupAnimations();
        
        // Start animations only after setup with staggered effect
        for (int i = 0; i < _animationControllers.length; i++) {
          Future.delayed(Duration(milliseconds: i * 70), () {  // Increased delay for more pronounced effect
            if (mounted && _isEditingMode) {
              _animationControllers[i].repeat(reverse: true);
            }
          });
        }
      } else {
        // Stop all animations when exiting edit mode
        for (final controller in _animationControllers) {
          controller.stop();
        }
        
        // Save the updated plan order with loading feedback
        final savedPlan = _plan;
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 15),
                Text(
                  l10n.saving,
                  style: TextStyle(fontFamily: 'ThmanyahSans'),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            backgroundColor: Colors.blue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: EdgeInsets.all(20),
            duration: Duration(seconds: 1),
          ),
        );
        
        PlansService.updatePlan(savedPlan).then((success) {
          if (success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      l10n.destinationOrderSaved,
                      style: TextStyle(fontFamily: 'ThmanyahSans'),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(20),
                duration: Duration(seconds: 2),
              ),
            );
          }
        });
      }
    });
  }
  
  // New method to exit editing mode without saving changes
  void _exitEditingModeWithoutSaving() {
    // Add haptic feedback
    HapticFeedback.mediumImpact();
    
    setState(() {
      // Restore the original plan before editing started
      _plan = _originalPlan;
      
      // Exit editing mode
      _isEditingMode = false;
      
      // Stop all animations
      for (final controller in _animationControllers) {
        controller.stop();
      }
    });
    
    // Show feedback that changes were discarded
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cancel_outlined, color: Colors.white),
              SizedBox(width: 10),
              Text(
                l10n.changesCancelled,
                style: TextStyle(fontFamily: 'ThmanyahSans'),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          backgroundColor: Colors.orange[800],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(20),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _moveDestination(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    
    
    setState(() {
      // This reorders the destinations
      _plan = _plan.reorderDestinations(oldIndex, newIndex);
      
      // Reset animations flag to force re-initialization of controllers
      _isAnimationsInitialized = false;
      // Re-setup animations to match the new order
      _setupAnimations();
    });
  }

  // Update scroll listener to match collection details style
  void _onScroll() {
    if (_scrollController.hasClients) {
      // Start showing title around 200px scroll position with transition
      final scrollPosition = _scrollController.offset;
      const threshold = 250.0;
      final showTitle = scrollPosition > threshold;
      
      if (showTitle != _showAppBarTitle) {
        setState(() {
          _showAppBarTitle = showTitle;
        });
      }
      
      // Add smooth fade transition between 200-250px scroll
      if (scrollPosition > 200) {
        // Calculate opacity based on scroll position in the transition zone
        final newOpacity = ((scrollPosition - 200) / 50).clamp(0.0, 1.0);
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

  // Add method to launch Google Maps directions for the full trip
  Future<void> _openDirectionsInGoogleMaps() async {
    final coords = <String>[];
    if (_userLocation != null) {
      coords.add('${_userLocation!.latitude},${_userLocation!.longitude}');
    }
    for (var dest in _plan.destinations) {
      if (dest['latitude'] != null && dest['longitude'] != null) {
        coords.add('${dest['latitude']},${dest['longitude']}');
      } else if (dest['location'] is Map<String, dynamic>) {
        coords.add('${dest['location']['lat']},${dest['location']['lng']}');
      }
    }
    if (coords.length < 2) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.notEnoughDestinationsForDirections),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final origin = coords.first;
    final destination = coords.last;
    final waypointParam = coords.length > 2
      ? '&waypoints=${coords.sublist(1, coords.length - 1).join('|')}'
      : '';
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$destination$waypointParam&travelmode=driving'
    );
    // Attempt to launch Google Maps native app first
    final appUrl = Uri.parse(
      'comgooglemaps://?saddr=$origin&daddr=$destination$waypointParam&directionsmode=driving'
    );
    if (await canLaunchUrl(appUrl)) {
      await launchUrl(appUrl, mode: LaunchMode.externalApplication);
      return;
    }
     if (await canLaunchUrl(url)) {
       await launchUrl(url, mode: LaunchMode.externalApplication);
     } else {
       throw 'Could not launch $url';
     }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: !_hasCompletedFirstLoad
        ? _buildLoadingScreen()
        : Stack(
            children: [
                // Main content with NestedScrollView
                NestedScrollView(
                  controller: _scrollController,
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    SecondaryAppBar(
                      title: _plan.name, // Show the plan title in the app bar
                      titleOpacity: _appBarTitleOpacity, // Use opacity like in collections
                      isSpecialMode: _isEditingMode,
                      specialModeName: l10n.reorderDestinations,
                      onLeadingPressed: _isEditingMode ? _exitEditingModeWithoutSaving : null,
                      onSpecialModeAction: _isEditingMode ? _toggleEditingMode : null,
                      actions: _isEditingMode ? null : [
                        SecondaryAppBarAction(
                          icon: Icons.more_vert,
                          tooltip: l10n.more,
                          onPressed: _showBottomSheetMenu,
                        ),
                      ],
                    ),
                  ],
                  body: RefreshIndicator(  // Add pull-to-refresh capability
                    onRefresh: () async {
                      await _getUserLocation();
                      await _loadUserInfo(); // Also refresh user info
                      // Re-trigger loading of route info if we have enough destinations
                      if (_plan.destinations.length >= 2) {
                        setState(() {
                          _isRouteInfoLoading = true;
                          _routeLegInfo = []; // clear old route legs on refresh
                        });
                      }
                    },
                    child: SingleChildScrollView(
                      // Update padding here - remove horizontal padding to allow header to extend fully
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // always show header, remove summary
                          _buildHeader(),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 20),
                                _buildDestinationsSection(),
                                // Add bottom padding for tab bar
                                SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Restore the editing instruction banner
                if (_isEditingMode)
                  Positioned(
                    top: kToolbarHeight + MediaQuery.of(context).padding.top,
                    left: 0,
                    right: 0,
                    child: Container(
                      color: Colors.blue.withAlpha((0.8 * 255).toInt()),
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(  // Changed to Row to add an icon
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.touch_app, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text(
                            l10n.dragToReorder,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'ThmanyahSans',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
  
  // New loading screen widget for better first-load experience
  Widget _buildLoadingScreen() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 50,
            width: 50,
            child: CircularProgressIndicator(),
          ),
          SizedBox(height: 24),
          Text(
            l10n.loadingPlanDetails,
            style: TextStyle(
              fontFamily: 'ThmanyahSans',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Updated header to match collection details style
  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context)!;
    final planColor = Colors.blue; // You could assign a color to each plan if desired
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      color: isDark 
          ? planColor.withAlpha((0.15 * 255).round())
          : planColor.withAlpha((0.1 * 255).round()),
      // Remove the negative margin that's causing the assertion error
      // margin: EdgeInsets.symmetric(horizontal: -16), // This line causes the error
      
      // Use padding to achieve the same visual effect
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 16),
          
          // Plan icon (similar to collection icon)
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: isDark
                  ? planColor.withAlpha((0.25 * 255).round())
                  : planColor.withAlpha((0.2 * 255).round()),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: planColor.withAlpha((0.3 * 255).round()),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.map_outlined,
              size: 64,
              color: planColor,
            ),
          ),
          SizedBox(height: 24),
          
          // Plan name (title)
          Text(
            _plan.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: 'ThmanyahSans',
              color: Theme.of(context).textTheme.headlineMedium?.color,
            ),
            textAlign: TextAlign.center,
          ),
          
          // User info section (like in collections)
          SizedBox(height: 12),
          _isLoadingUserInfo
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // User profile image
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark ? Colors.grey[700] : Colors.grey[300],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: _userProfileUrl != null && _userProfileUrl!.isNotEmpty
                        ? Image.network(
                            _userProfileUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => 
                              Icon(
                                Icons.person, 
                                size: 18, 
                                color: isDark ? Colors.grey[400] : Colors.grey[700],
                              ),
                          )
                        : Icon(
                            Icons.person, 
                            size: 18, 
                            color: isDark ? Colors.grey[400] : Colors.grey[700],
                          ),
                    ),
                  ),
                  SizedBox(width: 8),
                  // "By Username" text
                  Text(
                    _userName != null && _userName!.isNotEmpty
                      ? '$_userName'
                      : l10n.byUser,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(180),
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                ],
              ),
          
          // Plan summary section - like in collection details
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF2C2C2C).withAlpha(230)
                  : Colors.white.withAlpha((0.7 * 255).round()),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.05 * 255).round()),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                )
              ],
            ),
            child: Column(
              children: [
                // Destinations count
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.place_outlined, 
                      size: 18, 
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    SizedBox(width: 8),
                    Text(
                      '${_plan.destinations.length} ${_plan.destinations.length == 1 ? l10n.destination : l10n.destinations}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ThmanyahSans',
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
                
                // Show estimated time if we have route info
                if (!_isRouteInfoLoading && _routeLegInfo.isNotEmpty && _plan.destinations.length >= 2)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time, 
                          size: 18, 
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(180),
                        ),
                        SizedBox(width: 8),
                        Text(
                          _calculateTotalTime(context),
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'ThmanyahSans',
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(180),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Show estimated distance if we have route info  
                if (!_isRouteInfoLoading && _routeLegInfo.isNotEmpty && _plan.destinations.length >= 2)
                  Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.route, 
                          size: 18, 
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(180),
                        ),
                        SizedBox(width: 8),
                        Text(
                          _calculateTotalDistance(context),
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'ThmanyahSans',
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(180),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                // Add directions button as part of the summary section
                if (_plan.destinations.length >= 2)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _openDirectionsInGoogleMaps,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: planColor.withAlpha((0.5 * 255).toInt())),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.directions, size: 18, color: planColor),
                              SizedBox(width: 8),
                              Text(
                                l10n.directions,
                                style: TextStyle(
                                  fontFamily: 'ThmanyahSans',
                                  color: planColor,
                                  fontWeight: FontWeight.bold,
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
          SizedBox(height: 16),
        ],
      ),
    );
  }

  // Helper method to calculate total time from route info
  String _calculateTotalTime(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_routeLegInfo.isEmpty) return l10n.calculatingTime;
    
    // Sum up all durations from route legs
    int totalMinutes = 0;
    
    for (var leg in _routeLegInfo) {
      if (leg.containsKey('duration') && leg['duration'] != null) {
        final durationText = leg['duration'] as String;
        
        // Parse duration in different formats
        // Try parsing English format first (for testing)
        final englishHourRegex = RegExp(r'(\d+)\s*hour');
        final englishMinuteRegex = RegExp(r'(\d+)\s*min');
        
        // Then parse Arabic format
        final arabicHourRegex = RegExp(r'(\d+)\s*ساع');
        final arabicMinuteRegex = RegExp(r'(\d+)\s*دق');
        
        // Check English hour format
        final englishHourMatch = englishHourRegex.firstMatch(durationText);
        if (englishHourMatch != null && englishHourMatch.group(1) != null) {
          totalMinutes += int.parse(englishHourMatch.group(1)!) * 60;
        }
        
        // Check English minute format
        final englishMinuteMatch = englishMinuteRegex.firstMatch(durationText);
        if (englishMinuteMatch != null && englishMinuteMatch.group(1) != null) {
          totalMinutes += int.parse(englishMinuteMatch.group(1)!);
        }
        
        // Check Arabic hour format
        final arabicHourMatch = arabicHourRegex.firstMatch(durationText);
        if (arabicHourMatch != null && arabicHourMatch.group(1) != null) {
          totalMinutes += int.parse(arabicHourMatch.group(1)!) * 60;
        }
        
        // Check Arabic minute format
        final arabicMinuteMatch = arabicMinuteRegex.firstMatch(durationText);
        if (arabicMinuteMatch != null && arabicMinuteMatch.group(1) != null) {
          totalMinutes += int.parse(arabicMinuteMatch.group(1)!);
        }
        
        // If no patterns match, try to find any number followed by any text
        if (totalMinutes == 0) {
          final genericNumberRegex = RegExp(r'(\d+)');
          final allNumbers = genericNumberRegex.allMatches(durationText).map((m) => int.parse(m.group(1)!)).toList();
          
          if (allNumbers.isNotEmpty) {
            if (durationText.contains('hour') || durationText.contains('ساع')) {
              // If text contains hour/ساع, first number is hours
              totalMinutes += allNumbers[0] * 60;
              // If there's a second number, it's minutes
              if (allNumbers.length > 1) totalMinutes += allNumbers[1];
            } else {
              // Otherwise, assume it's just minutes
              totalMinutes += allNumbers[0];
            }
          }
        }
      }
    }
    
    // Format the total time using localized units
    if (totalMinutes < 60) {
      return '$totalMinutes ${totalMinutes == 1 ? l10n.unitMinute : l10n.unitMinutes}';
    } else {
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;
      if (minutes == 0) {
        return '$hours ${hours == 1 ? l10n.unitHour : l10n.unitHours}';
      } else {
        return '$hours ${hours == 1 ? l10n.unitHour : l10n.unitHours} ${l10n.and} $minutes ${l10n.unitMinute}';
      }
    }
  }
  
  // Helper method to calculate total distance from route info
  String _calculateTotalDistance(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_routeLegInfo.isEmpty) return l10n.calculatingDistance;
    
    // Parse and sum up all distances from route legs
    double totalKilometers = 0;
    
    for (var leg in _routeLegInfo) {
      if (leg.containsKey('distance') && leg['distance'] != null) {
        final distanceText = leg['distance'] as String;
        
        // Try both English and Arabic formats
        
        // Parse kilometers
        final kmRegex = RegExp(r'(\d+(?:\.\d+)?)\s*[kك][mم]');
        final kmMatch = kmRegex.firstMatch(distanceText);
        if (kmMatch != null && kmMatch.group(1) != null) {
          totalKilometers += double.parse(kmMatch.group(1)!);
        }
        
        // Parse meters (convert to km)
        final mRegex = RegExp(r'(\d+)\s*m');
        final mMatch = mRegex.firstMatch(distanceText);
        if (mMatch != null && mMatch.group(1) != null) {
          totalKilometers += int.parse(mMatch.group(1)!) / 1000;
        }
        
        // Arabic meters
        final mArabicRegex = RegExp(r'(\d+)\s*متر');
        final mArabicMatch = mArabicRegex.firstMatch(distanceText);
        if (mArabicMatch != null && mArabicMatch.group(1) != null) {
          totalKilometers += int.parse(mArabicMatch.group(1)!) / 1000;
        }
        
        // If no patterns match, try to find any number
        if (totalKilometers == 0) {
          final genericNumberRegex = RegExp(r'(\d+(?:\.\d+)?)');
          final match = genericNumberRegex.firstMatch(distanceText);
          if (match != null && match.group(1) != null) {
            // If text contains km/كم, use as kilometers, otherwise convert from meters
            if (distanceText.contains('km') || distanceText.contains('كم')) {
              totalKilometers += double.parse(match.group(1)!);
            } else {
              totalKilometers += double.parse(match.group(1)!) / 1000;
            }
          }
        }
      }
    }
    
    // Format with one decimal place if needed using localized units
    if (totalKilometers >= 10) {
      // Round to nearest integer for longer distances
      return '${totalKilometers.round()} ${l10n.unitKilometer}';
    } else {
      // Show one decimal place for shorter distances
      return '${totalKilometers.toStringAsFixed(1)} ${l10n.unitKilometer}';
    }
  }

  // Updated destinations section to use the DestinationTimeline widget
  Widget _buildDestinationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        if (_isLoadingLocation)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            ),
          )
        else ...[
          // Ensure animations are initialized before building the widget
          (() {
            _setupAnimations();
            return const SizedBox.shrink();
          })(),
          // Use the new DestinationTimeline widget
          DestinationTimeline(
            plan: _plan,
            userLocation: _userLocation,
            userAddress: _userAddress,
            userNeighborhood: _userNeighborhood,
            isEditingMode: _isEditingMode,
            routeLegInfo: _routeLegInfo,
            isRouteInfoLoading: _isRouteInfoLoading,
            onDestinationSelected: _addDestinationToList,
            onDestinationTap: _navigateToDestinationDetails,
            onReorder: _moveDestination,
            maxDestinations: _maxDestinations,
            animationControllers: _animationControllers,
            rotationAnimations: _rotationAnimations,
            onDeletePressed: (index) => _showDeleteDestinationConfirmation(index),
            onEditPressed: (index) => _changeDestination(index),
          ),
          
          // Only show map if we have at least 2 destinations for routing
          if (_plan.destinations.length >= 2)
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: RouteMap(
                key: ValueKey(_isRouteInfoLoading),
                destinations: _plan.destinations,
                height: 300,  // Use the single height parameter instead
                onRouteInfoAvailable: (routeInfo) {
                  // Add debug logging to see what's coming from the route map
                  debugPrint('Received route info: $routeInfo');
                  
                  // Update route information when it becomes available
                  setState(() {
                    _routeLegInfo = routeInfo;
                    _isRouteInfoLoading = false;
                  });
                },
              ),
            ),
        ],
      ],
    );
  }

  // Show bottom menu with actions for a destination

  // Show search sheet to replace a destination
  void _changeDestination(int index) async {
    await SearchSheet.show(
      context,
      userLocation: _userLocation,
      onDestinationSelected: (place) {
        _replaceDestination(index, place);
      },
      dismissible: true, // Changed from false to true to allow dismissal by swiping
    );
  }

  // Replace a destination at the specified index
  void _replaceDestination(int index, Map<String, dynamic> newPlace) {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isLoadingLocation = true; // Show loading indicator
    });
    
    // Prepare the place data for Firestore
    final destinationData = _prepareDestinationForFirestore(newPlace);
    
    // Create a copy of the destinations list
    final updatedDestinations = List<Map<String, dynamic>>.from(_plan.destinations);
    
    // Replace the destination at the specified index
    updatedDestinations[index] = destinationData;
    
    // Update the plan with the new destinations list
    final updatedPlan = _plan.copyWith(destinations: updatedDestinations);
    
    // Save the updated plan to Firestore
    PlansService.updatePlan(updatedPlan).then((success) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          if (success) {
            // Update local state
            _plan = updatedPlan;
            // Stop route info spinner if fewer than two destinations
            if (_plan.destinations.length < 2) {
              _isRouteInfoLoading = false;
              _routeLegInfo = [];
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.destinationChangedSuccessfully,
                  style: TextStyle(fontFamily: 'ThmanyahSans'),
                  textAlign: TextAlign.center,
                ),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(20),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.failedToChangeDestination,
                  style: TextStyle(fontFamily: 'ThmanyahSans'),
                  textAlign: TextAlign.center,
                ),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(20),
              ),
            );
          }
        });
      }
    }).catchError((error) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'خطأ: $error',
              style: TextStyle(fontFamily: 'ThmanyahSans'),
              textAlign: TextAlign.center,
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20),
          ),
        );
      }
    });
  }

  // Enhanced delete destination confirmation with more visual feedback
  void _showDeleteDestinationConfirmation(int index) {
    final l10n = AppLocalizations.of(context)!;
    final destination = _plan.destinations[index];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Column(
          children: [
            Icon(Icons.delete_forever, color: Colors.red, size: 40),
            SizedBox(height: 8),
            Text(
              l10n.deleteDestination,
              style: TextStyle(fontFamily: 'ThmanyahSans'),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(
          l10n.deleteDestinationConfirmation(destination['name'] ?? l10n.thisDestination),
          style: TextStyle(fontFamily: 'ThmanyahSans'),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel, style: TextStyle(fontFamily: 'ThmanyahSans')),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.withAlpha((0.1 * 255).toInt()),
              foregroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.of(context).pop();
              _deleteDestination(index);
            },
            child: Text(
              l10n.delete,
              style: TextStyle(
                fontFamily: 'ThmanyahSans',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        contentPadding: EdgeInsets.fromLTRB(24, 20, 24, 24),
        buttonPadding: EdgeInsets.symmetric(horizontal: 10),
      ),
    );
  }

  // Delete a destination from the plan
  void _deleteDestination(int index) {
    final l10n = AppLocalizations.of(context)!;
    final deletedDestination = _plan.destinations[index];
    
    setState(() {
      _isLoadingLocation = true; // Show loading indicator
    });
    
    // Create a new list excluding the destination at the specified index
    final updatedDestinations = List<Map<String, dynamic>>.from(_plan.destinations)
      ..removeAt(index);
    
    // Update the plan with the new destinations list
    final updatedPlan = _plan.copyWith(destinations: updatedDestinations);
    
    // Save the updated plan to Firestore
    PlansService.updatePlan(updatedPlan).then((success) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          if (success) {
            // Update local state
            _plan = updatedPlan;
            // Stop route info spinner if fewer than two destinations
            if (_plan.destinations.length < 2) {
              _isRouteInfoLoading = false;
              _routeLegInfo = [];
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.destinationDeleted(deletedDestination['name'] ?? l10n.theDestination),
                  style: TextStyle(fontFamily: 'ThmanyahSans'),
                  textAlign: TextAlign.center,
                ),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(20),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.failedToDeleteDestination,
                  style: TextStyle(fontFamily: 'ThmanyahSans'),
                  textAlign: TextAlign.center,
                ),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(20),
              ),
            );
          }
        });
      }
    }).catchError((error) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.error}: $error',
              style: TextStyle(fontFamily: 'ThmanyahSans'),
              textAlign: TextAlign.center,
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20),
          ),
        );
      }
    });
  }

  void _addDestinationToList(Map<String, dynamic> place) {
    final l10n = AppLocalizations.of(context)!;
    // Check if we've reached the maximum number of destinations
    if (_plan.destinations.length >= _maxDestinations) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.cannotAddMoreDestinations(_maxDestinations),
            style: TextStyle(fontFamily: 'ThmanyahSans'),
            textAlign: TextAlign.center,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(20),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Show loading indicator
    setState(() {
      _isLoadingLocation = true; // Reuse loading state to show progress
    });

    // Prepare the place data for Firestore
    final destinationData = _prepareDestinationForFirestore(place);

    // Create a new list with the existing destinations plus the new one
    final updatedDestinations = [
      ..._plan.destinations,
      destinationData,
    ];
    
    // Update the plan with the new destinations list
    final updatedPlan = _plan.copyWith(destinations: updatedDestinations);
    
    // Save the updated plan to Firestore
    PlansService.updatePlan(updatedPlan).then((success) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          if (success) {
            // Update local state if save was successful
            _plan = updatedPlan;
            // Stop route info spinner if fewer than two destinations
            if (_plan.destinations.length < 2) {
              _isRouteInfoLoading = false;
              _routeLegInfo = []; // clear any old route info
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.destinationAdded(place['name'] ?? ''),
                  style: TextStyle(fontFamily: 'ThmanyahSans'),
                  textAlign: TextAlign.center,
                ),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(20),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            // Show error message if save failed
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.failedToAddDestination,
                  style: TextStyle(fontFamily: 'ThmanyahSans'),
                  textAlign: TextAlign.center,
                ),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(20),
              ),
            );
          }
        });
      }
    }).catchError((error) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'خطأ: $error',
              style: TextStyle(fontFamily: 'ThmanyahSans'),
              textAlign: TextAlign.center,
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20),
          ),
        );
      }
    });
  }

  // Helper method to make destination data Firestore-compatible
  Map<String, dynamic> _prepareDestinationForFirestore(Map<String, dynamic> place) {
    final Map<String, dynamic> cleanPlace = Map<String, dynamic>.from(place);
    
    // Handle latLng object for Firestore compatibility
    if (place['latLng'] != null) {
      if (place['latLng'] is LatLng) {
        // It's a Google Maps LatLng object
        final latLng = place['latLng'] as LatLng;
        cleanPlace['latitude'] = latLng.latitude;
        cleanPlace['longitude'] = latLng.longitude;
      } else if (place['latLng'] is Map) {
        // It's already a Map with lat/lng keys
        final latLng = place['latLng'] as Map;
        cleanPlace['latitude'] = latLng['lat'] ?? latLng['latitude'];
        cleanPlace['longitude'] = latLng['lng'] ?? latLng['longitude'];
      }
    }
    
    // For internal use, ensure latLng is in a consistent format
    if (cleanPlace['latitude'] != null && cleanPlace['longitude'] != null) {
      cleanPlace['latLng'] = {
        'lat': cleanPlace['latitude'],
        'lng': cleanPlace['longitude']
      };
    }
    
    // Handle other potential problematic types
    cleanPlace.forEach((key, value) {
      if (value is DateTime) {
        cleanPlace[key] = value.millisecondsSinceEpoch;
      }
    });
    
    return cleanPlace;
  }

  void _showEditPlanDialog() {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: _plan.name);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          l10n.editPlan,
          style: TextStyle(fontFamily: 'ThmanyahSans'),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: l10n.planName,
                border: OutlineInputBorder(),
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel, style: TextStyle(fontFamily: 'ThmanyahSans')),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                final updatedPlan = _plan.copyWith(
                  name: nameController.text.trim(),
                );
                
                _updatePlan(updatedPlan);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.save, style: TextStyle(fontFamily: 'ThmanyahSans')),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          l10n.deletePlan,
          style: TextStyle(fontFamily: 'ThmanyahSans'),
          textAlign: TextAlign.center,
        ),
        content: Text(
          l10n.deletePlanConfirmation,
          style: TextStyle(fontFamily: 'ThmanyahSans'),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel, style: TextStyle(fontFamily: 'ThmanyahSans')),
          ),
          TextButton(
            onPressed: () {
              // Close confirmation dialog then delete using page context
              Navigator.of(context).pop();
              _deletePlan();
            },
            child: Text(
              l10n.delete,
              style: TextStyle(
                color: Colors.red,
                fontFamily: 'ThmanyahSans',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _updatePlan(Plan updatedPlan) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final success = await PlansService.updatePlan(updatedPlan);
      if (success && mounted) {
        setState(() {
          _plan = updatedPlan;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.planUpdatedSuccessfully,
              style: TextStyle(fontFamily: 'ThmanyahSans'),
              textAlign: TextAlign.center,
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: EdgeInsets.all(20),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error updating plan: $e');
    }
  }

  void _deletePlan() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await PlansService.deletePlan(_plan.id);
      if (!mounted) return;
      // Navigate back after deletion
      final appRouterState = AppRouter.of(context);
      if (appRouterState != null) {
        appRouterState.popFromCurrentTab();
      } else {
        Navigator.of(context).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.planDeletedSuccessfully,
            style: TextStyle(fontFamily: 'ThmanyahSans'),
            textAlign: TextAlign.center,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(20),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint('Error deleting plan: $e');
    }
  }

  // Add bottom menu for actions
  void _showBottomSheetMenu() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => BottomMenu(
        title: _plan.name,
        items: [
          BottomMenuItem(
            icon: Icons.edit,
            title: l10n.editPlan,
            color: Colors.blue,
            onTap: () {
              Navigator.of(context).pop();
              _showEditPlanDialog();
            },
          ),
          if (_plan.destinations.length > 1)
            BottomMenuItem(
              icon: Icons.reorder,
              title: l10n.reorderDestinations,
              color: Colors.orange,
              onTap: () {
                Navigator.of(context).pop();
                _toggleEditingMode();
              },
            ),
          BottomMenuItem(
            icon: Icons.delete_outline,
            title: l10n.deletePlan,
            color: Colors.red,
            onTap: () {
              Navigator.of(context).pop();
              _showDeleteConfirmation();
            },
          ),
        ],
      ),
    );
  }

  // Add method to navigate to destination details
  void _navigateToDestinationDetails(Map<String, dynamic> place) async {
    // Import DestinationDetailsScreen if needed
    if (!_isEditingMode) { // Only allow navigation when not in edit mode
      // Access the AppRouter state
      final navigationState = AppRouter.of(context);
      if (navigationState != null) {
        // Import the necessary screen
        final detailsScreen = DestinationDetailsScreen(
          place: place,
          userLocation: _userLocation,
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
              userLocation: _userLocation,
            ),
          ),
        );
      }
    }
  }
}