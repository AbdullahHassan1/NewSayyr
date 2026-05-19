import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/services/directions_service.dart';
import 'package:sayyr/services/location_service.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RouteMap extends StatefulWidget {
  // Make marker colors accessible to other widgets for consistency
  static const List<Color> markerColors = [
    Color(0xFF1976D2), // Blue
    Color(0xFF388E3C), // Green
    Color(0xFFF57C00), // Orange
    Color(0xFF7B1FA2), // Purple
    Color(0xFFD32F2F), // Red
  ];
  
  final List<Map<String, dynamic>> destinations;
  final double height;
  final Function(List<Map<String, String>>)? onRouteInfoAvailable; // Add callback for route info

  const RouteMap({
    super.key,
    required this.destinations,
    this.height = 300,
    this.onRouteInfoAvailable, // Callback to send route info back to parent
  });

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  // Use the static markerColors from the widget class
  static const List<Color> _markerColors = RouteMap.markerColors;
  
  final Completer<GoogleMapController> _mapController = Completer<GoogleMapController>();
  
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  DirectionsResult? _directionsResult;
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _currentDestinations = [];
  
  // Add tracking for map interaction state
  bool _isRouteDrawn = false;
  bool _isBoundsApplied = false;
  
  // Add a field to store the custom user icon
  BitmapDescriptor? _userLocationIcon;
  
  // Extract LatLng from each destination
  List<LatLng>? _getLatLngList() {
    if (widget.destinations.isEmpty) return null;
    
    List<LatLng> points = [];
    for (var place in widget.destinations) {
      if (place.containsKey('latitude') && place.containsKey('longitude')) {
        points.add(LatLng(
          double.parse(place['latitude'].toString()),
          double.parse(place['longitude'].toString()),
        ));
      } else if (place.containsKey('location') && 
                 place['location'] is Map<String, dynamic> && 
                 place['location'].containsKey('lat') && 
                 place['location'].containsKey('lng')) {
        points.add(LatLng(
          double.parse(place['location']['lat'].toString()),
          double.parse(place['location']['lng'].toString()),
        ));
      }
    }
    return points.isEmpty ? null : points;
  }

  @override
  void initState() {
    super.initState();
    _currentDestinations = widget.destinations;
    
    // Create the user location icon
    _createUserLocationIcon();
    
    // defer loading directions & markers until after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMapData();
    });
  }
  
  @override
  void didUpdateWidget(RouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Check if destinations have changed by comparing length first
    if (widget.destinations.length != _currentDestinations.length) {
      _refreshMapData();
      return;
    }
    
    // If lengths match, check if any destination has changed
    bool destinationsChanged = false;
    for (int i = 0; i < widget.destinations.length; i++) {
      final newDest = widget.destinations[i];
      final oldDest = _currentDestinations[i];
      
      // Compare key properties to detect changes
      if (newDest['name'] != oldDest['name'] || 
          _hasLocationChanged(newDest, oldDest)) {
        destinationsChanged = true;
        break;
      }
    }
    
    if (destinationsChanged) {
      _refreshMapData();
    }
  }
  
  // Helper to check if location has changed
  bool _hasLocationChanged(Map<String, dynamic> newDest, Map<String, dynamic> oldDest) {
    // Check direct lat/lng
    if (newDest['latitude'] != oldDest['latitude'] || 
        newDest['longitude'] != oldDest['longitude']) {
      return true;
    }
    
    // Check nested location object if present
    if (newDest.containsKey('location') && oldDest.containsKey('location')) {
      final newLoc = newDest['location'];
      final oldLoc = oldDest['location'];
      
      if (newLoc is Map && oldLoc is Map) {
        if (newLoc['lat'] != oldLoc['lat'] || newLoc['lng'] != oldLoc['lng']) {
          return true;
        }
      }
    }
    
    return false;
  }
  
  // Refresh map data when destinations change
  void _refreshMapData() {
    setState(() {
      _currentDestinations = widget.destinations;
      _isLoading = true;
      _errorMessage = null;
      _markers = {};
      _polylines = {};
      _directionsResult = null;
    });
    
    _loadMapData();
  }
  
  Future<void> _loadMapData() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isRouteDrawn = false;
      _isBoundsApplied = false;
    });
    
    // Try to get data with timeout
    try {
      // Create a timeout for the directions service
      final result = await Future.any([
        _fetchDirectionsData(),
        Future.delayed(Duration(seconds: 10)).then((_) => throw TimeoutException(l10n.mapServiceTakingTooLong)),
      ]);
      
      // If we got here, directions were fetched successfully
      return result;
    } on TimeoutException catch (e) {
      setState(() {
        _errorMessage = e.message ?? l10n.connectionTimeout;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = l10n.errorLoadingMap;
        _isLoading = false;
      });
      debugPrint('Error loading map data: $e');
    }
  }
  
  // New method to encapsulate the directions fetching logic
  Future<void> _fetchDirectionsData() async {
    final l10n = AppLocalizations.of(context)!;
    // Get user's current location
    LatLng? userLocation = await LocationService().getCurrentUserLocation();
    
    // If no user location, try getting from cache
    if (userLocation == null) {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('user_lat');
      final lng = prefs.getDouble('user_lng');
      
      if (lat != null && lng != null) {
        userLocation = LatLng(lat, lng);
      }
    }
    
    // Get destination points
    final destinationPoints = _getLatLngList();
    
    if (destinationPoints == null || destinationPoints.isEmpty) {
      setState(() {
        _errorMessage = l10n.noDestinationsSpecified;
        _isLoading = false;
      });
      return;
    }
    
    // Generate numbered markers with enhanced visual design
    final numberedMarkers = await _generateNumberedMarkers(
      destinationPoints.length,
      _markerColors.sublist(0, min(destinationPoints.length, _markerColors.length)),
    );
    
    // Create a list of all waypoints with user's location as the starting point
    final allWaypoints = <LatLng>[];
    
    // Add user's location as the first point if available
    if (userLocation != null) {
      allWaypoints.add(userLocation);
    }
    
    // Add all destination points
    allWaypoints.addAll(destinationPoints);
    
    // Get route if we have at least a starting point and a destination
    if (allWaypoints.length >= 2) {
      // Show intermediate progress for better user feedback
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _errorMessage = l10n.calculatingRoute;
        });
      }
      
      _directionsResult = await DirectionsService.getDirections(
        waypoints: allWaypoints,
      );
      
      if (_directionsResult != null && _directionsResult!.routes.isNotEmpty) {
        if (mounted) {
          // Update map with user location, numbered destination markers and route
          _updateMapData(userLocation, numberedMarkers);
          setState(() {
            _isRouteDrawn = true;
            _isLoading = false;
            _errorMessage = null;
          });
          
          // Send route info back to parent widget
          if (widget.onRouteInfoAvailable != null) {
            final routeInfo = _directionsResult!.routes.first.legs.map((leg) {
              return {
                'start_address': leg.startAddress,
                'end_address': leg.endAddress,
                'duration': leg.durationText,
                'distance': leg.distanceText,
              };
            }).toList();
            widget.onRouteInfoAvailable!(routeInfo);
          }
        }
      } else {
        if (mounted) {
          final l10n = AppLocalizations.of(context)!;
          setState(() {
            _errorMessage = l10n.cannotFindRoute;
            _isLoading = false;
          });
        }
      }
    } else {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _errorMessage = l10n.needTwoDestinations;
          _isLoading = false;
        });
      }
    }
  }

  // Create a custom marker with a number and color
  Future<BitmapDescriptor> _createNumberedMarker(int number, Color color) async {
    // Create a canvas for drawing the marker
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // Configuration for the marker circle
    final size = 40.0;  // Slightly larger for better visibility
    final radius = size / 2;
    final center = Offset(radius, radius);
    
    // Draw drop shadow for depth effect
    final shadowPaint = Paint()
      ..color = Colors.black.withAlpha((0.3 * 255).toInt())
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(center.translate(0, 2), radius - 1, shadowPaint);
    
    // Draw the circle background with the specified color
    final backgroundPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, backgroundPaint);
    
    // Draw a white border with inner shadow effect
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius - 1.5, borderPaint);
    
    // Add the number as text
    final textPainter = TextPainter(
      text: TextSpan(
        text: number.toString(),
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: 'ThmanyahSans',
          shadows: [
            Shadow(
              blurRadius: 1.0,
              color: Colors.black.withAlpha((0.3 * 255).toInt()),
              offset: Offset(0, 1),
            ),
          ],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    textPainter.paint(
      canvas, 
      Offset(
        center.dx - textPainter.width / 2, 
        center.dy - textPainter.height / 2,
      ),
    );
    
    // Convert canvas to image
    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    
    if (byteData == null) {
      // Fallback if custom marker creation fails
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
    
    final bytes = byteData.buffer.asUint8List();
    return BitmapDescriptor.bytes(bytes);
  }
  
  // Pre-generate numbered markers for all destinations with different colors
  Future<List<BitmapDescriptor>> _generateNumberedMarkers(
    int count,
    List<Color> colors,
  ) async {
    List<BitmapDescriptor> markers = [];
    for (int i = 0; i < count; i++) {
      // Use color from the list, repeat colors if needed
      final color = i < colors.length ? colors[i] : colors[i % colors.length];
      markers.add(await _createNumberedMarker(i + 1, color));
    }
    return markers;
  }

  // Create a custom marker for user location
  Future<void> _createUserLocationIcon() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // Configuration for the marker
    final size = 48.0;
    final radius = size / 2;
    final center = Offset(radius, radius);
    
    // Draw outer circle (blue area)
    final outerCirclePaint = Paint()
      ..color = Colors.blue.shade700
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, outerCirclePaint);
    
    // Draw white border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius - 2, borderPaint);
    
    // Draw inner circle (white core)
    final innerCirclePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 8, innerCirclePaint);
    
    // Draw person icon in center
    final textPainter = TextPainter(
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
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2,
             center.dy - textPainter.height / 2),
    );
    
    // Convert canvas to image
    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    
    if (byteData != null) {
      final bytes = byteData.buffer.asUint8List();
      setState(() {
        _userLocationIcon = BitmapDescriptor.bytes(bytes);
      });
    }
  }

  void _updateMapData(LatLng? userLocation, List<BitmapDescriptor> numberedMarkers) {
    if (_directionsResult == null || _directionsResult!.routes.isEmpty) return;
    
    final l10n = AppLocalizations.of(context)!;
    final route = _directionsResult!.routes.first;
    final destinationPoints = _getLatLngList();
    
    if (destinationPoints == null || destinationPoints.isEmpty) return;
    
    // Create markers
    final markers = <Marker>{};
    
    // User's current location as origin with custom icon
    if (userLocation != null) {
      markers.add(Marker(
        markerId: MarkerId('user_location'),
        position: userLocation,
        icon: _userLocationIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(
          title: l10n.yourCurrentLocation,
        ),
      ));
    }
    
    // Destination points with numbered markers
    for (int i = 0; i < destinationPoints.length; i++) {
      BitmapDescriptor markerIcon;
      
      // Use numbered marker if available, otherwise use default
      if (i < numberedMarkers.length) {
        markerIcon = numberedMarkers[i];
      } else {
        markerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
      }
      
      markers.add(Marker(
        markerId: MarkerId('destination_${i + 1}'),
        position: destinationPoints[i],
        icon: markerIcon,
        infoWindow: InfoWindow(
          title: widget.destinations[i]['name'] ?? l10n.destinationNumber(i + 1),
        ),
      ));
    }
    
    // Create multiple polylines with different colors for each leg
    final polylines = <Polyline>{};
    
    // Create polylines for route legs with different colors
    if (route.legs.length > 1) {
      for (int i = 0; i < route.legs.length; i++) {
        // Use the same colors as the markers or default to theme primary color
        Color polylineColor;
        if (i < _markerColors.length) {
          polylineColor = _markerColors[i];
        } else {
          polylineColor = Theme.of(context).primaryColor;
        }
        
        // Get points for this leg if available
        if (i < route.legPolylinePoints.length) {
          final legPoints = route.legPolylinePoints[i];
          
          polylines.add(Polyline(
            polylineId: PolylineId('route_leg_$i'),
            points: legPoints,
            color: polylineColor,
            width: 5,
          ));
        }
      }
    } else {
      // Fallback to single polyline if legs aren't properly segmented
      polylines.add(Polyline(
        polylineId: PolylineId('route'),
        points: route.polylinePoints,
        color: Theme.of(context).primaryColor,
        width: 5,
      ));
    }
    
    setState(() {
      _markers = markers;
      _polylines = polylines;
    });
    
    // Move camera to fit all markers
    _fitMapToAllMarkers();
  }

  // Enhanced map camera fitting with better animation
  Future<void> _fitMapToAllMarkers() async {
    if (_markers.isEmpty || !_mapController.isCompleted) return;
    
    try {
      final controller = await _mapController.future;
      
      // Get bounds for all markers
      final bounds = _boundsFromLatLngList(
        _markers.map((marker) => marker.position).toList(),
      );
      
      // Prevent excessive camera movements if bounds are already applied
      if (!_isBoundsApplied) {
        // Move camera with padding and smooth animation
        await controller.animateCamera(
          CameraUpdate.newLatLngBounds(bounds, 50.0),
        );
        _isBoundsApplied = true;
      }
    } catch (e) {
      debugPrint('Error fitting map to markers: $e');
    }
  }
  
  LatLngBounds _boundsFromLatLngList(List<LatLng> points) {
    double? x0, x1, y0, y1;
    
    for (LatLng latLng in points) {
      if (x0 == null || latLng.latitude < x0) x0 = latLng.latitude;
      if (x1 == null || latLng.latitude > x1) x1 = latLng.latitude;
      if (y0 == null || latLng.longitude < y0) y0 = latLng.longitude;
      if (y1 == null || latLng.longitude > y1) y1 = latLng.longitude;
    }
    
    return LatLngBounds(
      northeast: LatLng(x1!, y1!),
      southwest: LatLng(x0!, y0!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Default center position
    final defaultCenter = _getLatLngList()?.first ?? 
        LatLng(24.7136, 46.6753); // Default to Riyadh
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Map title for better context
            if (_isRouteDrawn && !_isLoading)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map, color: Theme.of(context).primaryColor, size: 18),
                    SizedBox(width: 4),
                    Text(
                      l10n.planOnMap,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ThmanyahSans',
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            
            // Map container with fixed height
            Container(
              height: widget.height,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha((0.2 * 255).toInt()),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Google Map
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: defaultCenter,
                      zoom: 10,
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
                    onMapCreated: (controller) {
                      _mapController.complete(controller);
                      
                      // Only fit bounds after map is fully initialized and ready
                      Future.delayed(Duration(milliseconds: 500), () {
                        _fitMapToAllMarkers();
                      });
                    },
                    markers: _markers,
                    polylines: _polylines,
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    tiltGesturesEnabled: false,
                    compassEnabled: false,
                    indoorViewEnabled: false,
                    liteModeEnabled: false,
                  ),
                  
                  // Loading indicator with improved visual feedback
                  if (_isLoading)
                    Container(
                      color: ThemeUtils.getOverlayColor(context, opacity: 0.8),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: Theme.of(context).primaryColor,
                              strokeWidth: 3,
                            ),
                            SizedBox(height: 12),
                            Text(
                              l10n.loadingMap,
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'ThmanyahSans',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                  // Error message with retry button
                  if (_errorMessage != null && !_isLoading)
                    Container(
                      color: ThemeUtils.getOverlayColor(context, opacity: 0.9),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Theme.of(context).colorScheme.error,
                                size: 40,
                              ),
                              SizedBox(height: 10),
                              Text(
                                _errorMessage!,
                                style: TextStyle(
                                  color: Theme.of(context).textTheme.bodyLarge?.color,
                                  fontSize: 16,
                                  fontFamily: 'ThmanyahSans',
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 16),
                              ElevatedButton.icon(
                                icon: Icon(Icons.refresh),
                                label: Text(
                                  l10n.retry,
                                  style: TextStyle(fontFamily: 'ThmanyahSans'),
                                ),
                                onPressed: _loadMapData,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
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
}