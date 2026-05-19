import 'package:flutter/material.dart';
import '../screens/home/tabs/explore/explore_tab.dart';
import '../screens/home/tabs/search/search_tab.dart';
import '../screens/home/tabs/plans/plans_tab.dart';
import '../screens/home/tabs/collections/collections_tab.dart';
import '../screens/home/profile/profile.dart';
import '../services/user_service.dart';
import '../utils/logger.dart';
import '../widgets/tab_bar.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';

class AppRouter extends StatefulWidget {
  const AppRouter({super.key});

  static AppRouterState? of(BuildContext context) {
    return context.findAncestorStateOfType<AppRouterState>();
  }

  @override
  AppRouterState createState() => AppRouterState();
}

class AppRouterState extends State<AppRouter> with SingleTickerProviderStateMixin {
  final UserService _userService = UserService();
  int _currentIndex = 0;
  int _previousIndex = 0;
  AnimationController? _animationController;
  
  // Create single instances of tabs to preserve state
  late final List<Widget> _tabs;
  
  // GlobalKey to access SearchTab state
  final GlobalKey<SearchTabState> _searchTabKey = GlobalKey<SearchTabState>();

  // Keep track of tab navigation stacks
  final Map<int, List<Widget>> _navigationStacks = {
    0: [], // Explore tab stack
    1: [], // Search tab stack
    2: [], // Plans tab stack
    3: [], // Collections tab stack
  };

  @override
  void initState() {
    super.initState();
    
    // Initialize tabs with single instances to preserve state
    _tabs = [
      ExploreTab(),
      SearchTab(key: _searchTabKey),
      PlansTab(
        setCurrentTabIndex: setCurrentIndex,
      ),
      CollectionsTab(
        setCurrentTabIndex: setCurrentIndex,
      ),
    ];
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController!.forward();

    // Initialize each stack with its root tab
    _navigationStacks[0] = [_tabs[0]];
    _navigationStacks[1] = [_tabs[1]];
    _navigationStacks[2] = [_tabs[2]];
    _navigationStacks[3] = [_tabs[3]];

    // Refresh user data when home page loads
    _refreshUserData();
  }

  // Add method to refresh user data
  Future<void> _refreshUserData() async {
    try {
      await _userService.refreshUserData();
    } catch (e) {
      logger.e('Error refreshing user data in AppRouter: $e');
    }
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_currentIndex != index) {
      // Save previous index before changing
      _previousIndex = _currentIndex;

      setState(() {
        _currentIndex = index;
      });
      _animationController!.reset();
      _animationController!.forward();
    } else {
      // If tapping the same tab, pop to root of that tab's stack
      if (_navigationStacks[index]!.length > 1) {
        setState(() {
          _navigationStacks[index]!.removeRange(1, _navigationStacks[index]!.length);
        });
      }
    }
  }

  // Add a method to push a screen to the current tab's navigation stack
  void pushToCurrentTab(Widget screen) {
    setState(() {
      _navigationStacks[_currentIndex]!.add(screen);
    });
  }

  // Add method to pop from current tab's navigation stack
  void popFromCurrentTab() {
    if (_navigationStacks[_currentIndex]!.length > 1) {
      setState(() {
        _navigationStacks[_currentIndex]!.removeLast();
      });
    } else {
      // If attempting to pop from base screen, just make sure we're showing
      // the tab's root screen. This prevents crashes if popFromCurrentTab
      // is called when at the root level of a tab.
      setState(() {
        // Ensure we're showing the root screen for this tab
        _navigationStacks[_currentIndex] = [_tabs[_currentIndex]];
      });
    }
  }

  // Method to get the current screen to display
  Widget getCurrentScreen() {
    final stack = _navigationStacks[_currentIndex]!;
    return stack.isEmpty ? _tabs[_currentIndex] : stack.last;
  }

  // Handle back button press and navigation
  bool handleBackPress() {
    final stack = _navigationStacks[_currentIndex]!;

    if (stack.length > 1) {
      // Pop the current screen from this tab's stack
      setState(() {
        stack.removeLast();
      });
      return true; // We handled the back press
    }

    return false; // Let the system handle it (potentially exit app)
  }

  // Update to handle the new method to set current index from external screens
  void setCurrentIndex(int index) {
    if (_currentIndex != index) {
      // Save previous index before changing
      _previousIndex = _currentIndex;

      setState(() {
        _currentIndex = index;
      });
      _animationController!.reset();
      _animationController!.forward();
    }
  }

  // Add method to get the previous tab index
  int getPreviousIndex() {
    return _previousIndex;
  }

  // Add method to display profile screen
  void navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final handled = handleBackPress();
        if (!handled) {
          // Only allow app to close if we're on a root tab
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        extendBody: true,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          child: getCurrentScreen(),
        ),
        bottomNavigationBar: CustomTabBar(
          currentIndex: _currentIndex,
          onTabTapped: _onTabTapped,
          tabs: [
            TabItem(
              unselectedIcon: Icons.explore_outlined,
              selectedIcon: Icons.explore,
              label: AppLocalizations.of(context)!.explore,
            ),
            TabItem(
              unselectedIcon: Icons.search_outlined,
              selectedIcon: Icons.search,
              label: AppLocalizations.of(context)!.search,
            ),
            TabItem(
              unselectedIcon: Icons.map_outlined,
              selectedIcon: Icons.map,
              label: AppLocalizations.of(context)!.plans,
            ),
            TabItem(
              unselectedIcon: Icons.library_books_outlined,
              selectedIcon: Icons.library_books,
              label: AppLocalizations.of(context)!.collections,
            ),
          ],
        ),
      ),
    );
  }
}
