import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/theme/app_colors.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/widgets/search_sheet.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddDestinationCard extends StatelessWidget {
  final LatLng? userLocation;
  final Function(Map<String, dynamic>) onDestinationSelected;
  
  const AddDestinationCard({
    super.key,
    this.userLocation,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: () => _showSearchSheet(context),
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          color: ThemeUtils.getCardColor(context),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: ThemeUtils.getCardShadowColor(context),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top image area with centered plus icon
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              child: Container(
                height: 150,
                width: double.infinity,
                color: AppColors.primaryColor.withAlpha((0.05 * 255).round()),
                // Center the plus icon in the top image area
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withAlpha((0.1 * 255).round()),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_circle,
                      size: 28,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ),
            ),
            
            // Bottom content area
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: ThemeUtils.getCardColor(context),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
                ),
                child: Stack(
                  children: [
                    // Static text placeholder (no shimmer)
                    Positioned(
                      left: 0,
                      top: 8,
                      child: Container(
                        height: 14,
                        width: 80,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColor(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    
                    // Text label at bottom
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Text(
                        l10n.addDestination,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                          fontFamily: 'ThmanyahSans',
                        ),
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

  void _showSearchSheet(BuildContext context) async {
    await SearchSheet.show(
      context,
      userLocation: userLocation,
      onDestinationSelected: onDestinationSelected,
    );
  }
}
