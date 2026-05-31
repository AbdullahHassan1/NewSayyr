import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/widgets/primary_app_bar.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sayyr/models/plan.dart';
import 'package:sayyr/services/plans_service.dart';
import 'package:sayyr/widgets/create_plan_sheet.dart';
import 'package:sayyr/screens/home/tabs/plans/plan_details.dart';
import 'package:intl/intl.dart' as intl; // For date formatting
import 'package:sayyr/app/router.dart'; // Add import for AppRouter
import 'package:shimmer/shimmer.dart'; // Add import for Shimmer

class PlansTab extends StatefulWidget {
  final Function? setCurrentTabIndex;

  const PlansTab({super.key, this.setCurrentTabIndex});

  @override
  State<PlansTab> createState() => _PlansTabState();
}

class _PlansTabState extends State<PlansTab> {
  
  List<Plan> _plans = [];
  List<Plan> _filteredPlans = [];
  bool _isLoadingPlans = true;

  // Search related variables
  bool _isSearchActive = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadSavedLocation();
    
    // Load plans
    _loadPlans();
    
    // Add listener for search text changes
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      _filterPlans();
    });
  }

  TextDirection _getTextDirection(String text) {
    if (text.isEmpty) return TextDirection.ltr;
    
    // Check if the first character is Arabic
    final firstChar = text.codeUnitAt(0);
    // Arabic Unicode range: 0x0600 to 0x06FF
    if (firstChar >= 0x0600 && firstChar <= 0x06FF) {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }

  void _filterPlans() {
    if (_searchQuery.isEmpty) {
      _filteredPlans = List.from(_plans);
    } else {
      _filteredPlans = _plans.where((plan) {
        final name = plan.name.toString().toLowerCase();
        return name.contains(_searchQuery);
      }).toList();
    }
  }

  void _toggleSearchMode() {
    setState(() {
      _isSearchActive = !_isSearchActive;
      if (!_isSearchActive) {
        // Clear search when exiting search mode
        _searchController.clear();
        _searchQuery = '';
        _filterPlans(); // Reset filter
      } else {
        // Initialize filtered plans when entering search mode
        _filterPlans();
      }
    });
  }

  Future<void> _loadSavedLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final double? lat = prefs.getDouble('user_lat');
      final double? lng = prefs.getDouble('user_lng');

      if (lat != null && lng != null) {
        if (mounted) {
          setState(() {
          });
        }
        debugPrint('Plans tab loaded location: $lat, $lng');
      }
    } catch (e) {
      debugPrint('Error loading location in plans tab: $e');
    }
  }

  void _handleLocationChanged(LatLng location, String address, String neighborhood) async {
    debugPrint("Address changed in plans tab: $location, $neighborhood, $address");

    final messenger = ScaffoldMessenger.of(context);
    final isMounted = mounted;

    if (isMounted) {
      setState(() {
      });
    }

    await _saveLocationToPrefs(location);

    if (!isMounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text('تم تغيير الموقع إلى $neighborhood'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: EdgeInsets.all(20),
      ),
    );
  }

  Future<void> _saveLocationToPrefs(LatLng location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('user_lat', location.latitude);
      await prefs.setDouble('user_lng', location.longitude);
    } catch (e) {
      debugPrint('Error saving location to SharedPreferences: $e');
    }
  }

  // Load plans data from the PlansService
  Future<void> _loadPlans() async {
    setState(() {
      _isLoadingPlans = true;
    });
    
    try {
      final plans = await PlansService.getPlans();
      
      if (!mounted) return;
      
      setState(() {
        _plans = plans;
        _filterPlans(); // Apply any current search filter
        _isLoadingPlans = false;
      });
    } catch (e) {
      debugPrint('Error loading plans: $e');
      
      if (!mounted) return;
      
      setState(() {
        _plans = [];
        _filteredPlans = [];
        _isLoadingPlans = false;
      });
    }
  }

  // Show bottom sheet to create a new plan
  void _showCreatePlanSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Make the bottom sheet expandable
      backgroundColor: Colors.transparent, // Transparent background to show rounded corners
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            // Adjust for keyboard
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: CreatePlanSheet(
            onPlanCreated: _handlePlanCreated,
          ),
        );
      },
    );
  }
  
  // Handle when a new plan is created
  void _handlePlanCreated(Plan newPlan) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final success = await PlansService.savePlan(newPlan);
      
      if (success && mounted) {
        // Use AppRouter to navigate to plan details
        final appRouterState = AppRouter.of(context);
        if (appRouterState != null) {
          // Navigate to the plan details screen using AppRouter
          appRouterState.pushToCurrentTab(
            PlanDetailsPage(plan: newPlan),
          );
        } else {
          // Fallback to standard navigation if AppRouter isn't available
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlanDetailsPage(plan: newPlan),
            ),
          ).then((_) {
            // Refresh plans list when returning from details
            _loadPlans();
          });
        }
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.planCreatedSuccessfully,
              style: TextStyle(fontFamily: 'ThmanyahSans'),
              textAlign: TextAlign.center,
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: EdgeInsets.all(20),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error creating plan: $e');
      
      if (!mounted) return;
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.errorCreatingPlan,
            style: TextStyle(fontFamily: 'ThmanyahSans'),
            textAlign: TextAlign.center,
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(20),
        ),
      );
    }
  }
  
  // Navigate to plan details
  void _navigateToPlanDetails(Plan plan) {
    final appRouterState = AppRouter.of(context);
    if (appRouterState != null) {
      // Switch to Plans tab if not already there (index 1)
          appRouterState.setCurrentIndex(3);
      
      // Navigate to the plan details screen
      appRouterState.pushToCurrentTab(
        PlanDetailsPage(
          plan: plan,
        ),
      );
    } else {
      // Fallback to standard navigation if main navigation isn't available
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PlanDetailsPage(plan: plan),
        ),
      ).then((_) {
        // Refresh plans list when returning from details
        _loadPlans();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          PrimaryAppBar(
            showLocationSelector: true,
            onLocationChanged: _handleLocationChanged,
            showSearch: true,
            actions: [],
          ),
        ],
        body: _isLoadingPlans
            ? _buildShimmerLoading() // Replace with shimmer loading
            : _buildPlansList(),
      ),
    );
  }

  // Shimmer loading effect for plans
  Widget _buildShimmerLoading() {
    return ListView(
      padding: EdgeInsets.only(bottom: 100),
      children: [
        // Shimmer header
        Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Shimmer.fromColors(
                baseColor: ThemeUtils.getPlaceholderColor(context),
                highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                child: Container(
                  width: 80,
                  height: 30,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              Row(
                children: [
                  Shimmer.fromColors(
                    baseColor: ThemeUtils.getPlaceholderColor(context),
                    highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getPlaceholderColorLight(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Shimmer.fromColors(
                    baseColor: ThemeUtils.getPlaceholderColor(context),
                    highlightColor: ThemeUtils.getPlaceholderColorLight(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: ThemeUtils.getPlaceholderColorLight(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Shimmer plan cards
        Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Column(
            children: List.generate(
              4, // Show 4 skeleton items
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildShimmerPlanCard(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Single shimmer plan card
  Widget _buildShimmerPlanCard() {
    return Shimmer.fromColors(
      baseColor: ThemeUtils.getPlaceholderColor(context),
      highlightColor: ThemeUtils.getPlaceholderColorLight(context),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Container(
          width: double.infinity,
          height: 120,
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Plan icon placeholder
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: ThemeUtils.getPlaceholderColorLight(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Plan name placeholder
                        Container(
                          width: 150,
                          height: 20,
                          decoration: BoxDecoration(
                            color: ThemeUtils.getPlaceholderColorLight(context),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(height: 8),
                        // Destinations count placeholder
                        Container(
                          width: 70,
                          height: 15,
                          decoration: BoxDecoration(
                            color: ThemeUtils.getPlaceholderColorLight(context),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Container(height: 1, color: ThemeUtils.getPlaceholderColorLight(context)), // Divider placeholder
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // View details placeholder
                  Container(
                    width: 80,
                    height: 15,
                    decoration: BoxDecoration(
                      color: ThemeUtils.getPlaceholderColorLight(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  // Date placeholder
                  Container(
                    width: 60,
                    height: 15,
                    decoration: BoxDecoration(
                      color: ThemeUtils.getPlaceholderColorLight(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildPlansList() {
    return ListView(
      padding: EdgeInsets.only(bottom: 100),
      children: [
        // Title or Search bar
        Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: _isSearchActive
              ? _buildSearchBar()
              : _buildPlansHeader(),
        ),

        // Display plans or empty state
        Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: _filteredPlans.isEmpty
              ? _searchQuery.isNotEmpty
                  ? SizedBox(
                      height: MediaQuery.of(context).size.height - 300, // Take up available space
                      child: _buildNoSearchResults(),
                    )
                  : _buildEmptyPlansState()
              : _buildPlanItems(),
        ),
      ],
    );
  }

  Widget _buildPlanItems() {
    return Column(
      children: [
        for (var plan in _filteredPlans)
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _buildPlanCard(plan),
          ),
      ],
    );
  }

  Widget _buildPlanCard(Plan plan) {
    final l10n = AppLocalizations.of(context)!;
    // Format date
    final dateFormat = intl.DateFormat('dd MMM yyyy');
    final formattedDate = dateFormat.format(plan.createdAt);
    
    // Use the same blue color as in plan details
    final planColor = Colors.blue;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: () => _navigateToPlanDetails(plan),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Plan icon container (matching the details page style)
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: planColor.withAlpha((0.2 * 255).round()),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: planColor.withAlpha((0.2 * 255).round()),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.map_outlined,
                      size: 28,
                      color: planColor,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          plan.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'ThmanyahSans',
                          ),
                          textAlign: TextAlign.right,
                        ),
                        SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${plan.destinations.length} ${plan.destinations.length == 1 ? l10n.destination : l10n.destinations}',
                              style: TextStyle(
                                fontSize: 14,
                                color: ThemeUtils.getSecondaryTextColor(context),
                                fontFamily: 'ThmanyahSans',
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.place_outlined, size: 14, color: ThemeUtils.getSecondaryTextColor(context)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Divider(height: 1, thickness: 1, color: ThemeUtils.getDividerColor(context)),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // View details "button"
                  Row(
                    children: [
                      Text(
                        l10n.viewDetails,
                        style: TextStyle(
                          fontSize: 13,
                          color: planColor,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'ThmanyahSans',
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, size: 12, color: planColor),
                    ],
                  ),
                  // Date info
                  Row(
                    children: [
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: ThemeUtils.getSecondaryTextColor(context),
                          fontFamily: 'ThmanyahSans',
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.calendar_today, size: 14, color: ThemeUtils.getSecondaryTextColor(context)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlansHeader() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.yourPlans,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'ThmanyahSans',
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.search, color: Theme.of(context).iconTheme.color),
              onPressed: _toggleSearchMode,
              tooltip: l10n.search,
            ),
            IconButton(
              icon: Icon(Icons.add, color: Theme.of(context).iconTheme.color),
              onPressed: _showCreatePlanSheet,
              tooltip: l10n.createNewPlan,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: _toggleSearchMode,
        ),
        Expanded(
          child: TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.searchInPlans,
              hintStyle: TextStyle(fontFamily: 'ThmanyahSans'),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 15),
            ),
            textDirection: _getTextDirection(_searchController.text),
          ),
        ),
        _searchQuery.isNotEmpty
            ? IconButton(
                icon: Icon(Icons.clear, color: Colors.black54),
                onPressed: () {
                  _searchController.clear();
                },
              )
            : SizedBox.shrink(),
      ],
    );
  }

  Widget _buildNoSearchResults() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated container with icon
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (context, double value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        ThemeUtils.getPlaceholderColorLight(context),
                        ThemeUtils.getPlaceholderColor(context),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: ThemeUtils.getCardShadowColor(context),
                        blurRadius: 20,
                        spreadRadius: 5,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.search_off_rounded,
                    size: 50,
                    color: ThemeUtils.getSecondaryTextColor(context),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 30),
          // Main title
          Text(
            l10n.noSearchResultsFound,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.titleLarge?.color,
              fontFamily: 'ThmanyahSans',
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 12),
          // Subtitle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              l10n.tryDifferentKeywords,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: ThemeUtils.getSecondaryTextColor(context),
                fontFamily: 'ThmanyahSans',
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPlansState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Transform.translate(
        offset: Offset(0, -40), // Move up slightly
        child: Column(
          children: [
            // Decorative elements container with animation
            SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Background pulsing circle
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0.8, end: 1.0),
                    duration: Duration(seconds: 2),
                    curve: Curves.easeInOut,
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).primaryColor.withAlpha((0.05 * 255).round()),
                          ),
                        ),
                      );
                    },
                    // Repeat the animation
                    onEnd: () => setState(() {}),
                  ),
                  // Middle pulsing circle with delay
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0.85, end: 1.0),
                    duration: Duration(seconds: 2),
                    curve: Curves.easeInOut,
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).primaryColor.withAlpha((0.1 * 255).round()),
                          ),
                        ),
                      );
                    },
                    // Repeat the animation
                    onEnd: () => setState(() {}),
                  ),
                  // Plans icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).primaryColor.withAlpha((0.2 * 255).round()),
                          blurRadius: 15,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.event_note,
                      size: 40,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  // Floating elements positioned around the icon
                  _buildFloatingElement(top: 20, right: 40, delay: 0, icon: Icons.calendar_today),
                  _buildFloatingElement(bottom: 30, left: 50, delay: 500, icon: Icons.people),
                  _buildFloatingElement(top: 50, left: 60, delay: 1000, icon: Icons.place),
                ],
              ),
            ),
            SizedBox(height: 30),
            Text(
              l10n.noCurrentPlans,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color,
                fontFamily: 'ThmanyahSans',
              ),
            ),
            SizedBox(height: 16),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n.addNewPlanPrompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: ThemeUtils.getSecondaryTextColor(context),
                  fontFamily: 'ThmanyahSans',
                  height: 1.5,
                ),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showCreatePlanSheet,
              icon: Icon(Icons.add),
              label: Text(
                l10n.createNewPlan,
                style: TextStyle(fontFamily: 'ThmanyahSans'),
              ),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to create animated floating elements
  Widget _buildFloatingElement({double? top, double? bottom, double? left, double? right, required int delay, required IconData icon}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 1500),
        curve: Curves.elasticOut,
        builder: (context, double value, child) {
          return Transform.scale(
            scale: value,
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: -5.0, end: 5.0),
              duration: Duration(seconds: 2),
              curve: Curves.easeInOut,
              builder: (context, double offset, child) {
                return Transform.translate(
                  offset: Offset(0, offset),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                );
              },
              onEnd: () => setState(() {}),
            ),
          );
        },
      ),
    );
  }
}
