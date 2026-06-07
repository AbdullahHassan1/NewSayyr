import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/utils/destination_utils.dart'; // Import new utility file
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

class DestinationCard extends StatelessWidget {
  final Map<String, dynamic> place;
  final LatLng? userLocation;
  final Function(Map<String, dynamic>) onTap;
  final bool showChevron;
  
  const DestinationCard({
    super.key,
    required this.place,
    this.userLocation,
    required this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    // Get distance if available and format it nicely
    String? distanceText;
    if (place.containsKey('distance')) {
      // Format distance in km or m
      double distValue = place['distance'];
      distanceText = distValue >= 1000 
          ? '${(distValue / 1000).toStringAsFixed(1)} ${l10n.unitKilometer}' 
          : '${distValue.toStringAsFixed(0)} ${l10n.unitMeter}';
    }
    
    // Use travel time info if available (from travelInfo field)
    String? travelTimeText;
    if (place.containsKey('travelInfo') && 
        place['travelInfo'] != null && 
        place['travelInfo'].containsKey('text')) {
      travelTimeText = place['travelInfo']['text'];
    }
    
    // Use the shared utility function to extract place type
    String placeType = extractPlaceType(place);
    
    // Use the shared utility functions for icon and color
    IconData placeIcon = getIconForPlaceType(placeType);
    Color iconColor = getColorForPlaceType(context, placeType);
    
    // Photo handling with fallbacks
    String? photoUrl = place['photoUrl'] ?? place['imageUrl'];
    String? assetImagePath = place['assetImage'];

    return GestureDetector(
      onTap: () => onTap(place),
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
        // Increased card height to prevent overflow
        height: 260,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Place Image with status badge
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                  child: Container(
                    height: 124,
                    width: double.infinity,
                    color: ThemeUtils.getPlaceholderColor(context),
                    child: photoUrl != null && photoUrl.isNotEmpty
                      ? Image.network(
                          photoUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded / 
                                      loadingProgress.expectedTotalBytes!
                                    : null,
                                color: iconColor,
                                strokeWidth: 2,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: Icon(
                              placeIcon,
                              size: 40,
                              color: iconColor.withAlpha((0.7 * 255).round()),
                            ),
                          ),
                        )
                      : (assetImagePath != null && assetImagePath.isNotEmpty)
                          ? Image.asset(
                              assetImagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Center(
                                child: Icon(
                                  placeIcon,
                                  size: 40,
                                  color: iconColor.withAlpha((0.7 * 255).round()),
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(
                                placeIcon,
                                size: 40,
                                color: iconColor.withAlpha((0.7 * 255).round()),
                              ),
                            ),
                  ),
                ),

                // Distance or travel time badge
                if (distanceText != null || travelTimeText != null)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha((0.7 * 255).round()),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha((0.3 * 255).round()),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            travelTimeText != null ? Icons.access_time : Icons.directions,
                            color: Colors.white, 
                            size: 12
                          ),
                          SizedBox(width: 2),
                          Text(
                            travelTimeText ?? distanceText!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontFamily: 'ThmanyahSans',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            
            // Place Details - Replace Expanded with Padding
            Flexible(
              child: Padding(
                padding: EdgeInsets.fromLTRB(10, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Use min to avoid expanding
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            place['name'] ?? l10n.unknown,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'ThmanyahSans',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3),
                    // Add location icon next to address
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 11, color: ThemeUtils.getSecondaryTextColor(context)),
                        SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            place['address'] ?? 'عنوان غير متوفر',
                            style: TextStyle(
                              color: ThemeUtils.getSecondaryTextColor(context),
                              fontSize: 11,
                              fontFamily: 'ThmanyahSans',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                    // Place type and rating chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (placeType.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: iconColor.withAlpha((0.1 * 255).round()),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(placeIcon, size: 10, color: iconColor),
                                  SizedBox(width: 3),
                                  Text(
                                    getLocalizedPlaceType(context, placeType),
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: iconColor,
                                      fontFamily: 'ThmanyahSans',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (placeType.isNotEmpty) SizedBox(width: 6),
                          if (place.containsKey('rating'))
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.amber.withAlpha((0.1 * 255).round()),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star, size: 10, color: Colors.amber),
                                  SizedBox(width: 2),
                                  Text(
                                    '${place['rating']}',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber[700],
                                      fontFamily: 'ThmanyahSans',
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
          ],
        ),
      ),
    );
  }
}

