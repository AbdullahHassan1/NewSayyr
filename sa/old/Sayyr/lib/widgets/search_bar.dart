import 'package:flutter/material.dart';
import 'package:sayyr/utils/theme_utils.dart';
import '../theme/app_colors.dart';

class CustomSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String searchQuery;
  final bool showSearchHistory;
  final bool isSearching;
  final bool hasSearched;
  final String? hintText;
  final VoidCallback? onClear;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? categoryGrid;

  const CustomSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.searchQuery,
    required this.showSearchHistory,
    required this.isSearching,
    required this.hasSearched,
    this.hintText,
    this.onClear,
    this.onChanged,
    this.onSubmitted,
    this.categoryGrid,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Color?> _borderColorAnimation;
  late Animation<double> _shadowAnimation;
  bool _isHovered = false;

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

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _opacityAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _borderColorAnimation = ColorTween(
      begin: Colors.grey.withAlpha((0.15 * 255).round()),
      end: AppColors.primaryColor,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _shadowAnimation = Tween<double>(
      begin: 8.0,
      end: 20.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    widget.focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (widget.focusNode.hasFocus) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: MouseRegion(
                onEnter: (_) => setState(() => _isHovered = true),
                onExit: (_) => setState(() => _isHovered = false),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        ThemeUtils.getCardColor(context),
                        ThemeUtils.getPlaceholderColorLight(context),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: _borderColorAnimation.value ?? ThemeUtils.getBorderColor(context),
                      width: widget.focusNode.hasFocus ? 2.0 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.focusNode.hasFocus
                            ? AppColors.primaryColor.withAlpha((0.2 * 255).round())
                            : ThemeUtils.getCardShadowColor(context),
                        blurRadius: _shadowAnimation.value,
                        offset: Offset(0, widget.focusNode.hasFocus ? 6 : 4),
                        spreadRadius: widget.focusNode.hasFocus ? 2 : 0,
                      ),
                      if (_isHovered && !widget.focusNode.hasFocus)
                        BoxShadow(
                          color: AppColors.primaryColor.withAlpha((0.12 * 255).round()),
                          blurRadius: 15,
                          offset: const Offset(0, 6),
                          spreadRadius: 1,
                        ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Row(
                      children: [
                        // Search TextField
                        Expanded(
                          child: TextField(
                            controller: widget.controller,
                            focusNode: widget.focusNode,
                            decoration: InputDecoration(
                              hintText: widget.hintText ?? 'ابحث عن وجهات، مطاعم، مقاهي...',
                              hintStyle: TextStyle(
                                color: ThemeUtils.getSecondaryTextColor(context),
                                fontFamily: 'ThmanyahSans',
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                height: 1.2,
                              ),
                              // Enhanced search icon
                              suffixIcon: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: widget.focusNode.hasFocus
                                      ? LinearGradient(
                                          colors: [
                                            AppColors.primaryColor,
                                            AppColors.primaryColor.withAlpha((0.8 * 255).round()),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : LinearGradient(
                                          colors: [
                                            AppColors.primaryColor.withAlpha((0.1 * 255).round()),
                                            AppColors.primaryColor.withAlpha((0.05 * 255).round()),
                                          ],
                                        ),
                                  borderRadius: BorderRadius.circular(22),
                                  boxShadow: widget.focusNode.hasFocus
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primaryColor.withAlpha((0.3 * 255).round()),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Icon(
                                  Icons.search_rounded,
                                  color: widget.focusNode.hasFocus
                                      ? Colors.white
                                      : AppColors.primaryColor,
                                  size: 24,
                                ),
                              ),
                              // Enhanced clear button
                              prefixIcon: widget.searchQuery.isNotEmpty
                                  ? AnimatedScale(
                                      scale: _opacityAnimation.value,
                                      duration: const Duration(milliseconds: 200),
                                      child: Container(
                                        margin: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: ThemeUtils.getPlaceholderColor(context).withAlpha((0.5 * 255).round()),
                                          borderRadius: BorderRadius.circular(22),
                                          border: Border.all(
                                            color: ThemeUtils.getBorderColor(context),
                                            width: 1,
                                          ),
                                        ),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(22),
                                            onTap: widget.onClear,
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              child: Icon(
                                                Icons.close_rounded,
                                                color: ThemeUtils.getSecondaryTextColor(context),
                                                size: 20,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  : null,
                              border: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 20,
                              ),
                            ),
                            style: const TextStyle(
                              fontFamily: 'ThmanyahSans',
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textColor,
                              height: 1.3,
                            ),
                            textDirection: _getTextDirection(widget.controller.text),
                            onChanged: (value) {
                              setState(() {}); // Rebuild to update text direction
                              widget.onChanged?.call(value);
                            },
                            onSubmitted: widget.onSubmitted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        // Enhanced category grid with smooth animations
        if (!widget.isSearching && !widget.hasSearched && !widget.showSearchHistory && widget.categoryGrid != null)
          AnimatedOpacity(
            opacity: widget.focusNode.hasFocus ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              margin: EdgeInsets.only(
                top: widget.focusNode.hasFocus ? 0 : 8,
              ),
              transform: Matrix4.translationValues(
                0,
                widget.focusNode.hasFocus ? -20 : 0,
                0,
              ),
              child: widget.categoryGrid!,
            ),
          ),
      ],
    );
  }
}
