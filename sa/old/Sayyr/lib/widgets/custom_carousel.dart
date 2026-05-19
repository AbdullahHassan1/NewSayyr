import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart' as cs;

/// A wrapper for CarouselSlider to avoid naming conflicts with Flutter's Material library
class CustomCarouselSlider extends StatelessWidget {
  final List<Widget> items;
  final double height;
  final bool enableInfiniteScroll;
  final double viewportFraction;
  final Function(int, cs.CarouselPageChangedReason)? onPageChanged;

  const CustomCarouselSlider({
    super.key,
    required this.items,
    required this.height,
    this.enableInfiniteScroll = true,
    this.viewportFraction = 1.0,
    this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return cs.CarouselSlider(
      options: cs.CarouselOptions(
        height: height,
        viewportFraction: viewportFraction,
        enableInfiniteScroll: enableInfiniteScroll,
        onPageChanged: onPageChanged,
      ),
      items: items,
    );
  }
}