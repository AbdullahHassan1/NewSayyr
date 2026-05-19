import 'package:flutter/material.dart';
import 'package:sayyr/models/collection.dart';
import 'package:sayyr/services/collections_service.dart';
import 'package:sayyr/services/collection_items_service.dart';
import 'package:sayyr/utils/logger.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/constants/app_icons.dart'; // Import the icon map
import 'package:sayyr/gen_l10n/app_localizations.dart';

class AddToCollectionSheet extends StatefulWidget {
  final Map<String, dynamic> place;
  final Function onSaved;
  
  const AddToCollectionSheet({
    super.key,
    required this.place,
    required this.onSaved,
  });

  @override
  State<AddToCollectionSheet> createState() => _AddToCollectionSheetState();
}

class _AddToCollectionSheetState extends State<AddToCollectionSheet> {
  final CollectionsService _collectionsService = CollectionsService();
  final CollectionItemsService _collectionItemsService = CollectionItemsService();
  
  List<Collection> _collections = [];
  List<String> _selectedCollectionIds = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCollections();
  }
  
  String _getLocalizedCollectionName(Collection collection) {
    final l10n = AppLocalizations.of(context)!;
    if (collection.isDefault || collection.name == 'المفضلة') {
      return l10n.favorites;
    }
    return collection.name;
  }
  
  Future<void> _loadCollections() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Get all user collections
      final collections = await _collectionsService.getCollections();
      
      // For each collection, check if the place is already in it
      List<String> selectedIds = [];
      for (Collection collection in collections) {
        final isInCollection = await _collectionItemsService.isDestinationInCollection(
          collectionId: collection.id,
          placeId: widget.place['id'],
        );
        
        if (isInCollection) {
          selectedIds.add(collection.id);
        }
      }
      
      setState(() {
        _collections = collections;
        _selectedCollectionIds = selectedIds;
        _isLoading = false;
      });
    } catch (e) {
      logger.e('Error loading collections: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _toggleCollection(String collectionId) {
    setState(() {
      if (_selectedCollectionIds.contains(collectionId)) {
        _selectedCollectionIds.remove(collectionId);
      } else {
        _selectedCollectionIds.add(collectionId);
      }
    });
  }
  
  Future<void> _saveToCollections() async {
    setState(() {
      _isSaving = true;
    });
    
    try {
      int addedCount = 0;
      int removedCount = 0;
      String? lastAddedCollection;
      String? lastRemovedCollection;
      final destinationName = widget.place['name'] ?? '';
      
      // For each collection, check if it was previously selected
      for (Collection collection in _collections) {
        final wasSelected = await _collectionItemsService.isDestinationInCollection(
          collectionId: collection.id,
          placeId: widget.place['id'],
        );
        
        final isSelected = _selectedCollectionIds.contains(collection.id);
        
        // Add to collection if newly selected
        if (isSelected && !wasSelected) {
          await _collectionItemsService.addDestinationToCollection(
            collectionId: collection.id,
            place: widget.place,
          );
          addedCount++;
          lastAddedCollection = _getLocalizedCollectionName(collection);
        }
        // Remove from collection if deselected
        else if (!isSelected && wasSelected) {
          await _collectionItemsService.removeDestinationFromCollection(
            collectionId: collection.id,
            placeId: widget.place['id'],
          );
          removedCount++;
          lastRemovedCollection = _getLocalizedCollectionName(collection);
        }
      }
      
      // Check if the widget is still mounted before interacting with context
      if (!mounted) return;
      
      // Show success message based on what happened
      final l10n = AppLocalizations.of(context)!;
      String message;
      
      if (addedCount > 0 && removedCount == 0) {
        if (addedCount == 1 && lastAddedCollection != null) {
          message = l10n.addedToCollectionSuccess(destinationName, lastAddedCollection);
        } else {
          message = l10n.savedToCollections;
        }
      } else if (removedCount > 0 && addedCount == 0) {
        if (removedCount == 1 && lastRemovedCollection != null) {
          message = l10n.removedFromCollectionSuccess(destinationName, lastRemovedCollection);
        } else {
          message = l10n.savedToCollections;
        }
      } else if (addedCount > 0 && removedCount > 0) {
        message = l10n.savedToCollections;
      } else {
        // No changes made
        message = l10n.savedToCollections;
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      
      widget.onSaved();
      Navigator.pop(context);
    } catch (e) {
      logger.e('Error saving to collections: $e');
      // Check if the widget is still mounted before interacting with context
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorSavingDestination),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // Check if the widget is still mounted before updating state
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: ThemeUtils.getBottomSheetColor(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header row with close (X) and confirm (check) buttons - matching the create collection sheet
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
                    color: ThemeUtils.getBorderColor(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                
                // Confirm (check) button on the right
                _isSaving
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
                      onPressed: _saveToCollections,
                    ),
              ],
            ),
          ),
          
          // Title
          Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              l10n.addToCollection,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'ThmanyahSans',
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Loading indicator
          if (_isLoading)
            Expanded(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          
          // Collections list
          if (!_isLoading)
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  children: _collections.map((collection) {
                    final isSelected = _selectedCollectionIds.contains(collection.id);
                    // Get the icon data from the map using the identifier, fallback to 'folder'
                    final IconData iconData = kAvailableIconsMap[collection.iconIdentifier] ?? kAvailableIconsMap['folder']!;
                    
                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isSelected 
                          ? collection.color.withAlpha((255 * 0.1).round()) // Changed from withOpacity(0.1)
                          : ThemeUtils.getPlaceholderColorLight(context),
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected
                          ? Border.all(color: collection.color, width: 2)
                          : Border.all(color: ThemeUtils.getBorderColor(context), width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected 
                              ? collection.color.withAlpha((255 * 0.2).round()) // Changed from withOpacity(0.2)
                              : ThemeUtils.getCardShadowColor(context),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: () => _toggleCollection(collection.id),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // Collection icon
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: collection.color.withAlpha((255 * 0.2).round()), // Changed from withOpacity(0.2)
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  iconData, // Use the retrieved IconData
                                  color: collection.color,
                                  size: 28,
                                ),
                              ),
                              SizedBox(width: 16),
                              
                              // Collection name
                              Expanded(
                                child: Text(
                                  _getLocalizedCollectionName(collection),
                                  style: TextStyle(
                                    fontFamily: 'ThmanyahSans',
                                    fontSize: 16,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ),
                              
                              // Checkbox
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected 
                                    ? collection.color
                                    : Colors.transparent,
                                  border: isSelected
                                    ? null
                                    : Border.all(color: ThemeUtils.getBorderColor(context), width: 2),
                                ),
                                child: isSelected
                                  ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 16,
                                    )
                                  : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
