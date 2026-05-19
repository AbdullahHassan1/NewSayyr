import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart'; // for EagerGestureRecognizer
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;
import 'package:geocoding/geocoding.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sayyr/widgets/button.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:sayyr/services/language_service.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

//down there is usage of loc and the reason behind that is to avoid conflicts if there are multiple packages with the same name of location.
class AddLocationScreen extends StatefulWidget {
  const AddLocationScreen({super.key});

  @override
  AddLocationScreenState createState() => AddLocationScreenState();
}

class AddLocationScreenState extends State<AddLocationScreen> {
  GoogleMapController? _mapController; // Control Google Maps
  LatLng? _selectedLocation; // Stores the latitude & longitude of the selected location.
  String _address = ""; // The thing that will be displayed in the underneath bar
  final loc.Location _location = loc.Location(); // Handles GPS location services.
  String _neighborhood = ''; // Stores the neighborhood name
  bool _isPermissionDenied = false;
  bool _isLoading = false; // Track loading state for button
  bool _isEditingAddress = false; // Track if user is editing address manually
  final TextEditingController _addressController = TextEditingController(); // Controller for address text field
  final FocusNode _addressFocusNode = FocusNode(); // Focus node for address text field
  final LanguageService _languageService = LanguageService();
  String _currentLanguageCode = 'ar';

  final LatLngBounds _saudiBounds = LatLngBounds(
    southwest: LatLng(16.3700, 34.6400),
    northeast: LatLng(32.1543, 55.6667),
  );

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    _fetchInitialLocation(); // Get the user's current location
  }
  
  Future<void> _loadLanguage() async {
    final languageCode = await _languageService.getSavedLanguageCode();
    setState(() {
      _currentLanguageCode = languageCode;
      _address = _currentLanguageCode == 'ar' ? "قاعدين ندورك ..." : "Looking for you...";
    });
  }

  @override
  void dispose() {
    _addressController.dispose();
    _addressFocusNode.dispose();
    super.dispose();
  }

  Future<void> _checkAndRequestPermissions() async {
    bool serviceEnabled;
    loc.PermissionStatus permissionStatus;

    try {
      // Check if location services are enabled
      serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          setState(() => _isPermissionDenied = true);
          return;
        }
      }

      // Check location permission
      permissionStatus = await _location.hasPermission();
      if (permissionStatus == loc.PermissionStatus.denied) {
        permissionStatus = await _location.requestPermission();
        if (permissionStatus != loc.PermissionStatus.granted) {
          setState(() => _isPermissionDenied = true);
          return;
        }
      }
      
      setState(() => _isPermissionDenied = false);
    } catch (e) {
      debugPrint("Error checking location permissions: $e");
      // Show fallback location if permissions fail
      _showFallbackLocation();
    }
  }

  void _showFallbackLocation() {
    // Default to Riyadh if permissions fail
    final riyadh = LatLng(24.7136, 46.6753);
    setState(() {
      _selectedLocation = riyadh;
      _address = _currentLanguageCode == 'ar' ? "الرياض" : "Riyadh";
    });
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(riyadh, 15));
  }

  Future<void> _fetchInitialLocation() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          if (data.containsKey('location')) {
            GeoPoint geoPoint = data['location'];
            LatLng savedLocation = LatLng(geoPoint.latitude, geoPoint.longitude);
            setState(() => _selectedLocation = savedLocation);
            _mapController?.animateCamera(CameraUpdate.newLatLngZoom(savedLocation, 15));
            _getAddressFromLatLng(savedLocation);
            return;
          }
        }
      } catch (e) {
        debugPrint("Error fetching saved location: $e");
      }
    }

    await _checkAndRequestPermissions();
    if (_isPermissionDenied) {
      _showFallbackLocation();
      return;
    }

    try {
      loc.LocationData locationData = await _location.getLocation();
      if (locationData.latitude == null || locationData.longitude == null) {
        _showFallbackLocation();
        return;
      }

      LatLng userLocation = LatLng(locationData.latitude!, locationData.longitude!);

      // Ensure user stays inside Saudi Arabia
      if (!_saudiBounds.contains(userLocation)) {
        userLocation = LatLng(24.7136, 46.6753); // Default to Riyadh
      }

      if (mounted) {
        setState(() => _selectedLocation = userLocation);
        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(userLocation, 15));
        _getAddressFromLatLng(userLocation);
      }
    } catch (e) {
      debugPrint("Error getting location: $e");
      _showFallbackLocation();
    }
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      // Set locale based on user's language preference
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude, 
        position.longitude,
        localeIdentifier: _currentLanguageCode  // Use user's selected language
      );
      
      if (placemarks.isNotEmpty && mounted) {
        // Format address based on language
        String formattedAddress = _formatAddress(placemarks.first);
        
        setState(() {
          _address = formattedAddress;
          _addressController.text = formattedAddress; // Update text controller with new address
          _neighborhood = placemarks.first.subLocality ?? '';
        });
      }
    } catch (e) {
      debugPrint("Geocoding Error: $e");
    }
  }
  
  // Helper function to format address components based on language
  String _formatAddress(Placemark placemark) {
    List<String> addressComponents = [];
    
    if (placemark.street != null && placemark.street!.isNotEmpty) {
      addressComponents.add(placemark.street!);
    }
    
    if (placemark.subLocality != null && placemark.subLocality!.isNotEmpty) {
      addressComponents.add(placemark.subLocality!);
    }
    
    if (placemark.locality != null && placemark.locality!.isNotEmpty) {
      addressComponents.add(placemark.locality!);
    }
    
    if (placemark.administrativeArea != null && placemark.administrativeArea!.isNotEmpty) {
      addressComponents.add(placemark.administrativeArea!);
    }
    
    if (placemark.country != null && placemark.country!.isNotEmpty) {
      addressComponents.add(placemark.country!);
    }
    
    // If no components were added, use a default message based on language
    if (addressComponents.isEmpty) {
      return _currentLanguageCode == 'ar' ? "موقع غير معروف" : "Unknown location";
    }
    
    // Join components with comma (Arabic or English)
    return addressComponents.join(_currentLanguageCode == 'ar' ? '، ' : ', ');
  }

  Future<void> _saveAddressToFirebase(LatLng location, String address, String neighborhood) async {
    setState(() => _isLoading = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'location': GeoPoint(location.latitude, location.longitude),
          'address': address,
          'neighborhood': neighborhood,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint("Error saving address to Firebase: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Add these helper methods for UI operations
  void _showOutOfBoundsMessage() {
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.selectLocationInSaudi)),
      );
    }
  }

  void _showNoLocationSelectedMessage() {
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseSelectLocation)),
      );
    }
  }
  
  void _returnLocationResult() {
    if (mounted) {
      Navigator.pop(context, {
        'location': _selectedLocation, 
        'address': _address,
        'neighborhood': _neighborhood
      });
    }
  }

  // Start address editing mode
  void _startAddressEditing() {
    setState(() {
      _isEditingAddress = true;
      _addressController.text = _address;
    });
    _addressFocusNode.requestFocus();
  }
  
  // Save manually entered address
  void _saveManualAddress() {
    if (_addressController.text.isNotEmpty) {
      setState(() {
        _address = _addressController.text;
        _isEditingAddress = false;
      });
      
      // Search for the location based on the entered address
      _searchLocationFromAddress(_addressController.text);
    } else {
      // If empty, revert to previous address
      _addressController.text = _address;
      setState(() => _isEditingAddress = false);
    }
  }
  
  // Geocode the address and update the map
  Future<void> _searchLocationFromAddress(String address) async {
    setState(() => _isLoading = true);
    
    try {
      // Add a region bias for Saudi Arabia to improve search results
      List<Location> locations = await locationFromAddress(
        address,
        localeIdentifier: _currentLanguageCode,
      );
      
      if (locations.isNotEmpty && mounted) {
        // Get the first result
        Location location = locations.first;
        LatLng newLocation = LatLng(location.latitude, location.longitude);
        
        // Check if the location is within Saudi Arabia
        if (_saudiBounds.contains(newLocation)) {
          setState(() {
            _selectedLocation = newLocation;
          });
          
          // Animate camera to the new location
          _mapController?.animateCamera(CameraUpdate.newLatLngZoom(newLocation, 15));
          
          // Update neighborhood and other details by reverse geocoding
          await _getAddressFromLatLng(newLocation);
        } else {
          _showOutOfBoundsMessage();
        }
      } else {
        // Show error if no location found
        _showLocationNotFoundMessage();
      }
    } catch (e) {
      debugPrint("Error geocoding address: $e");
      _showLocationNotFoundMessage();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  // Message for when the entered address couldn't be found
  void _showLocationNotFoundMessage() {
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.locationNotFound)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SecondaryAppBar(
              title: l10n.enterYourLocation,
            ),
          ];
        },
        body: Stack(
          children: [
            // Main map layer
            GoogleMap(
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                ),
              },
              initialCameraPosition: CameraPosition(
                target: _selectedLocation ?? LatLng(24.7136, 46.6753), // Start with Riyadh as default
                zoom: 14,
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
                setState(() {
                  _mapController = controller;
                });
                if (_selectedLocation == null) {
                  _fetchInitialLocation(); // Move to user's location
                }
              },
              myLocationEnabled: !_isPermissionDenied,
              myLocationButtonEnabled: !_isPermissionDenied,
              onTap: (LatLng position) async {
                if (_saudiBounds.contains(position)) {
                  setState(() => _selectedLocation = position);
                  await _getAddressFromLatLng(position);
                } else {
                  _showOutOfBoundsMessage();
                }
              },
              markers: _selectedLocation != null
                  ? {Marker(markerId: MarkerId("selected-location"), position: _selectedLocation!)}
                  : {},
              // Add padding to push controls above the bottom button
              padding: EdgeInsets.only(bottom: 80),
            ),
            
            // Address display on top of map
            Positioned(
              top: 20,
              left: 16,
              right: 16,
              child: GestureDetector(
                onTap: _startAddressEditing,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF2C2C2C).withAlpha(230)
                        : Colors.white.withAlpha(217),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(38),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                    child: Row(
                      children: [
                        Icon(Icons.location_on, size: 24, color: Theme.of(context).primaryColor),
                        SizedBox(width: 10),
                        Expanded(
                          child: _isEditingAddress
                              ? TextField(
                                  controller: _addressController,
                                  focusNode: _addressFocusNode,
                                  textDirection: _currentLanguageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Theme.of(context).textTheme.bodyLarge?.color,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    fillColor: Colors.transparent,
                                    filled: true,
                                    hintText: l10n.enterAddressManually,
                                    hintStyle: TextStyle(
                                      color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(128),
                                    ),
                                    hintTextDirection: _currentLanguageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  onSubmitted: (_) => _saveManualAddress(),
                                )
                              : Text(
                                  _address,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Theme.of(context).textTheme.bodyLarge?.color,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                        ),
                        if (_isEditingAddress)
                          IconButton(
                            icon: Icon(Icons.check, color: Theme.of(context).primaryColor),
                            onPressed: _saveManualAddress,
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Permission denied warning
            if (_isPermissionDenied)
              Positioned(
                top: 90, // Moved further down to accommodate larger address bar
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(8),
                  color: Colors.red.shade100,
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.locationPermissionDenied,
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
            // Button positioned at the bottom of the map
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(51), // Changed from withOpacity(0.2)
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: _isLoading
                  ? CustomButton(
                      text: l10n.saving,
                      onPressed: null,
                    )
                  : CustomButton(
                      text: l10n.confirmLocation,
                      onPressed: _selectedLocation == null
                          ? null
                          : () async {
                              if (_selectedLocation == null) {
                                _showNoLocationSelectedMessage();
                                return;
                              }
                              
                              await _saveAddressToFirebase(_selectedLocation!, _address, _neighborhood);
                              _returnLocationResult();
                            },
                      isPrimary: true,
                      isGrayedOut: _selectedLocation == null,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
