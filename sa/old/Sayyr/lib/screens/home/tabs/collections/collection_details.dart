import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sayyr/services/favorites_service.dart';
import 'package:sayyr/services/collection_items_service.dart';
import 'package:sayyr/services/collections_service.dart';
import 'package:sayyr/services/user_service.dart';
import 'package:sayyr/widgets/add_to_collection_sheet.dart';
import 'package:sayyr/constants/app_icons.dart';
import 'package:sayyr/widgets/collection_item.dart'; 
import 'package:sayyr/widgets/secondary_app_bar.dart'; // Import the SecondaryAppBar
import '../../../../app/router.dart'; // Import AppRouter for navigation
import 'package:sayyr/widgets/bottom_menu.dart'; // <-- Add this import
import 'package:sayyr/utils/theme_utils.dart';

class CollectionDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> collection;
  final LatLng? userLocation;
  final FavoritesService favoritesService;
  final Function onFavoritesUpdated;
  final Function? onCollectionDeleted; // Add callback for collection deletion
  final Function? navigateToExplore; // Add new callback for navigating to explore tab

  const CollectionDetailsScreen({
    super.key,
    required this.collection,
    this.userLocation,
    required this.favoritesService,
    required this.onFavoritesUpdated,
    this.onCollectionDeleted, // New optional parameter
    this.navigateToExplore, // New optional parameter
  });

  @override
  State<CollectionDetailsScreen> createState() => _CollectionDetailsScreenState();
}

class _CollectionDetailsScreenState extends State<CollectionDetailsScreen> with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;
  String? _userName;
  String? _userProfileUrl;
  final UserService _userService = UserService();
  final CollectionItemsService _collectionItemsService = CollectionItemsService();
  final CollectionsService _collectionsService = CollectionsService(); // Add collections service
  
  // Add scroll controller and app bar title visibility tracking
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  double _appBarTitleOpacity = 0.0;
  
  // Add state for reordering mode
  bool _isReorderingMode = false;
  
  // Add animation controller for shimmer effect
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    // Debug the collection to see what we're working with
    debugPrint('Collection screen received: ${widget.collection}');
    // Debug using iconIdentifier
    debugPrint('IconIdentifier: ${widget.collection['iconIdentifier']}');
    debugPrint('Color type: ${widget.collection['color'].runtimeType}');
    
    // Initialize shimmer animation controller
    _shimmerController = AnimationController.unbounded(vsync: this)
      ..repeat(min: -0.5, max: 1.5, period: const Duration(milliseconds: 1000));
    
    _loadCollectionItems();
    _loadUserInfo();
    
    // Add scroll listener to track when to show app bar title
    _scrollController.addListener(_scrollListener);
  }
  
  // Add scroll listener method
  void _scrollListener() {
    if (_scrollController.hasClients) {
      // Start showing title around 200px scroll position with transition
      final scrollPosition = _scrollController.offset;
      final showTitle = scrollPosition > 250;
      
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

  @override
  void dispose() {
    _scrollController.dispose();
    _shimmerController.dispose(); // Dispose the shimmer controller
    super.dispose();
  }

  // Helper method to get localized collection name
  String _getLocalizedCollectionName() {
    final l10n = AppLocalizations.of(context)!;
    // Check if this is the default favorites collection
    if (widget.collection['isDefault'] == true || widget.collection['name'] == 'المفضلة') {
      return l10n.favorites;
    }
    return widget.collection['name'] ?? '';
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
      });
    } catch (e) {
      debugPrint('Error loading user info: $e');
      // Optionally handle error state, checking mounted if using context/setState
      // if (mounted) { ... }
    }
  }

  Future<void> _loadCollectionItems() async {
    // Add mounted check before calling setState
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      // Get items for the current collection
      final items = await _collectionItemsService.getCollectionItems(widget.collection['id']);
      
      // Debug print
      debugPrint('Loaded ${items.length} items for collection ${widget.collection['name']}');
      
      // Add mounted check before calling setState
      if (!mounted) return;
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading collection items: $e');
      // Add mounted check before calling setState
      if (!mounted) return;
      setState(() {
        _items = []; // Ensure items is initialized as empty array on error
        _isLoading = false;
      });
    }
  }

  Future<void> _removeDestinationFromCollection(String placeId, String destinationName) async {
    // Remove confirmation dialog and directly delete
    try {
      if (widget.collection['id'] == 'favorites') {
        await widget.favoritesService.removeFavorite(placeId);
      } else {
        await _collectionItemsService.removeDestinationFromCollection(
          collectionId: widget.collection['id'],
          placeId: placeId,
        );
      }
      
      // Check if the widget is still mounted before updating state or showing snackbar
      if (!mounted) return;
      
      await _loadCollectionItems(); // This might update state, ensure it checks mounted internally
      widget.onFavoritesUpdated();
      
      // Check mounted again before showing snackbar
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.remove_circle_outline, color: Colors.white),
              SizedBox(width: 8),
              Text(l10n.removedFromCollection(destinationName, _getLocalizedCollectionName())),
            ],
          ),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      debugPrint('Error removing place from collection: $e');
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.errorRemovingDestinationMessage),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Add method to handle collection deletion
  Future<void> _deleteCollection() async {
    final l10n = AppLocalizations.of(context)!;
    // Check if this is the default collection - can't delete favorites
    if (widget.collection['isDefault'] == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.cannotDeleteDefaultCollectionMessage),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Add confirmation dialog before deleting collection
    bool shouldDelete = await _showDeleteConfirmationDialog();
    
    // If user didn't confirm deletion, exit the method
    if (!shouldDelete || !mounted) return;
    
    try {
      // Get a reference to Navigator before the async operation
      final navigator = Navigator.of(context);
      
      // Notify parent about the deletion before actual deletion
      // This ensures it's called even if there's an error during deletion
      if (widget.onCollectionDeleted != null) {
        widget.onCollectionDeleted!();
      }
      
      await _collectionsService.deleteCollection(widget.collection['id']);
      
      // Check if the widget is still mounted before showing snackbar
      if (!mounted) return;
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.collectionDeletedMessage(_getLocalizedCollectionName())),
          backgroundColor: Colors.green,
        ),
      );
      
      // Pop using the captured navigator reference, but check if we can pop first
      if (navigator.canPop()) {
        navigator.pop();
      } else {
        // If we somehow can't pop, use AppRouter navigation if available
        final appRouterState = AppRouter.of(context);
        if (appRouterState != null && mounted) {
          appRouterState.popFromCurrentTab();
        }
      }
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l10n.errorDeletingCollectionDetails}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // Add helper method to show delete confirmation dialog
  Future<bool> _showDeleteConfirmationDialog() async {
    if (!mounted) return false;
    
    final l10n = AppLocalizations.of(context)!;
    // Show confirmation dialog and await user response
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.confirmDelete,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'ThmanyahSans',
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.confirmDeleteCollection(_getLocalizedCollectionName()),
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'ThmanyahSans',
                ),
              ),
              SizedBox(height: 8),
              Text(
                l10n.collectionWillBeDeletedPermanently,
                style: TextStyle(
                  fontSize: 14,
                  color: ThemeUtils.getSecondaryTextColor(context),
                  fontFamily: 'ThmanyahSans',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false); // User canceled
              },
              child: Text(
                l10n.cancel,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontFamily: 'ThmanyahSans',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true); // User confirmed
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.red[50],
              ),
              child: Text(
                l10n.delete,
                style: TextStyle(
                  color: Colors.red,
                  fontFamily: 'ThmanyahSans',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
    
    // Return false if dialog was dismissed or user canceled, true if user confirmed
    return result ?? false;
  }

  // Add method to save the new order of items
  Future<void> _saveNewItemsOrder() async {
    // Add mounted check before calling setState
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });
    
    try {
      await _collectionItemsService.updateItemsOrder(
        collectionId: widget.collection['id'],
        orderedItems: _items,
      );
      
      // Check if the widget is still mounted before updating state or showing snackbar
      if (!mounted) return;
      
      final l10n = AppLocalizations.of(context)!;
      // Exit reordering mode and show success message
      setState(() {
        _isReorderingMode = false;
        _isLoading = false;
      });
      
      // Check mounted again before showing snackbar
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.destinationsOrderSavedMessage),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      
      final l10n = AppLocalizations.of(context)!;
      // Check mounted again before showing snackbar
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.errorSavingDestinationsOrderMessage),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
  
  // Cancel reordering mode
  void _cancelReordering() {
    // Add mounted check before calling setState
    if (!mounted) return;
    setState(() {
      _isReorderingMode = false;
    });
    
    // Reload items to revert any unsaved changes
    _loadCollectionItems(); // Ensure _loadCollectionItems checks mounted internally
  }
  
  // Toggle reordering mode
  void _toggleReorderingMode() {
    final l10n = AppLocalizations.of(context)!;
    if (_items.isEmpty) {
      if (!mounted) return; // Add mounted check before showing snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.cannotReorderEmptyListMessage),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    
    // Add mounted check before calling setState
    if (!mounted) return;
    setState(() {
      _isReorderingMode = !_isReorderingMode;
    });
    
    // Show instructions when entering reordering mode
    if (_isReorderingMode) {
      if (!mounted) return; // Add mounted check before showing snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.dragItemsToReorderMessage),
          duration: Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  // Add method to handle reordering
  void _onReorder(int oldIndex, int newIndex) {
    try {
      // Add mounted check before calling setState
      if (!mounted) return;
      setState(() {
        if (oldIndex < 0 || oldIndex >= _items.length || 
            newIndex < 0 || newIndex > _items.length) {
          debugPrint('Invalid index in reordering: oldIndex=$oldIndex, newIndex=$newIndex, itemCount=${_items.length}');
          return;
        }
        
        if (newIndex > oldIndex) {
          newIndex -= 1;
        }
        final item = _items.removeAt(oldIndex);
        _items.insert(newIndex, item);
      });
    } catch (e) {
      debugPrint('Error during reordering: $e');
    }
  }

  // Add method to show bottom sheet menu
  void _showBottomSheetMenu() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => BottomMenu(
        title: _getLocalizedCollectionName(),
        items: [
          // Edit collection option
          if (widget.collection['isDefault'] != true)
            BottomMenuItem(
              icon: Icons.edit_outlined,
              title: l10n.editCollection,
              color: Colors.blue,
              onTap: () {
                if (!mounted) return;
                Navigator.of(context).pop();
                _showEditCollectionSheet();
              },
            )
          else
            BottomMenuItem(
              icon: Icons.edit_outlined,
              title: l10n.cannotEditDefaultCollectionMessage,
              color: Colors.grey,
              enabled: false,
            ),
          // Reorder items option
          BottomMenuItem(
            icon: Icons.swap_vert,
            title: l10n.reorder,
            color: _items.isNotEmpty ? Colors.blue : Colors.grey,
            enabled: _items.isNotEmpty,
            onTap: () {
              if (!mounted) return;
              Navigator.of(context).pop();
              _toggleReorderingMode();
            },
          ),
          // Delete option
          if (widget.collection['isDefault'] != true)
            BottomMenuItem(
              icon: Icons.delete_outline,
              title: l10n.deleteCollection,
              color: Colors.red,
              onTap: () {
                if (!mounted) return;
                Navigator.of(context).pop();
                _deleteCollection();
              },
            )
          else
            BottomMenuItem(
              icon: Icons.delete_outline,
              title: l10n.cannotDeleteDefaultCollectionMenuItem,
              color: Colors.grey,
              enabled: false,
            ),
        ],
      ),
    );
  }

  // Add new method to show bottom sheet for item options
  void _showItemOptionsBottomSheet(Map<String, dynamic> place) {
    final l10n = AppLocalizations.of(context)!;
    final placeId = place['id'] ?? '';
    final destinationName = place['name'] ?? l10n.unknownDestination;

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => BottomMenu(
        title: destinationName,
        items: [
          BottomMenuItem(
            icon: Icons.playlist_add,
            title: l10n.addToCollection,
            color: Theme.of(context).primaryColor,
            onTap: () {
              if (!mounted) return;
              Navigator.of(context).pop();
              if (!mounted) return;
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => AddToCollectionSheet(
                  place: place,
                  onSaved: () async {
                    if (!mounted) return;
                    await _loadCollectionItems();
                    widget.onFavoritesUpdated();
                  },
                ),
              );
            },
          ),
          BottomMenuItem(
            icon: Icons.delete_outline,
            title: l10n.delete,
            color: Colors.red,
            onTap: () {
              if (!mounted) return;
              Navigator.of(context).pop();
              _removeDestinationFromCollection(placeId, destinationName);
            },
          ),
        ],
      ),
    );
  }

  // Method to show bottom sheet for editing collection
  void _showEditCollectionSheet() {
    // Get current collection values to pre-populate fields
    String collectionName = widget.collection['name'];
    // Use identifier from the map
    String selectedIconIdentifier = widget.collection['iconIdentifier'];
    Color selectedColor = widget.collection['color'];
    bool isSaving = false;
    
    // Remove availableIcons/Colors lists, use kAvailableIconsMap and _availableColors from library_tab
    // (Assuming _availableColors is accessible or redefined here if needed)
    final List<Color> availableColors = [ // Re-define or pass if needed
      Colors.red, Colors.pink, Colors.purple, Colors.deepPurple, Colors.indigo,
      Colors.blue, Colors.lightBlue, Colors.cyan, Colors.teal, Colors.green,
      Colors.lightGreen, Colors.lime, Colors.yellow, Colors.amber, Colors.orange,
      Colors.deepOrange,
    ];
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final sheetContext = context;
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // Update collection function
            Future<void> updateCollection() async {
              final l10n = AppLocalizations.of(sheetContext)!;
              if (collectionName.trim().isEmpty) {
                // Show validation error for empty name
                ScaffoldMessenger.of(sheetContext).showSnackBar(
                  SnackBar(
                    content: Text(l10n.pleaseEnterCollectionNameMessage),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              
              // Prevent double submission
              if (isSaving) return;
              
              // Update saving state
              setModalState(() {
                isSaving = true;
              });
              
              final navigator = Navigator.of(sheetContext);
              // Capture ScaffoldMessenger before the async gap
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              
              try {
                // Get IconData from map using selected identifier
                final IconData selectedIconData = kAvailableIconsMap[selectedIconIdentifier] ?? Icons.folder;

                // Update collection in Firestore
                await _collectionsService.updateCollection(
                  collectionId: widget.collection['id'],
                  name: collectionName.trim(),
                  icon: selectedIconData, // Pass IconData
                  color: selectedColor,
                );
                
                // Check if the component is still mounted after the await
                if (!mounted) return;
                
                // Close the sheet
                navigator.pop();
                
                // Update collection in the UI state
                setState(() {
                  widget.collection['name'] = collectionName.trim();
                  // Update identifier in the map
                  widget.collection['iconIdentifier'] = selectedIconIdentifier;
                  widget.collection['color'] = selectedColor;
                });
                
                // Show success message using the captured ScaffoldMessenger
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(l10n.collectionUpdatedSuccessfully),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                // Check if the component is still mounted after the await
                if (!mounted) return;
                
                // Show error message using the captured ScaffoldMessenger
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(l10n.errorUpdatingCollection),
                    backgroundColor: Colors.red,
                  ),
                );
                
                // Update saving state if sheet is still open
                if (navigator.canPop()) {
                  setModalState(() {
                    isSaving = false;
                  });
                }
              }
            }
            
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: ThemeUtils.getBottomSheetColor(context),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Builder(
                builder: (BuildContext builderContext) {
                  final l10n = AppLocalizations.of(builderContext)!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  // Header with buttons
                  Padding(
                    padding: EdgeInsets.only(top: 10, left: 16, right: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Close (X) button on the left
                        IconButton(
                          icon: Icon(Icons.close, color: Theme.of(context).iconTheme.color),
                          onPressed: () => Navigator.pop(context),
                        ),
                        
                        // Handle bar in center
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: ThemeUtils.getDividerColor(context),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        
                        // Save button on the right
                        isSaving
                          ? SizedBox(
                              width: 48,
                              height: 48,
                              child: Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : IconButton(
                              icon: Icon(Icons.check, color: Theme.of(context).iconTheme.color),
                              onPressed: updateCollection,
                            ),
                      ],
                    ),
                  ),
                  
                  // Header text
                  Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      l10n.editCollection,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ThmanyahSans',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  
                  // Main content area with form fields
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Collection preview
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: selectedColor.withAlpha((0.2 * 255).round()),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: selectedColor.withAlpha((0.3 * 255).round()),
                                  blurRadius: 15,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Icon(
                              // Get IconData from map
                              kAvailableIconsMap[selectedIconIdentifier] ?? Icons.folder,
                              size: 64,
                              color: selectedColor,
                            ),
                          ),
                          SizedBox(height: 24),
                          
                          // Collection name input
                          TextField(
                            controller: TextEditingController(text: collectionName),
                            decoration: InputDecoration(
                              labelText: l10n.collectionName,
                              hintText: l10n.enterCollectionNameHint,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: Icon(Icons.edit),
                            ),
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            onChanged: (value) {
                              collectionName = value;
                            },
                          ),
                          SizedBox(height: 24),
                          
                          // Icon selection
                          Text(
                            l10n.chooseIcon,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'ThmanyahSans',
                            ),
                          ),
                          SizedBox(height: 12),
                          GridView.builder(
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.0,
                            ),
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: kAvailableIconsMap.length, // Use map length
                            itemBuilder: (context, index) {
                              // Get identifier and IconData from map
                              final identifier = kAvailableIconsMap.keys.elementAt(index);
                              final iconData = kAvailableIconsMap.values.elementAt(index);
                              final isSelected = identifier == selectedIconIdentifier; // Compare identifiers
                              
                              return InkWell(
                                onTap: () {
                                  setModalState(() {
                                    selectedIconIdentifier = identifier; // Store identifier
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? selectedColor.withAlpha((0.2 * 255).round())
                                        : ThemeUtils.getPlaceholderColor(context),
                                    borderRadius: BorderRadius.circular(12),
                                    border: isSelected
                                        ? Border.all(color: selectedColor, width: 2)
                                        : null,
                                    boxShadow: [
                                      BoxShadow(
                                        color: ThemeUtils.getCardShadowColor(context),
                                        blurRadius: 3,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    iconData, // Use IconData from map
                                    color: isSelected ? selectedColor : ThemeUtils.getSecondaryTextColor(context),
                                    size: 32,
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 24),
                          
                          // Color selection
                          Text(
                            l10n.chooseColor,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'ThmanyahSans',
                            ),
                          ),
                          SizedBox(height: 12),
                          GridView.builder(
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.0,
                            ),
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: availableColors.length,
                            itemBuilder: (context, index) {
                              final color = availableColors[index];
                              final isSelected = color == selectedColor;
                              
                              return InkWell(
                                onTap: () {
                                  setModalState(() {
                                    selectedColor = color;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? Colors.white : color.withAlpha((0.5 * 255).round()),
                                      width: isSelected ? 3 : 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: color.withAlpha((0.4 * 255).round()),
                                        blurRadius: isSelected ? 8 : 4,
                                        spreadRadius: isSelected ? 2 : 0,
                                      ),
                                    ],
                                  ),
                                  child: isSelected
                                    ? Icon(Icons.check, color: Colors.white, size: 24)
                                    : null,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
                },
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Before building the UI, ensure we have valid icon identifier and color
    // Retrieve identifier
    String collectionIconIdentifier;
    if (widget.collection['iconIdentifier'] is String) {
      collectionIconIdentifier = widget.collection['iconIdentifier'];
    } else {
      collectionIconIdentifier = 'folder'; // Default identifier
      debugPrint('Invalid icon identifier in collection screen: ${widget.collection['iconIdentifier']}');
    }
    
    Color collectionColor;
    if (widget.collection['color'] is Color) {
      collectionColor = widget.collection['color'];
    } else if (widget.collection['color'] is int) {
      collectionColor = Color(widget.collection['color']);
    } else {
      collectionColor = Theme.of(context).primaryColor;
      debugPrint('Invalid color in collection screen: ${widget.collection['color']}');
    }
    
    // Update the collection map with validated values if necessary
    widget.collection['iconIdentifier'] = collectionIconIdentifier;
    widget.collection['color'] = collectionColor;
    
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // Use the SecondaryAppBar instead of SliverAppBar
          SecondaryAppBar(
            title: _getLocalizedCollectionName(),
            backgroundColor: collectionColor,
            titleColor: Colors.white,
            showTitle: _showAppBarTitle,
            titleOpacity: _appBarTitleOpacity,
            isSpecialMode: _isReorderingMode,
            specialModeName: l10n.edit,
            onLeadingPressed: _isReorderingMode 
                ? _cancelReordering
                : null,
            onSpecialModeAction: _saveNewItemsOrder,
            actions: [
              SecondaryAppBarAction(
                icon: Icons.more_vert,
                onPressed: _showBottomSheetMenu,
                tooltip: l10n.more,
              ),
              SizedBox(width: 8),
            ],
            flexibleSpaceBackground: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    collectionColor,
                    collectionColor.withAlpha((0.7 * 255).round()),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: _isLoading
          ? _buildShimmerLoading(collectionColor) // Replace CircularProgressIndicator with shimmer loading
          // Pass identifier and color
          : _buildCollectionContent(collectionIconIdentifier, collectionColor),
      ),
    );
  }
  
  // Add shimmer effect widget
  Widget _shimmerGradient(Widget child) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                ThemeUtils.getPlaceholderColor(context),
                ThemeUtils.getPlaceholderColorLight(context),
                ThemeUtils.getPlaceholderColor(context),
              ],
              stops: const [0.1, 0.5, 0.9],
              begin: Alignment(-1.0 + 2 * _shimmerController.value, 0),
              end: Alignment(1.0 + 2 * _shimmerController.value, 0),
            ).createShader(bounds);
          },
          child: child!,
        );
      },
      child: child,
    );
  }
  
  // Add skeleton loading widget
  Widget _buildShimmerLoading(Color collectionColor) {
    return CustomScrollView(
      controller: _scrollController,
      physics: BouncingScrollPhysics(),
      slivers: [
        // Collection header skeleton
        SliverToBoxAdapter(
          child: Container(
            color: collectionColor.withAlpha((0.1 * 255).round()),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 16),
                  
                  // Collection icon skeleton
                  _shimmerGradient(
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getCardColor(context),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  
                  // Collection name skeleton
                  _shimmerGradient(
                    Container(
                      width: 200,
                      height: 30,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getCardColor(context),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  
                  // User info skeleton
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // User profile image skeleton
                      _shimmerGradient(
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ThemeUtils.getCardColor(context),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      
                      // Username skeleton
                      _shimmerGradient(
                        Container(
                          width: 100,
                          height: 16,
                          decoration: BoxDecoration(
                            color: ThemeUtils.getCardColor(context),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  
                  // Place count skeleton
                  _shimmerGradient(
                    Container(
                      width: 60,
                      height: 16,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getCardColor(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
        
        // Collection items skeleton
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              // Create 8 skeleton items
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: _shimmerGradient(
                  Container(
                    height: 84, // Match height of CollectionItemWidget
                    decoration: BoxDecoration(
                      color: ThemeUtils.getCardColor(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        // Number placeholder
                        Container(width: 30),
                        
                        // Image placeholder
                        Container(
                          margin: EdgeInsets.all(12),
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                        ),
                        SizedBox(width: 16),
                        
                        // Content placeholders
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: double.infinity,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                width: 120,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    width: 70,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Container(
                                    width: 60,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        // Options button placeholder
                        Container(width: 40),
                      ],
                    ),
                  ),
                ),
              );
            },
            childCount: 8, // Show 8 skeleton items
          ),
        ),
        
        // Bottom padding
        SliverToBoxAdapter(
          child: SizedBox(height: 100),
        ),
      ],
    );
  }

  // Update method signature to accept identifier
  Widget _buildCollectionContent(String iconIdentifier, Color collectionColor) {
    final l10n = AppLocalizations.of(context)!;
    // Get proper icon and color for the collection - Already done in build method
    
    if (_items.isEmpty) {
      return CustomScrollView(
        controller: _scrollController,
        physics: BouncingScrollPhysics(),
        slivers: [
          // Collection header - same as full view
          SliverToBoxAdapter(
            child: Container(
              color: collectionColor.withAlpha((0.1 * 255).round()), // Use passed color
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 16),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: collectionColor.withAlpha((0.2 * 255).round()), // Use passed color
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: collectionColor.withAlpha((0.3 * 255).round()), // Use passed color
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        // Get IconData from map
                        kAvailableIconsMap[iconIdentifier] ?? Icons.folder,
                        size: 64,
                        color: collectionColor, // Use passed color
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      _getLocalizedCollectionName(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                    // Add user info section here (like Spotify's "By Username")
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // User profile image
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[300],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: _userProfileUrl != null && _userProfileUrl!.isNotEmpty
                              ? Image.network(
                                  _userProfileUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => 
                                    Icon(Icons.person, size: 18, color: Colors.grey[700]),
                                )
                              : Icon(Icons.person, size: 18, color: Colors.grey[700]),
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
                            color: Colors.grey[700],
                            fontFamily: 'ThmanyahSans',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      l10n.destinationCount(0),
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          
          // Empty state message
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0, vertical: 40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: 40),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_location_alt_outlined,
                      size: 40,
                      color: widget.collection['color'],
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    l10n.noDestinationsInCollection(_getLocalizedCollectionName()),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    l10n.addDestinationsToCollection(_getLocalizedCollectionName()),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      // Check mounted before interacting with Navigator
                      if (!mounted) return;
                      
                      // Navigate directly to explore tab without popping first
                      if (widget.navigateToExplore != null) {
                        widget.navigateToExplore!();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.collection['color'],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      l10n.exploreDestinations,
                      style: TextStyle(
                        fontFamily: 'ThmanyahSans',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    
    // Pass identifier and color
    return _isReorderingMode
        ? _buildReorderableList(iconIdentifier, collectionColor)
        : _buildCollectionItemsView(iconIdentifier, collectionColor);
  }

  Widget _buildCollectionItemsView(String iconIdentifier, Color collectionColor) {
    final l10n = AppLocalizations.of(context)!;
    return CustomScrollView(
      controller: _scrollController,
      physics: BouncingScrollPhysics(),
      slivers: [
        // Collection header
        SliverToBoxAdapter(
          child: Container(
            color: collectionColor.withAlpha((0.1 * 255).round()), // Use passed color
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 16),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: collectionColor.withAlpha((0.2 * 255).round()), // Use passed color
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: collectionColor.withAlpha((0.3 * 255).round()), // Use passed color
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      // Get IconData from map
                      kAvailableIconsMap[iconIdentifier] ?? Icons.folder,
                      size: 64,
                      color: collectionColor, // Use passed color
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    _getLocalizedCollectionName(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  // Add user info section here
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // User profile image
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[300],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: _userProfileUrl != null && _userProfileUrl!.isNotEmpty
                            ? Image.network(
                                _userProfileUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => 
                                  Icon(Icons.person, size: 18, color: Colors.grey[700]),
                              )
                            : Icon(Icons.person, size: 18, color: Colors.grey[700]),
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
                          color: Colors.grey[700],
                          fontFamily: 'ThmanyahSans',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    l10n.destinationCount(_items.length),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  SizedBox(height: 16), // Reduced height from 24 to 16
                ],
              ),
            ),
          ),
        ),
        
        // List of collection items (like tracks in a playlist)
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index < _items.length) {
                final place = _items[index];
                // Use the new CollectionItemWidget
                return CollectionItemWidget(
                  key: ValueKey(place['id'] ?? index), // Ensure keys are stable if place['id'] exists
                  place: place,
                  index: index,
                  userLocation: widget.userLocation,
                  onOptionsTap: () {
                    // Check mounted before showing bottom sheet
                    if (!mounted) return;
                    _showItemOptionsBottomSheet(place);
                  },
                  // onTap is handled by the default behavior inside CollectionItemWidget
                );
              }
              return SizedBox.shrink(); // Safety check
            },
            childCount: _items.length,
          ),
        ),

        // Bottom padding
        SliverToBoxAdapter(
          child: SizedBox(height: 100),
        ),
      ],
    );
  }

  // Build reorderable list when in reordering mode
  Widget _buildReorderableList(String iconIdentifier, Color collectionColor) {
    final l10n = AppLocalizations.of(context)!;
    if (_items.isEmpty) {
      return CustomScrollView(
        controller: _scrollController,
        physics: BouncingScrollPhysics(),
        slivers: [
          // Collection header - same as full view
          SliverToBoxAdapter(
            child: Container(
              color: collectionColor.withAlpha((0.1 * 255).round()), // Use passed color
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 16),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: collectionColor.withAlpha((0.2 * 255).round()), // Use passed color
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: collectionColor.withAlpha((0.3 * 255).round()), // Use passed color
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        // Get IconData from map
                        kAvailableIconsMap[iconIdentifier] ?? Icons.folder,
                        size: 64,
                        color: collectionColor, // Use passed color
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      _getLocalizedCollectionName(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                    // Add user info section here (like Spotify's "By Username")
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // User profile image
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[300],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: _userProfileUrl != null && _userProfileUrl!.isNotEmpty
                              ? Image.network(
                                  _userProfileUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => 
                                    Icon(Icons.person, size: 18, color: Colors.grey[700]),
                                )
                              : Icon(Icons.person, size: 18, color: Colors.grey[700]),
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
                            color: Colors.grey[700],
                            fontFamily: 'ThmanyahSans',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      l10n.destinationCount(0),
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          
          // Empty state message for reordering mode
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0, vertical: 40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: 40),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_location_alt_outlined,
                      size: 40,
                      color: widget.collection['color'],
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    l10n.noDestinationsInCollection(_getLocalizedCollectionName()),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    l10n.addDestinationsToCollection(_getLocalizedCollectionName()),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      // Check mounted before interacting with Navigator
                      if (!mounted) return;
                      
                      // Navigate directly to explore tab without popping first
                      if (widget.navigateToExplore != null) {
                        widget.navigateToExplore!();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.collection['color'],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      l10n.exploreDestinations,
                      style: TextStyle(
                        fontFamily: 'ThmanyahSans',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    
    return ReorderableListView.builder(
      padding: EdgeInsets.only(top: 16, bottom: 100),
      itemCount: _items.length,
      onReorder: _onReorder, // Ensure _onReorder checks mounted
      itemBuilder: (context, index) {
        final place = _items[index];
        // Use the _buildReorderableItem helper for now, or create a separate reorderable widget later
        return _buildReorderableItem(place, index);
      },
    );
  }

  // Build item for reorderable list (Keep this or create a new ReorderableCollectionItemWidget)
  Widget _buildReorderableItem(Map<String, dynamic> place, int index) {
    final l10n = AppLocalizations.of(context)!;
    final placeId = place['id'] ?? '';
    final destinationName = place['name'] ?? l10n.unknownDestination;
    final imageUrl = place['imageUrl'] ?? '';
    
    return Container(
      key: ValueKey(placeId),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Row(
          children: [
            // Drag handle
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(
                Icons.drag_handle_rounded,
                color: ThemeUtils.getSecondaryTextColor(context),
              ),
            ),
            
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
                          child: Icon(Icons.place, size: 24, color: ThemeUtils.getSecondaryTextColor(context)),
                        ),
                      )
                    : Center(
                        child: Icon(Icons.place, size: 24, color: ThemeUtils.getSecondaryTextColor(context)),
                      ),
              ),
            ),
            SizedBox(width: 16),
            
            // Place name
            Expanded(
              child: Text(
                destinationName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'ThmanyahSans',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
