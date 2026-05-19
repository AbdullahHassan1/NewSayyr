import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'config_service.dart';
import 'language_service.dart';

class DirectionsService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/directions/json';
  
  // Get directions between multiple destinations
  static Future<DirectionsResult?> getDirections({
    required List<LatLng> waypoints,
    String travelMode = 'driving',
  }) async {
    if (waypoints.length < 2) {
      debugPrint('DirectionsService: Need at least 2 waypoints');
      return null;
    }

    try {
      // Get API key and language code
      final apiKey = await ConfigService.instance.getGoogleMapsApiKey();
      final languageService = LanguageService();
      final languageCode = await languageService.getSavedLanguageCode();
      
      final origin = waypoints.first;
      final destination = waypoints.last;
      
      // Format intermediate waypoints if any
      String waypointsParam = '';
      if (waypoints.length > 2) {
        final intermediatePoints = waypoints.sublist(1, waypoints.length - 1);
        waypointsParam = '&waypoints=optimize:true|${intermediatePoints.map((point) => '${point.latitude},${point.longitude}').join('|')}';
      }

      final url = '$_baseUrl?origin=${origin.latitude},${origin.longitude}'
          '&destination=${destination.latitude},${destination.longitude}'
          '$waypointsParam'
          '&mode=$travelMode'
          '&language=$languageCode'
          '&key=$apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          return DirectionsResult.fromMap(data);
        } else {
          debugPrint('DirectionsService: API returned status: ${data['status']}');
          return null;
        }
      } else {
        debugPrint('DirectionsService: Failed to fetch directions - ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('DirectionsService: Error fetching directions - $e');
      return null;
    }
  }
}

class DirectionsResult {
  final List<DirectionsRoute> routes;

  DirectionsResult({required this.routes});

  factory DirectionsResult.fromMap(Map<String, dynamic> map) {
    return DirectionsResult(
      routes: List<DirectionsRoute>.from(
        map['routes']?.map((route) => DirectionsRoute.fromMap(route)) ?? [],
      ),
    );
  }
}

class DirectionsRoute {
  final List<DirectionsLeg> legs;
  final List<LatLng> polylinePoints;
  final List<List<LatLng>> legPolylinePoints; // Added to store polyline points for each leg

  DirectionsRoute({
    required this.legs,
    required this.polylinePoints,
    required this.legPolylinePoints,
  });

  factory DirectionsRoute.fromMap(Map<String, dynamic> map) {
    // Decode polyline for overall route
    final points = _decodePolyline(map['overview_polyline']['points']);
    
    // Create legs
    final legsList = List<DirectionsLeg>.from(
      map['legs']?.map((leg) => DirectionsLeg.fromMap(leg)) ?? [],
    );
    
    // Extract leg-specific polylines if available
    List<List<LatLng>> legPoints = [];
    for (var leg in map['legs'] ?? []) {
      if (leg['steps'] != null) {
        // Combine all steps in this leg to form the leg's polyline
        List<LatLng> legPolyline = [];
        for (var step in leg['steps']) {
          if (step['polyline'] != null && step['polyline']['points'] != null) {
            legPolyline.addAll(_decodePolyline(step['polyline']['points']));
          }
        }
        legPoints.add(legPolyline);
      } else {
        // If steps aren't available, add an empty list as a placeholder
        legPoints.add([]);
      }
    }
    
    return DirectionsRoute(
      legs: legsList,
      polylinePoints: points,
      legPolylinePoints: legPoints,
    );
  }
  
  // Calculate total duration in seconds
  int get totalDurationInSeconds => 
    legs.fold(0, (sum, leg) => sum + leg.durationInSeconds);
  
  // Calculate total distance in meters
  int get totalDistanceInMeters => 
    legs.fold(0, (sum, leg) => sum + leg.distanceInMeters);
}

class DirectionsLeg {
  final String startAddress;
  final String endAddress;
  final int durationInSeconds;
  final String durationText;
  final int distanceInMeters;
  final String distanceText;

  DirectionsLeg({
    required this.startAddress,
    required this.endAddress,
    required this.durationInSeconds,
    required this.durationText,
    required this.distanceInMeters,
    required this.distanceText,
  });

  factory DirectionsLeg.fromMap(Map<String, dynamic> map) {
    return DirectionsLeg(
      startAddress: map['start_address'] ?? '',
      endAddress: map['end_address'] ?? '',
      durationInSeconds: map['duration']['value'] ?? 0,
      durationText: map['duration']['text'] ?? '',
      distanceInMeters: map['distance']['value'] ?? 0,
      distanceText: map['distance']['text'] ?? '',
    );
  }
}

// Helper function to decode Google Maps encoded polyline
List<LatLng> _decodePolyline(String encoded) {
  List<LatLng> points = [];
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

    points.add(LatLng((lat / 1E5), (lng / 1E5)));
  }
  return points;
}