import 'package:flutter/material.dart';

/// Custom search bar animations and effects
class SearchBarEffects {
  /// Creates a shimmer effect for loading states
  static Widget shimmerEffect({
    required Widget child,
    bool isLoading = false,
  }) {
    if (!isLoading) return child;
    
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1500),
      builder: (context, value, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.0 - value, 0.0),
              end: Alignment(1.0 - value, 0.0),
              colors: const [
                Colors.transparent,
                Colors.white54,
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: child,
        );
      },
      child: child,
    );
  }

  /// Creates a pulse animation effect
  static Widget pulseAnimation({
    required Widget child,
    bool animate = false,
  }) {
    if (!animate) return child;
    
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.0, end: 1.05),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: child,
    );
  }

  /// Creates a ripple effect for touch interactions
  static Widget rippleEffect({
    required Widget child,
    required VoidCallback onTap,
    Color? rippleColor,
    BorderRadius? borderRadius,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: rippleColor?.withAlpha((0.2 * 255).round()),
        highlightColor: rippleColor?.withAlpha((0.1 * 255).round()),
        borderRadius: borderRadius ?? BorderRadius.circular(25),
        child: child,
      ),
    );
  }

  /// Creates a glow effect for focused states
  static BoxDecoration glowDecoration({
    required Color color,
    double intensity = 0.3,
    double blurRadius = 20.0,
  }) {
    return BoxDecoration(
      boxShadow: [
        BoxShadow(
          color: color.withAlpha((intensity * 255).round()),
          blurRadius: blurRadius,
          spreadRadius: 2,
        ),
      ],
    );
  }

  /// Creates a gradient border effect
  static Widget gradientBorder({
    required Widget child,
    required List<Color> colors,
    double width = 2.0,
    BorderRadius? borderRadius,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: borderRadius ?? BorderRadius.circular(25),
      ),
      padding: EdgeInsets.all(width),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius ?? BorderRadius.circular(25),
        ),
        child: child,
      ),
    );
  }
}

/// Custom search bar themes and presets
class SearchBarThemes {
  /// Modern glass morphism theme
  static BoxDecoration glassMorphism({
    Color? backgroundColor,
    double blurRadius = 10.0,
  }) {
    return BoxDecoration(
      color: (backgroundColor ?? Colors.white).withAlpha((0.8 * 255).round()),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(
        color: Colors.white.withAlpha((0.2 * 255).round()),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha((0.1 * 255).round()),
          blurRadius: blurRadius,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  /// Elegant shadow theme
  static BoxDecoration elegantShadow({
    Color? shadowColor,
    double elevation = 8.0,
  }) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      boxShadow: [
        BoxShadow(
          color: (shadowColor ?? Colors.black).withAlpha((0.08 * 255).round()),
          blurRadius: elevation * 2,
          offset: Offset(0, elevation / 2),
          spreadRadius: 1,
        ),
        BoxShadow(
          color: (shadowColor ?? Colors.black).withAlpha((0.04 * 255).round()),
          blurRadius: elevation,
          offset: Offset(0, elevation / 4),
        ),
      ],
    );
  }

  /// Minimalist flat theme
  static BoxDecoration minimalistFlat({
    Color? borderColor,
    Color? backgroundColor,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? Colors.grey.shade50,
      borderRadius: BorderRadius.circular(25),
      border: Border.all(
        color: borderColor ?? Colors.grey.shade300,
        width: 1,
      ),
    );
  }
}
