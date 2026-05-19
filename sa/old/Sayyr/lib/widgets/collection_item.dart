import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/screens/home/destination_details.dart';
import 'package:sayyr/app/router.dart'; // For AppRouter navigation context
import 'package:sayyr/utils/destination_utils.dart'; // Import new utility file
import 'package:sayyr/utils/theme_utils.dart';

class CollectionItemWidget extends StatelessWidget {
  final Map<String, dynamic> place;
  final int index;
  final LatLng? userLocation;
  final VoidCallback onOptionsTap;
  final VoidCallback? onTap; // Optional onTap override

  const CollectionItemWidget({
    super.key,
    required this.place,
    required this.index,
    this.userLocation,
    required this.onOptionsTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final destinationName = place['name'] ?? 'وجهة غير معروف';
    final imageUrl = place['imageUrl'] ?? '';
    final city = place['city'] ?? '';
    final rating = (place['rating'] is double)
        ? place['rating']
        : (place['rating'] is int)
            ? (place['rating'] as int).toDouble()
            : 0.0;

    // Use the shared utility function to extract place type
    String placeType = extractPlaceType(place);

    final icon = getIconForPlaceType(placeType);
    final iconColor = getColorForPlaceType(context, placeType);

    return Container(
      key: ValueKey(place['id'] ?? index), // Use place ID if available, else index
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap ?? () {
          // Default navigation behavior
          final appRouterState = AppRouter.of(context);
          final destinationDetailsScreen = DestinationDetailsScreen(
            place: place,
            userLocation: userLocation,
          );
          if (appRouterState != null) {
            appRouterState.pushToCurrentTab(destinationDetailsScreen);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => destinationDetailsScreen),
            );
          }
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: ThemeUtils.getCardColor(context),
            boxShadow: [
              BoxShadow(
                color: ThemeUtils.getCardShadowColor(context),
                spreadRadius: 1,
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Place number
                Container(
                  width: 30,
                  alignment: Alignment.center,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ThemeUtils.getSecondaryTextColor(context),
                    ),
                  ),
                ),
                // Place thumbnail
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: ThemeUtils.getPlaceholderColor(context),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Center(
                              child: Icon(icon, size: 24, color: iconColor.withAlpha((0.7 * 255).round())),
                            ),
                          )
                        : Center(
                            child: Icon(icon, size: 24, color: iconColor.withAlpha((0.7 * 255).round())),
                          ),
                  ),
                ),
                SizedBox(width: 16),
                // Place details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destinationName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'ThmanyahSans',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 12, color: ThemeUtils.getSecondaryTextColor(context)),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              city,
                              style: TextStyle(
                                color: ThemeUtils.getSecondaryTextColor(context),
                                fontSize: 13,
                                fontFamily: 'ThmanyahSans',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          if (placeType.isNotEmpty) Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: iconColor.withAlpha((0.1 * 255).round()),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(icon, size: 12, color: iconColor),
                                SizedBox(width: 4),
                                Text(
                                  getLocalizedPlaceType(context, placeType),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: iconColor,
                                    fontFamily: 'ThmanyahSans',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (placeType.isNotEmpty) SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withAlpha((0.1 * 255).round()),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star, size: 12, color: Colors.amber),
                                SizedBox(width: 2),
                                Text(
                                  rating.toStringAsFixed(1), // Ensure rating is formatted
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber[700],
                                    fontFamily: 'ThmanyahSans'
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
                // Options button
                IconButton(
                  icon: Icon(Icons.more_vert, color: ThemeUtils.getSecondaryTextColor(context), size: 22),
                  onPressed: onOptionsTap, // Use the callback
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
