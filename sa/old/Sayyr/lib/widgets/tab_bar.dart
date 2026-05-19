import 'package:flutter/material.dart';
import 'package:sayyr/utils/theme_utils.dart';
import '../theme/app_colors.dart';

class CustomTabBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTabTapped;
  final List<TabItem> tabs;
  
  const CustomTabBar({
    super.key,
    required this.currentIndex,
    required this.onTabTapped,
    required this.tabs,
  });

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar> with SingleTickerProviderStateMixin {
  AnimationController? _animationController;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController!.forward();
  }
  
  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }
  
  @override
  void didUpdateWidget(CustomTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animationController!.reset();
      _animationController!.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: ThemeUtils.getCardColor(context).withAlpha(230),
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: ThemeUtils.getCardShadowColor(context),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: widget.tabs.asMap().entries.map((entry) {
            final index = entry.key;
            final tab = entry.value;
            return _buildTabItem(
              tab.unselectedIcon, 
              tab.selectedIcon, 
              tab.label, 
              index,
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabItem(IconData unselectedIcon, IconData selectedIcon, String label, int index) {
    final selected = widget.currentIndex == index;
    return GestureDetector(
      onTap: () => widget.onTabTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 75,
        height: double.infinity,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryColor.withAlpha(26) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _animationController!,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, selected ? -3 * _animationController!.value : 0),
                  child: Icon(
                    selected ? selectedIcon : unselectedIcon,
                    color: selected ? AppColors.primaryColor : ThemeUtils.getSecondaryTextColor(context),
                    size: selected ? 28 : 24,
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.primaryColor : ThemeUtils.getSecondaryTextColor(context),
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TabItem {
  final IconData unselectedIcon;
  final IconData selectedIcon;
  final String label;
  
  const TabItem({
    required this.unselectedIcon,
    required this.selectedIcon,
    required this.label,
  });
}