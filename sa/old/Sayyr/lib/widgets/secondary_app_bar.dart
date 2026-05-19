import 'package:flutter/material.dart';
import 'package:sayyr/utils/theme_utils.dart';
import 'package:sayyr/app/router.dart';
import 'package:sayyr/theme/app_colors.dart';

/// A customizable app bar that supports various modes including regular, title fade, and action modes.
/// This widget is designed to be used with NestedScrollView as a SliverAppBar.
class SecondaryAppBar extends StatelessWidget {
  /// The title of the app bar (optional)
  final String title;
  
  /// The background color of the app bar
  final Color backgroundColor;
  
  /// The color of the app bar title
  final Color? titleColor;
  
  /// Whether to show the app bar title (used with fade effect)
  final bool showTitle;
  
  /// The opacity of the app bar title (for fade effect)
  final double titleOpacity;
  
  /// Custom leading widget, if null a default back button will be used
  final Widget? leadingWidget;
  
  /// On press callback for the leading button
  final VoidCallback? onLeadingPressed;
  
  /// List of action widgets to display on the right side of the app bar
  final List<Widget>? actions;
  
  /// Whether the app bar is in a special mode (like reordering mode)
  final bool isSpecialMode;
  
  /// The name of the special mode to display instead of the title when in special mode
  final String specialModeName;
  
  /// Additional action for special mode (e.g., save button when in edit mode)
  final VoidCallback? onSpecialModeAction;

  /// The height to expand the app bar to
  final double expandedHeight;
  
  /// Whether the app bar should stretch
  final bool stretch;
  
  /// The flexible space background to use
  final Widget? flexibleSpaceBackground;
  
  /// A widget to display in the center of the app bar (takes precedence over title)
  final Widget? centerWidget;

  const SecondaryAppBar({
    super.key,
    this.title = '', 
    this.backgroundColor = AppColors.primaryColor, 
    this.titleColor,
    this.showTitle = false,
    this.titleOpacity = 1.0,
    this.leadingWidget,
    this.onLeadingPressed,
    this.actions,
    this.isSpecialMode = false,
    this.specialModeName = 'تعديل',
    this.onSpecialModeAction,
    this.expandedHeight = 60.0,
    this.stretch = true,
    this.flexibleSpaceBackground,
    this.centerWidget,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: true,
      stretch: stretch,
      backgroundColor: ThemeUtils.getAppBarBackgroundColor(context), // add transparency
      elevation: 0,
      centerTitle: true,
      // Use centerWidget if provided, otherwise use the title with AnimatedOpacity
      title: centerWidget ?? AnimatedOpacity(
        opacity: isSpecialMode ? 1.0 : titleOpacity,
        duration: Duration(milliseconds: 200),
        child: (title.isEmpty && !isSpecialMode)
            ? SizedBox.shrink() // Don't display anything if title is empty and not in special mode
            : Text(
                isSpecialMode ? specialModeName : title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'ThmanyahSans',
                  color: titleColor ?? backgroundColor, // swapped to prop
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
      ),
      // Leading button - when in special mode, always show an X button
      leading: isSpecialMode
        ? _buildCircularButton(
            icon: Icons.close,
            onPressed: onLeadingPressed,
          )
        : leadingWidget ?? _buildBackButton(context),
      // Action buttons - when in special mode, show the check button if onSpecialModeAction is provided
      actions: isSpecialMode && onSpecialModeAction != null
        ? [
            _buildCircularButton(
              icon: Icons.check,
              onPressed: onSpecialModeAction,
            ),
            SizedBox(width: 8),
          ]
        : actions ?? [],
      flexibleSpace: FlexibleSpaceBar(
        // Don't show title in expanded state
        titlePadding: EdgeInsets.zero,
        title: null,
        // Apply stretch modes for better scrolling experience
        stretchModes: [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        // Use custom background or default gradient
        background: flexibleSpaceBackground ?? _buildDefaultBackground(context),
      ),
    );
  }

  // Helper for creating the default back button
  Widget _buildBackButton(BuildContext context) {
    return _buildCircularButton(
      icon: Icons.arrow_back_ios_new_rounded,
      iconSize: 20,
      onPressed: onLeadingPressed ?? () {
        // Use appRouterState navigation stack if available, fallback to Navigator.pop
        final appRouterState = AppRouter.of(context);
        if (appRouterState != null) {
          appRouterState.popFromCurrentTab();
        } else {
          Navigator.pop(context);
        }
      },
    );
  }
  
  // Helper for creating circular buttons with shadow effect
  Widget _buildCircularButton({
    required IconData icon,
    EdgeInsetsGeometry? iconPadding,
    double? iconSize,
    VoidCallback? onPressed,
  }) {
    return IconButton(
      icon: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color.fromRGBO(0, 0, 0, 0.3),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: iconPadding ?? EdgeInsets.zero,
          child: Icon(
            icon,
            color: Colors.white,
            size: iconSize ?? 20,
          ),
        ),
      ),
      onPressed: onPressed,
    );
  }
  
  // Helper for creating default background gradient
  Widget _buildDefaultBackground(BuildContext context) {
    final barBg = ThemeUtils.getAppBarBackgroundColor(context); // add transparency
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            barBg,
            barBg.withAlpha((0.7 * 255).round()),
          ],
        ),
      ),
    );
  }
}

/// A modular action button for SecondaryAppBar, with consistent circular style.
class SecondaryAppBarAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double iconSize;
  final EdgeInsetsGeometry? iconPadding;

  const SecondaryAppBarAction({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.iconSize = 20,
    this.iconPadding,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Color.fromRGBO(0, 0, 0, 0.3),
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: iconPadding ?? EdgeInsets.zero,
          child: Icon(
            icon,
            color: Colors.white,
            size: iconSize,
          ),
        ),
      ),
    );
  }
}