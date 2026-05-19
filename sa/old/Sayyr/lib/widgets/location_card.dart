import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

class LocationCard extends StatelessWidget {
  final LatLng? location;
  final String? address;
  final String? neighborhood;
  final bool showChevron;
  final VoidCallback? onTap;
  
  const LocationCard({
    super.key,
    required this.location,
    this.address,
    this.neighborhood,
    this.showChevron = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: ThemeUtils.getCardColor(context),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: ThemeUtils.getCardShadowColor(context),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        height: 230, // Same height as DestinationCard for consistency
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Location Image with map preview
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              child: Container(
                height: 120,
                width: double.infinity,
                color: ThemeUtils.getPlaceholderColor(context),
                child: Stack(
                  children: [
                    // Map placeholder or actual static map
                    if (location != null)
                      Image.network(
                        // Use Google Static Map API to show current location
                        'https://maps.googleapis.com/maps/api/staticmap?center=${location!.latitude},${location!.longitude}&zoom=15&size=400x200&markers=color:blue%7C${location!.latitude},${location!.longitude}&key=YOUR_API_KEY',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 120,
                        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(context),
                      )
                    else
                      _buildPlaceholder(context),
                    
                    // Blue overlay with location pin icon
                    Container(
                      color: Colors.blue.withAlpha((0.3 * 255).round()),
                      width: double.infinity,
                      height: 120,
                      child: Center(
                        child: Icon(
                          Icons.my_location,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Location Details
            Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          neighborhood ?? AppLocalizations.of(context)!.yourCurrentLocation,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ThmanyahSans',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2),
                  // Add location icon next to address
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 12, color: ThemeUtils.getSecondaryTextColor(context)),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          address ?? AppLocalizations.of(context)!.currentLocation,
                          style: TextStyle(
                            color: ThemeUtils.getSecondaryTextColor(context),
                            fontSize: 12,
                            fontFamily: 'ThmanyahSans',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  // Location type badge
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlpha((0.1 * 255).round()),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.my_location, size: 12, color: Colors.blue),
                            SizedBox(width: 4),
                            Text(
                              AppLocalizations.of(context)!.startingPoint,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                                fontFamily: 'ThmanyahSans',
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
      ),
    );
  }
  
  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      color: ThemeUtils.getPlaceholderColor(context),
      child: Center(
        child: Icon(
          Icons.map,
          size: 40,
          color: ThemeUtils.getSecondaryTextColor(context),
        ),
      ),
    );
  }
}