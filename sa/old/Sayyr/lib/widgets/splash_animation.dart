import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'logo.dart';

class MarkerData {
  final double angle;
  final double delay;
  final IconData icon;

  MarkerData({required this.angle, required this.delay, required this.icon});
}

class SplashAnimation extends StatefulWidget {
  final double size;
  const SplashAnimation({required this.size, super.key});

  @override
  State<SplashAnimation> createState() => _SplashAnimationState();
}

class _SplashAnimationState extends State<SplashAnimation> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _markersController;
  late AnimationController _fadeOutController;
  final List<MarkerData> _markers = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000),  // Slower pulse
    )..repeat(reverse: true);

    _markersController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000),  // Slightly faster markers
    );

    _fadeOutController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2500), // Longer duration for smoother inward motion
    );

    // Define the category icons with their corresponding IconData
    final List<IconData> categoryIcons = [
      Icons.restaurant_outlined,    // مطاعم
      Icons.local_cafe_outlined,    // مقاهي
      Icons.shopping_bag_outlined,  // تسوق
      Icons.park_outlined,          // متنزهات
      Icons.museum_outlined,        // معالم سياحية
      Icons.hotel_outlined,         // فنادق
      Icons.sports_esports_outlined,// ترفيه
      Icons.mosque_outlined,        // مساجد
    ];

    // Create markers with non-null icons
    for (int i = 0; i < categoryIcons.length; i++) {
      _markers.add(MarkerData(
        angle: (i * math.pi * 2) / categoryIcons.length,
        delay: i * 0.1,
        icon: categoryIcons[i],
      ));
    }

    _markersController.forward().then((_) {
      // Hold longer before fade out
      Future.delayed(Duration(milliseconds: 1500), () {
        _fadeOutController.forward();
      });
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _markersController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2,
      height: widget.size * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse effect
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                width: widget.size * (1.15 + _pulseController.value * 0.15), // Subtler pulse
                height: widget.size * (1.15 + _pulseController.value * 0.15),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Theme.of(context).primaryColor.withAlpha(77),
                      Theme.of(context).primaryColor.withAlpha(0),
                    ],
                  ),
                ),
              );
            },
          ),
          // Updated category markers with enhanced fade-out animation
          ..._markers.map((marker) => AnimatedBuilder(
                animation: Listenable.merge([_markersController, _fadeOutController]),
                builder: (context, child) {
                  final appearProgress = Curves.easeOutBack.transform(
                    math.max(0.0, math.min(1.0,
                        (_markersController.value - marker.delay) / (1.0 - marker.delay)))
                  );
                  
                  final fadeOutProgress = _fadeOutController.value;
                  
                  // Simplified path calculation
                  final initialRadius = widget.size * 0.8;
                  final currentRadius = initialRadius * 
                    (1.0 - Curves.easeInQuint.transform(fadeOutProgress)) * 
                    appearProgress;
                  
                  // Reduced swing effect, more direct path
                  final swingAngle = marker.angle + 
                    math.sin(fadeOutProgress * math.pi) * 0.2; // Reduced swing amplitude
                  
                  final x = math.cos(swingAngle) * currentRadius + widget.size;
                  final y = math.sin(swingAngle) * currentRadius + widget.size;
                  
                  // Maintain opacity until closer to center
                  final distanceProgress = currentRadius / initialRadius;
                  final opacityThreshold = 0.15;
                  final opacity = distanceProgress < opacityThreshold 
                      ? (distanceProgress / opacityThreshold)
                      : 1.0;
                  
                  // Simplified rotation
                  final appearRotation = (1 - appearProgress) * math.pi / 2;
                  final rotationAngle = appearRotation + 
                    (fadeOutProgress * math.pi * 0.75); // Reduced rotation
                  
                  // Smoother scale
                  final scale = math.max(0.1, distanceProgress);
                  
                  return Positioned(
                    left: x - 12,
                    top: y - 12,
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.scale(
                        scale: scale,
                        child: Transform.rotate(
                          angle: rotationAngle,
                          child: Icon(
                            marker.icon,
                            color: Theme.of(context).primaryColor,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              )),
          // Center logo
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 1500), // Longer elastic animation
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: AppLogo(size: widget.size),
              );
            },
          ),
        ],
      ),
    );
  }
}
