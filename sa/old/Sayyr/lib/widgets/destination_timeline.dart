import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/models/plan.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/widgets/destination_card.dart';
import 'package:sayyr/widgets/location_card.dart';
import 'package:sayyr/widgets/add_destination_card.dart';
import 'package:sayyr/widgets/trip_leg_info.dart';
import 'package:sayyr/widgets/number_badge.dart'; // Import the new NumberBadge widget
import 'package:sayyr/widgets/bottom_menu.dart'; // Import BottomMenu widget
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DestinationTimeline extends StatefulWidget {
  final Plan plan;
  final LatLng? userLocation;
  final String? userAddress;
  final String? userNeighborhood;
  final bool isEditingMode;
  final List<Map<String, String>> routeLegInfo;
  final bool isRouteInfoLoading;
  final Function(Map<String, dynamic>) onDestinationSelected;
  final Function(Map<String, dynamic>) onDestinationTap;
  final Function(int, int) onReorder;
  final int maxDestinations;

  // Animation controllers for edit mode
  final List<AnimationController> animationControllers;
  final List<Animation<double>> rotationAnimations;
  
  // Optional callbacks
  final Function(int)? onDeletePressed;
  final Function(int)? onEditPressed;

  const DestinationTimeline({
    super.key,
    required this.plan,
    required this.userLocation,
    this.userAddress,
    this.userNeighborhood,
    required this.isEditingMode,
    required this.routeLegInfo,
    required this.isRouteInfoLoading,
    required this.onDestinationSelected,
    required this.onDestinationTap,
    required this.onReorder,
    required this.maxDestinations,
    required this.animationControllers,
    required this.rotationAnimations,
    this.onDeletePressed,
    this.onEditPressed,
  });

  @override
  State<DestinationTimeline> createState() => _DestinationTimelineState();
}

class _DestinationTimelineState extends State<DestinationTimeline> {
  int? _draggedIndex;
  int? _targetIndex;
  final GlobalKey _timelineKey = GlobalKey();
  
  // Define marker colors - ensure these match the colors used in RouteMap
  static const List<Color> markerColors = [
    Color(0xFF1976D2), // Blue
    Color(0xFF388E3C), // Green
    Color(0xFFF57C00), // Orange
    Color(0xFF7B1FA2), // Purple
    Color(0xFFD32F2F), // Red
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Calculate card width based on screen size
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = 32.0;
    final cardSpacing = 12.0;
    final cardWidth = (screenWidth - horizontalPadding - cardSpacing) / 2;

    return Container(
      key: _timelineKey,
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          // Timeline header with starting point label
          if (widget.userLocation != null)
            _buildTimelineLabel(
              l10n.startingPoint,
              icon: Icons.location_on,
              iconColor: Colors.green,
            ),

          // Starting location card  
          Center(
            child: SizedBox(
              width: cardWidth,
              child: LocationCard(
                location: widget.userLocation,
                address: widget.userAddress,
                neighborhood: widget.userNeighborhood,
                showChevron: false,
              ),
            ),
          ),

          // Initial connector - show leg info only when there are destinations
          widget.plan.destinations.isNotEmpty
            ? _buildTimelineConnector(legIndex: 0)
            : _buildTimelineConnector(),

          // Destinations with indicators
          for (int i = 0; i < widget.plan.destinations.length; i++) ...[
            // Destination label with number badge
            _buildTimelineLabel(
              l10n.destinationNumber(i + 1),
              icon: Icons.place,
              iconColor: Colors.red,
              showNumberBadge: true,
              number: i + 1,
              badgeColor: _getMarkerColor(i),
            ),
            
            // Destination card (draggable or normal)
            widget.isEditingMode
              ? _buildJiggleDraggableDestination(i, cardWidth)
              : _buildNormalDestination(i, cardWidth),
            
            // Don't show arrow after the last destination
            if (i < widget.plan.destinations.length - 1)
              _buildTimelineConnector(legIndex: i + 1),
          ],
          
          // Add connector between last destination and add card
          if (widget.plan.destinations.isNotEmpty && 
              widget.plan.destinations.length < widget.maxDestinations && 
              !widget.isEditingMode)
            _buildTimelineConnector(),
          
          // Add destination card at the end - only show when not in edit mode
          if (!widget.isEditingMode && 
              widget.plan.destinations.length < widget.maxDestinations) ...[
            // Add destination label
            _buildTimelineLabel(
              l10n.addDestination,
              icon: Icons.add_location_alt,
              iconColor: Colors.blue,
            ),
            
            Center(
              child: SizedBox(
                width: cardWidth,
                child: AddDestinationCard(
                  userLocation: widget.userLocation,
                  onDestinationSelected: widget.onDestinationSelected,
                ),
              ),
            ),
          ] else if (widget.plan.destinations.length >= widget.maxDestinations && 
                    !widget.isEditingMode) ...[
            // Max destinations reached indicator
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: _buildMaxDestinationsLabel(),
            ),
          ],
        ],
      ),
    );
  }
  
  // Helper to get marker color based on index
  Color _getMarkerColor(int index) {
    return index < markerColors.length 
        ? markerColors[index] 
        : markerColors[index % markerColors.length];
  }
  
  // Build a timeline step label with optional number badge
  Widget _buildTimelineLabel(
    String text, {
    IconData? icon,
    Color iconColor = Colors.grey,
    bool showNumberBadge = false,
    int number = 0,
    Color badgeColor = Colors.blue,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0, top: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showNumberBadge) 
            Padding(
              padding: const EdgeInsets.only(left: 6.0),
              child: NumberBadge(
                number: number,
                color: badgeColor,
                size: 22,
              ),
            ),
          
          if (icon != null && !showNumberBadge) ...[
            Icon(
              icon,
              size: 14,
              color: iconColor,
            ),
            SizedBox(width: 4),
          ],
          
          Text(
            text,
            style: TextStyle(
              fontFamily: 'ThmanyahSans',
              color: ThemeUtils.getSecondaryTextColor(context),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Build a draggable destination with animation and number badge
  Widget _buildJiggleDraggableDestination(int index, double cardWidth) {
    final bool isDropTarget = _targetIndex == index;
    
    return AnimatedBuilder(
      animation: widget.animationControllers[index],
      builder: (context, child) {
        return Transform.rotate(
          angle: widget.rotationAnimations[index].value,
          child: LongPressDraggable<int>(
            data: index,
            delay: const Duration(milliseconds: 100),
            feedback: Material(
              color: Colors.transparent,
              elevation: 8.0,
              child: SizedBox(
                width: cardWidth,
                child: Opacity(
                  opacity: 0.9,
                  child: _buildDestinationCardWithBadge(
                    index,
                    widget.plan.destinations[index],
                    (_) {}, // No navigation when being dragged
                    false, // No chevron when dragged
                  ),
                ),
              ),
            ),
            childWhenDragging: Opacity(
              opacity: 0.2,
              child: SizedBox(
                width: cardWidth,
                child: _buildDestinationCardWithBadge(
                  index,
                  widget.plan.destinations[index],
                  (_) {}, 
                  false,
                ),
              ),
            ),
            onDragStarted: () {
              HapticFeedback.mediumImpact();
              setState(() {
                _draggedIndex = index;
              });
              // Stop the animation while dragging
              widget.animationControllers[index].stop();
            },
            onDraggableCanceled: (_, __) {
              setState(() {
                _draggedIndex = null;
                _targetIndex = null;
              });
              // Resume the animation after dragging ends
              if (widget.isEditingMode) {
                widget.animationControllers[index].repeat(reverse: true);
              }
            },
            onDragEnd: (_) {
              setState(() {
                _draggedIndex = null;
                _targetIndex = null;
              });
              if (widget.isEditingMode) {
                widget.animationControllers[index].repeat(reverse: true);
              }
            },
            onDragCompleted: () {
              setState(() {
                _draggedIndex = null;
                _targetIndex = null;
              });
            },
            child: DragTarget<int>(
              onWillAcceptWithDetails: (details) {
                final willAccept = details.data != index;
                if (willAccept) {
                  setState(() {
                    _targetIndex = index;
                  });
                  HapticFeedback.lightImpact();
                }
                return willAccept;
              },
              onLeave: (_) {
                setState(() {
                  _targetIndex = null;
                });
              },
              onAcceptWithDetails: (details) {
                widget.onReorder(details.data, index);
              },
              builder: (context, candidateData, rejectedData) {
                return ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: isDropTarget ? 150.0 : 120.0,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      vertical: isDropTarget ? 16.0 : 4.0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Show drop indicator above card
                        if (isDropTarget && (_draggedIndex ?? -1) > index)
                          _buildDropIndicator(),
                        
                        // The destination card with number badge (drag handle removed)
                        Center(
                          child: SizedBox(
                            width: cardWidth,
                            child: _buildDestinationCardWithBadge(
                              index,
                              widget.plan.destinations[index],
                              (_) {},
                              false,
                            ),
                          ),
                        ),
                        
                        // Show drop indicator below card
                        if (isDropTarget && (_draggedIndex ?? -1) < index)
                          _buildDropIndicator(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
  
  // Build a normal destination card with menu button and number badge
  Widget _buildNormalDestination(int index, double cardWidth) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        // Main destination card centered
        Center(
          child: SizedBox(
            width: cardWidth,
            child: _buildDestinationCardWithBadge(
              index,
              widget.plan.destinations[index],
              widget.onDestinationTap,
              true,
            ),
          ),
        ),
        
        // Menu button positioned on the left edge
        Positioned(
          left: 4,
          child: IconButton(
            icon: Icon(Icons.more_vert, color: ThemeUtils.getSecondaryTextColor(context)),
            onPressed: () {
              if (widget.onEditPressed != null || widget.onDeletePressed != null) {
                _showDestinationMenu(index);
              }
            },
            padding: EdgeInsets.all(8),
            constraints: BoxConstraints(),
            iconSize: 20,
            style: IconButton.styleFrom(
              backgroundColor: ThemeUtils.getCardColor(context),
              shadowColor: ThemeUtils.getCardShadowColor(context),
              elevation: 4,
              shape: CircleBorder(),
            ),
          ),
        ),
      ],
    );
  }
  
  // Helper to build destination card without number badge
  Widget _buildDestinationCardWithBadge(
    int index,
    Map<String, dynamic> place, 
    Function(Map<String, dynamic>) onTap,
    bool showChevron,
  ) {
    // Simply return the destination card without the badge
    return DestinationCard(
      place: place,
      userLocation: widget.userLocation,
      onTap: onTap,
      showChevron: showChevron,
    );
  }
  
  // Build timeline connector between destinations
  Widget _buildTimelineConnector({int? legIndex}) {
    final bool isDropTarget = _draggedIndex != null && _targetIndex == null && widget.plan.destinations.isNotEmpty;
    
    // Get the route leg information for this connector if available
    Map<String, String>? legInfo;
    if (legIndex != null && 
        !widget.isRouteInfoLoading && 
        widget.routeLegInfo.isNotEmpty && 
        legIndex < widget.routeLegInfo.length) {
      legInfo = widget.routeLegInfo[legIndex];
    }
    
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: isDropTarget ? 56.0 : 40.0, // Ensure minimum height
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Show drop indicator at the end of the list
            if (isDropTarget)
              _buildDropIndicator(),
              
            // Center arrow with dashed line for better visibility
            Column(
              children: [
                // Draw dashed line
                Container(
                  height: 30,
                  width: 2,
                  decoration: BoxDecoration(
                    color: isDropTarget ? Theme.of(context).primaryColor : ThemeUtils.getBorderColor(context),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                
                // Arrow icon
                Icon(
                  Icons.arrow_downward,
                  color: isDropTarget 
                    ? Theme.of(context).primaryColor
                    : ThemeUtils.getBorderColor(context),
                  size: 18,
                ),
              ],
            ),
            
            // Position leg info far to the right to avoid overlap with the arrow
            if (legInfo != null)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 4.0),
                  child: TripLegInfo(
                    duration: legInfo['duration']!,
                    distance: legInfo['distance']!,
                  ),
                ),
              )
            else if (legIndex != null && widget.isRouteInfoLoading)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 4.0),
                  child: TripLegInfo(
                    duration: '...',
                    distance: '...',
                    isLoading: true,
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
  
  // Build drop indicator for drag and drop
  Widget _buildDropIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.5,
          height: 4,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
  
  // Build max destinations indicator
  Widget _buildMaxDestinationsLabel() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: ThemeUtils.getPlaceholderColorLight(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ThemeUtils.getBorderColor(context)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline, size: 16, color: ThemeUtils.getSecondaryTextColor(context)),
            SizedBox(width: 6),
            Text(
              l10n.maxDestinationsReachedInfo(widget.maxDestinations),
              style: TextStyle(
                fontFamily: 'ThmanyahSans',
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // Show destination menu using BottomMenu component
  void _showDestinationMenu(int index) {
    final l10n = AppLocalizations.of(context)!;
    final place = widget.plan.destinations[index];
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => BottomMenu(
        title: place['name'] ?? l10n.destination,
        items: [
          if (widget.onEditPressed != null)
            BottomMenuItem(
              icon: Icons.swap_horiz,
              title: l10n.changeDestination,
              color: Colors.blue,
              onTap: () {
                Navigator.of(context).pop();
                widget.onEditPressed!(index);
              },
            ),
          if (widget.onDeletePressed != null)
            BottomMenuItem(
              icon: Icons.delete_outline,
              title: l10n.deleteDestinationMenu,
              color: Colors.red,
              onTap: () {
                Navigator.of(context).pop();
                widget.onDeletePressed!(index);
              },
            ),
        ],
      ),
    );
  }
}
