import 'package:flutter/material.dart';
import 'package:sayyr/utils/theme_utils.dart';
import '../theme/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isBronze;
  final bool isGrayedOut;
  final bool isSmall;
  final double? width;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.isBronze = false,
    this.isGrayedOut = false,
    this.isSmall = false,
    this.width,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    // Determine if the button is truly disabled
    final bool isDisabled = onPressed == null;
    
    // Determine the background color
    Color bgColor;
    if (isDisabled) {
      bgColor = ThemeUtils.getPlaceholderColor(context);
    } else if (isGrayedOut) {
      bgColor = ThemeUtils.getBorderColor(context);
    } else {
      bgColor = backgroundColor ?? (isBronze 
          ? AppColors.luxuryAccentColor 
          : (isPrimary ? AppColors.primaryColor : Colors.transparent));
    }
    
    // Determine the foreground color
    Color fgColor;
    if (isDisabled) {
      fgColor = ThemeUtils.getSecondaryTextColor(context);
    } else if (isGrayedOut) {
      fgColor = Theme.of(context).textTheme.bodyMedium?.color ?? AppColors.textColor;
    } else {
      fgColor = foregroundColor ?? (isBronze 
          ? AppColors.backgroundColor 
          : (isPrimary ? AppColors.backgroundColor : AppColors.primaryColor));
    }
    
    // Calculate size based on isSmall flag
    final double buttonHeight = isSmall ? 35.0 : 50.0;
    final double buttonRadius = isSmall ? 18.0 : 25.0;
    final double fontSize = isSmall ? 14.0 : 18.0;
    final double iconSize = isSmall ? 16.0 : 20.0;
    final double iconTextSpacing = isSmall ? 4.0 : 8.0;
    
    return SizedBox(
      width: width ?? double.infinity,
      height: buttonHeight,
      child: ElevatedButton(
        onPressed: isGrayedOut ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
            side: !isDisabled && !isGrayedOut && !isPrimary && !isBronze && backgroundColor == null
                ? BorderSide(color: AppColors.primaryColor, width: isSmall ? 1.5 : 2)
                : BorderSide.none,
          ),
          elevation: isDisabled || isGrayedOut ? 0 : (isPrimary || isBronze || backgroundColor != null ? (isSmall ? 3 : 5) : 0),
          shadowColor: (!isDisabled && !isGrayedOut && (isPrimary || isBronze || backgroundColor != null)) 
              ? (isBronze ? AppColors.luxuryAccentColor.withAlpha(77) : 
                 backgroundColor != null ? backgroundColor!.withAlpha(77) : 
                 AppColors.primaryColor.withAlpha(77)) 
              : Colors.transparent,
          disabledBackgroundColor: ThemeUtils.getPlaceholderColor(context),
          disabledForegroundColor: ThemeUtils.getSecondaryTextColor(context),
          padding: EdgeInsets.zero,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon, 
                size: iconSize,
                color: fgColor, // Explicitly set the icon color to match the foreground color
              ),
              SizedBox(width: iconTextSpacing),
            ],
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontFamily: 'ThmanyahSans',
                fontWeight: FontWeight.bold,
                color: fgColor, // Explicitly set the text color to match the foreground color
              ),
            ),
          ],
        ),
      ),
    );
  }
}
