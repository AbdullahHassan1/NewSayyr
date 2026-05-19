import 'package:flutter/material.dart';
import 'package:sayyr/utils/theme_utils.dart';

/// A widget that displays a numbered badge with a colored circle background.
/// This is used to match destination cards with map markers.
class NumberBadge extends StatelessWidget {
  /// The number to display in the badge
  final int number;
  
  /// The color of the badge background
  final Color color;
  
  /// The size of the badge (diameter)
  final double size;
  
  /// Text style for the number. If null, a default white style is used.
  final TextStyle? textStyle;
  
  /// Optional border width. If > 0, a white border will be drawn.
  final double borderWidth;
  
  /// Shadow elevation for the badge
  final double elevation;

  const NumberBadge({
    super.key,
    required this.number,
    required this.color,
    this.size = 24,
    this.textStyle,
    this.borderWidth = 1.5,
    this.elevation = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: borderWidth > 0 ? Border.all(
          color: ThemeUtils.getBadgeBorderColor(context),
          width: borderWidth,
        ) : null,
        boxShadow: elevation > 0 ? [
          BoxShadow(
            color: ThemeUtils.getCardShadowColor(context),
            blurRadius: elevation,
            spreadRadius: 0.5,
            offset: Offset(0, 1),
          ),
        ] : null,
      ),
      child: Center(
        child: Text(
          number.toString(),
          style: textStyle ?? TextStyle(
            color: ThemeUtils.getBadgeTextColor(context),
            fontSize: size * 0.5,
            fontWeight: FontWeight.bold,
            fontFamily: 'ThmanyahSans',
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
