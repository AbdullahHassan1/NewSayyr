import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/constants/app_icons.dart'; // Import constants
import 'package:sayyr/services/collections_service.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/widgets/input_field.dart';

class CreateCollectionSheet extends StatefulWidget {
  final CollectionsService collectionsService;
  final VoidCallback onCollectionCreated;
  // Add callback that receives the new collection data for navigation
  final Function(Map<String, dynamic>)? onNavigateToCollection;

  const CreateCollectionSheet({
    super.key,
    required this.collectionsService,
    required this.onCollectionCreated,
    this.onNavigateToCollection, // Optional callback to navigate to the new collection
  });

  @override
  State<CreateCollectionSheet> createState() => _CreateCollectionSheetState();
}

class _CreateCollectionSheetState extends State<CreateCollectionSheet> {
  final TextEditingController _nameController = TextEditingController();
  // Start with the identifier of the first icon in the map
  String _selectedIconIdentifier = kAvailableIconsMap.keys.first;
  // Available colors for collections
  final List<Color> _availableColors = [
    Colors.red, Colors.pink, Colors.purple, Colors.deepPurple, Colors.indigo,
    Colors.blue, Colors.lightBlue, Colors.cyan, Colors.teal, Colors.green,
    Colors.lightGreen, Colors.lime, Colors.yellow, Colors.amber, Colors.orange,
    Colors.deepOrange,
  ];
  late Color _selectedColor; // Initialize in initState

  @override
  void initState() {
    super.initState();
    _selectedColor = _availableColors[0]; // Initialize selected color
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Show validation error inside the bottom sheet
  void _showValidationErrorInSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Show a toast-like message at the top of the sheet
    OverlayState? overlay = Overlay.of(context);
    OverlayEntry? entry;

    entry = OverlayEntry(
      builder: (context) => Positioned(
        // Adjust position relative to the sheet's context
        top: MediaQuery.of(context).viewInsets.bottom + 60, // Position above keyboard or near top
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: ThemeUtils.getCardShadowColor(context),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.pleaseEnterCollectionName,
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'ThmanyahSans',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);

    // Remove the overlay after some time
    Future.delayed(Duration(seconds: 2), () {
      entry?.remove();
    });
  }

  // Create collection function
  Future<void> _createCollection(BuildContext sheetContext) async {
    final l10n = AppLocalizations.of(sheetContext)!;
    if (_nameController.text.trim().isNotEmpty) {
      final NavigatorState sheetNavigator = Navigator.of(sheetContext);
      final mainContext = context;
      // Capture root navigator and messenger state to avoid using BuildContext asynchronously
      final NavigatorState rootNavigator = Navigator.of(mainContext);
      final ScaffoldMessengerState scaffoldMessengerState = ScaffoldMessenger.of(mainContext);
      
      // Get the IconData from the map using the selected identifier
      final IconData selectedIconData = kAvailableIconsMap[_selectedIconIdentifier] ?? Icons.folder;

      // Show loading indicator
      showDialog(
        context: mainContext,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return Center(child: CircularProgressIndicator());
        },
      );

      try {
        // Perform async create
        final newCollectionData = await widget.collectionsService.createCollection(
          name: _nameController.text.trim(),
          icon: selectedIconData,
          color: _selectedColor,
        );

        if (!mounted) return;

        // Hide loading indicator
        rootNavigator.pop();
        // Close the bottom sheet
        sheetNavigator.pop();
        // Notify parent of new collection
        widget.onCollectionCreated();

        // Navigate to the newly created collection if provided
        if (widget.onNavigateToCollection != null) {
          final collectionUiMap = {
            'id': newCollectionData.id,
            'name': newCollectionData.name,
            'iconIdentifier': _selectedIconIdentifier,
            'color': _selectedColor,
            'count': 0,
            'isDefault': false,
          };
          widget.onNavigateToCollection!(collectionUiMap);
        }

        // Show success message using captured messenger
        scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text(l10n.collectionCreatedSuccessfully),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } catch (e) {
        if (!mounted) return;

        // Hide loading indicator
        rootNavigator.pop();
        // Close the bottom sheet
        sheetNavigator.pop();
        // Show error message using captured messenger
        scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('${l10n.errorCreatingCollection}: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        debugPrint('Error creating collection: $e');
      }
    } else {
      // Check mounted state before showing validation error
      if (!mounted) return;
      // Show validation error within the sheet using the sheet's context
      _showValidationErrorInSheet(sheetContext);
    }
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Use StatefulBuilder to manage the sheet's internal state updates
    // for selected icon/color without rebuilding the whole parent widget.
    return StatefulBuilder(
      builder: (BuildContext sheetContext, StateSetter setModalState) {
        return Container(
          // Adjust height considering keyboard
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          height: MediaQuery.of(sheetContext).size.height * 0.85,
          decoration: BoxDecoration(
            color: ThemeUtils.getBottomSheetColor(context),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  // Header row with close (X) and confirm (check) buttons
                  Padding(
                    padding: EdgeInsets.only(top: 10, left: 16, right: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Close (X) button on the left
                        IconButton(
                          icon: Icon(Icons.close, color: Theme.of(context).iconTheme.color),
                          onPressed: () => Navigator.pop(sheetContext), // Use sheetContext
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

                        // Confirm (check) button on the right - now with matching color
                        IconButton(
                          icon: Icon(Icons.check, color: Theme.of(context).iconTheme.color),
                          onPressed: () => _createCollection(sheetContext), // Pass sheetContext
                        ),
                      ],
                    ),
                  ),

                  // Header
                  Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      l10n.newCollection,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                  ),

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
                              color: _selectedColor.withAlpha((0.2 * 255).round()),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: _selectedColor.withAlpha((0.3 * 255).round()),
                                  blurRadius: 15,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Icon(
                              // Get IconData from map
                              kAvailableIconsMap[_selectedIconIdentifier] ?? Icons.folder,
                              size: 64,
                              color: _selectedColor,
                            ),
                          ),
                          SizedBox(height: 24),

                          // Collection name input
                          CustomInputField(
                            label: l10n.collectionName,
                            hintText: l10n.enterCollectionNameHint,
                            controller: _nameController,
                            prefixIcon: Icons.edit,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.pleaseEnterCollectionName;
                              }
                              return null;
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
                            itemCount: kAvailableIconsMap.length,
                            itemBuilder: (context, index) {
                              final identifier = kAvailableIconsMap.keys.elementAt(index);
                              final iconData = kAvailableIconsMap.values.elementAt(index);
                              final isSelected = identifier == _selectedIconIdentifier;

                              return InkWell(
                                onTap: () {
                                  setModalState(() { // Use setModalState from StatefulBuilder
                                    _selectedIconIdentifier = identifier;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? _selectedColor.withAlpha((0.2 * 255).round())
                                        : ThemeUtils.getPlaceholderColor(context),
                                    borderRadius: BorderRadius.circular(12),
                                    border: isSelected
                                        ? Border.all(color: _selectedColor, width: 2)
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
                                    iconData,
                                    color: isSelected ? _selectedColor : ThemeUtils.getSecondaryTextColor(context),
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
                            itemCount: _availableColors.length,
                            itemBuilder: (context, index) {
                              final color = _availableColors[index];
                              final isSelected = color == _selectedColor;

                              return InkWell(
                                onTap: () {
                                  setModalState(() { // Use setModalState from StatefulBuilder
                                    _selectedColor = color;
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
              ),
            ],
          ),
        );
      },
    );
  }
}
