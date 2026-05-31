import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:sayyr/app/router.dart';
import 'package:sayyr/services/auth_service.dart';
import 'package:sayyr/services/user_service.dart';
import 'package:sayyr/services/favorites_service.dart'; 
import 'package:sayyr/screens/home/profile/settings/settings.dart';
import 'package:sayyr/screens/home/profile/edit_profile.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/widgets/tab_bar.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:sayyr/widgets/button.dart';
import 'package:sayyr/widgets/entry_barcode_card.dart';
import 'package:shimmer/shimmer.dart'; // Add shimmer package import
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/screens/home/tabs/collections/collections_tab.dart';

class ProfileScreen extends StatefulWidget {
  // Add parameter to determine if we should show the tab bar
  final bool showTabBar;
  // Add parameter to provide navigation callback for the tab bar
  final Function(int)? onTabSelected;
  
  const ProfileScreen({
    super.key, 
    this.showTabBar = false,
    this.onTabSelected,
  });
  
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final FavoritesService _favoritesService = FavoritesService(); // Add favorites service
  final Logger logger = Logger(); // Add logger
  String _username = '';
  late final TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  String _name = '';
  String? _gender;
  String? _profileImageUrl;
  bool _isLoading = true;
  
  // Add counters for collections and plans
  int _collectionsCount = 0;
  int _plansCount = 0;
  
  // For tab bar navigation when shown standalone
// Profile is at index 4 logically

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this); // Profile info only
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );

    // Refresh user data first, then load it
    _refreshAndFetchUserProfile();
  }

  // New method to refresh and then fetch user profile
  Future<void> _refreshAndFetchUserProfile() async {
    try {
      setState(() {
        _isLoading = true;
      });
      
      // First refresh data from Firestore
      await _userService.refreshUserData();
      
      // Then fetch the data
      await _fetchUserProfile();
      
      // Start animation after data is loaded
      if (mounted) {
        _animationController.forward();
      }
    } catch (e) {
      logger.e('Error refreshing user profile: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchUserProfile() async {
    try {
      // Fetch basic user information
      final username = await _userService.getUsername();
      final name = await _userService.getName() ?? '';
      final gender = await _userService.getGender();
      final profileImageUrl = await _userService.getProfileImageUrl();
      
      // Fetch favorite locations
      final favoritesList = await _favoritesService.getFavorites();
      
      // New: Fetch collections and plans counts
      final collectionsCount = await _userService.getCollectionsCount();
      final plansCount = await _userService.getPlansCount();
      
      // Convert to SavedLocation objects
      favoritesList.map((item) => SavedLocation(
        id: item['id'] ?? '',
        name: item['name'] ?? 'Unknown destination',
        imageUrl: item['imageUrl'] ?? '',
        city: item['city'] ?? '',
        placeType: item['placeType'], // Add the place type
        rating: (item['rating'] is double) 
          ? item['rating'] 
          : (item['rating'] is int) 
              ? (item['rating'] as int).toDouble() 
              : 0.0,
      )).toList();
      
      if (mounted) {
        setState(() {
          _username = username;
          _name = name;
          _gender = gender;
          _profileImageUrl = profileImageUrl;
          _collectionsCount = collectionsCount;
          _plansCount = plansCount;
        });
      }
    } catch (e) {
      logger.e('Error fetching user profile: $e');
      // Still update the UI with whatever data we have
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> signOut() async {
    await _userService.clearCache(); // Clear cache on sign out
    await _authService.signOut();
  }

  Future<void> _navigateToEditProfile() async {
    final Map<String, dynamic>? result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(
          currentUsername: _username,
          currentName: _name,
          currentGender: _gender,
          currentProfileImageUrl: _profileImageUrl,
        ),
      ),
    );
    
    // If we got a result back, refresh the profile
    if (result != null && mounted) {
      setState(() {
        _name = result['name'] as String;
        _username = result['username'] as String;
        
        // Fix: Handle the gender which can be null
        if (result.containsKey('gender')) {
          _gender = result['gender'] as String? ?? 'male'; // Provide default if null
        }
        
        // Update the profile image URL if it was changed and returned
        if (result.containsKey('profileImageUrl')) {
          _profileImageUrl = result['profileImageUrl'] as String?;
        }
      });
      
      // Fetch fresh data from Firebase through UserService to ensure everything is in sync
      await _fetchUserProfile();
      
      // Show success message
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.white),
                SizedBox(width: 8),
                Text(l10n.profileSavedSuccessfully),
              ],
            ),
            backgroundColor: Colors.green[700],
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  // New method to handle tab selection from the custom tab bar
  void _handleTabSelection(int index) {
    // If we have an external callback, use it
    if (widget.onTabSelected != null) {
      widget.onTabSelected!(index);
      // Close this screen since we're navigating elsewhere
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    // Check if we're inside the AppRouter stack
    final isInAppRouter = context.findAncestorStateOfType<AppRouterState>() != null;

    // Create a scaffold with NestedScrollView and SecondaryAppBar
    final scaffold = Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SecondaryAppBar(
              title: l10n.profile,
              actions: [
                SecondaryAppBarAction(
                  icon: Icons.settings_outlined,
                  tooltip: l10n.settings,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsPage(),
                      ),
                    );
                  },
                ),
                SizedBox(width: 8),
              ],
            ),
            // Tab bar for profile sections
            SliverPersistentHeader(
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  tabs: [
                    Tab(text: l10n.profile),
                  ],
                ),
              ),
              pinned: true,
            ),
          ];
        },
        body: _isLoading
            ? const Center(child: ProfileSkeletonLoader())
            : TabBarView(
                controller: _tabController,
                children: [
                  SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 16,
                      bottom: MediaQuery.of(context).padding.bottom + 120,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Center(
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Theme.of(context).primaryColor.withAlpha(26),
                              child: _profileImageUrl != null && _profileImageUrl!.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(50),
                                      child: Image.network(
                                        _profileImageUrl!,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          logger.e('Error loading profile image: $error');
                                          return Icon(
                                            Icons.person,
                                            size: 50,
                                            color: Theme.of(context).primaryColor,
                                          );
                                        },
                                      ),
                                    )
                                  : Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Theme.of(context).primaryColor,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Column(
                            children: [
                              if (_name.isNotEmpty)
                                Text(
                                  _name,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  '@$_username',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: _name.isEmpty ? FontWeight.bold : FontWeight.normal,
                                    color: _name.isEmpty ? null : Colors.grey[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const EntryBarcodeCard(),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: CustomButton(
                            text: l10n.editProfile,
                            onPressed: _navigateToEditProfile,
                            icon: Icons.edit_note,
                            isPrimary: true,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: CustomButton(
                            text: l10n.collections,
                            onPressed: () {
                              final appRouter = AppRouter.of(context);
                              if (appRouter != null) {
                                appRouter.pushToCurrentTab(CollectionsTab());
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CollectionsTab(),
                                  ),
                                );
                              }
                            },
                            icon: Icons.library_books,
                            isPrimary: false,
                          ),
                        ),
                        const SizedBox(height: 32),
                        ProfileStatsCard(
                          collectionsCount: _collectionsCount,
                          plansCount: _plansCount,
                          l10n: l10n,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
      ),
      extendBody: true,
      bottomNavigationBar: (!isInAppRouter && widget.showTabBar)
          ? CustomTabBar(
              currentIndex: -1,
              onTabTapped: _handleTabSelection,
              tabs: [
                TabItem(
                  unselectedIcon: Icons.explore_outlined,
                  selectedIcon: Icons.explore,
                  label: AppLocalizations.of(context)!.explore,
                ),
                TabItem(
                  unselectedIcon: Icons.map_outlined,
                  selectedIcon: Icons.map,
                  label: AppLocalizations.of(context)!.plans,
                ),
              ],
            )
          : null,
    );

    return scaffold;
  }
}

// Delegate for the tab bar sliver
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

// Stats card to display collections and plans count
class ProfileStatsCard extends StatefulWidget {
  final int collectionsCount;
  final int plansCount;
  final AppLocalizations l10n;
  
  const ProfileStatsCard({
    super.key,
    required this.collectionsCount,
    required this.plansCount,
    required this.l10n,
  });

  @override
  State<ProfileStatsCard> createState() => _ProfileStatsCardState();
}

class _ProfileStatsCardState extends State<ProfileStatsCard> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.2, 0.8, curve: Curves.easeInOut),
      ),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );
    
    // Start animation after a short delay for better UX
    Future.delayed(Duration(milliseconds: 200), () {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).primaryColor.withAlpha((0.8 * 255).toInt()),
                Theme.of(context).primaryColor,
                Color(0xFF2E3192),
              ],
              stops: const [0.0, 0.6, 1.0],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).primaryColor.withAlpha((0.4 * 255).toInt()),
                blurRadius: 15,
                offset: Offset(0, 8),
                spreadRadius: -2,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
            child: Column(
              children: [
                Text(
                  widget.l10n.yourStats,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withAlpha((0.9 * 255).toInt()),
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildEnhancedStatItem(
                      context,
                      Icons.library_books,
                      widget.collectionsCount.toString(),
                      widget.l10n.collections,
                      const Color(0xFFFFC107).withAlpha((0.9 * 255).toInt()),
                    ),
                    Container(
                      height: 55,
                      width: 1.5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withAlpha(0),
                            Colors.white.withAlpha((0.7 * 255).toInt()),
                            Colors.white.withAlpha(0),
                          ],
                        ),
                      ),
                    ),
                    _buildEnhancedStatItem(
                      context,
                      Icons.map,
                      widget.plansCount.toString(),
                      widget.l10n.plans,
                      const Color(0xFF4CAF50).withAlpha((0.9 * 255).toInt()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildEnhancedStatItem(
    BuildContext context,
    IconData icon,
    String count,
    String label,
    Color iconColor,
  ) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha((0.15 * 255).toInt()),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: iconColor.withAlpha((0.3 * 255).toInt()),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 26,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 12),
        Text(
          count,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withAlpha((0.8 * 255).toInt()),
          ),
        ),
      ],
    );
  }
}

// Profile skeleton loader widget with shimmer effect
class ProfileSkeletonLoader extends StatelessWidget {
  const ProfileSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ThemeUtils.getPlaceholderColor(context),
      highlightColor: ThemeUtils.getPlaceholderColorLight(context),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 24),
              // Avatar skeleton
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Name skeleton
              Container(
                width: 150,
                height: 24,
                decoration: BoxDecoration(
                  color: ThemeUtils.getPlaceholderColorLight(context),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              SizedBox(height: 8),
              // Username skeleton
              Container(
                width: 120,
                height: 20,
                decoration: BoxDecoration(
                  color: ThemeUtils.getPlaceholderColorLight(context),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              SizedBox(height: 24),
              
              // Edit profile button skeleton
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 48,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ThemeUtils.getPlaceholderColorLight(context),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              
              SizedBox(height: 32), // Increased spacing to match content layout
              
              // Stats card skeleton - updated for new design
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                height: 170, // Increased height for the new design
                width: double.infinity,
                decoration: BoxDecoration(
                  color: ThemeUtils.getPlaceholderColorLight(context),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Header text
                      Container(
                        width: 100,
                        height: 18,
                        decoration: BoxDecoration(
                          color: ThemeUtils.getPlaceholderColor(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      SizedBox(height: 16),
                      // Stats row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // First stat
                          Column(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColor(context),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(height: 12),
                              Container(
                                width: 40,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColor(context),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              SizedBox(height: 4),
                              Container(
                                width: 60,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColor(context),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ],
                          ),
                          // Divider
                          Container(
                            height: 55,
                            width: 1.5,
                            color: ThemeUtils.getBorderColor(context),
                          ),
                          // Second stat
                          Column(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColor(context),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(height: 12),
                              Container(
                                width: 40,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColor(context),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              SizedBox(height: 4),
                              Container(
                                width: 60,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: ThemeUtils.getPlaceholderColor(context),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 32),
              // Additional profile info skeletons
              for (int i = 0; i < 3; i++) ...[
                Container(
                  width: double.infinity,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Updated model class for saved locations
class SavedLocation {
  final String id;
  final String name;
  final String imageUrl;
  final String city;
  final double rating;
  final String? placeType; // Add place type field

  SavedLocation({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.city,
    required this.rating,
    this.placeType, // Make it optional since some existing records may not have it
  });
}
