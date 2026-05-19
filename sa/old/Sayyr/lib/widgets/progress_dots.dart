import 'package:flutter/material.dart';
import 'package:sayyr/theme/app_colors.dart';
import 'package:sayyr/utils/theme_utils.dart';

class ProgressDots extends StatelessWidget {
  final int current;
  final int total;
  final double activeDotWidth;
  final double inactiveDotWidth;
  final double dotHeight;
  final double spacing;
  final Color? activeColor;
  final Color? inactiveColor;
  final Duration animationDuration;
  final Curve animationCurve;
  final bool showLabels;
  final TextStyle? labelStyle;
  final bool showStepNumbers;
  final EdgeInsets padding;
  
  const ProgressDots({
    super.key, 
    required this.current, 
    required this.total,
    this.activeDotWidth = 24,
    this.inactiveDotWidth = 8,
    this.dotHeight = 8,
    this.spacing = 8,
    this.activeColor,
    this.inactiveColor,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeInOut,
    this.showLabels = false,
    this.labelStyle,
    this.showStepNumbers = false,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final effectiveActiveColor = activeColor ?? AppColors.primaryColor;
    final effectiveInactiveColor = inactiveColor ?? ThemeUtils.getPlaceholderColor(context);
    final effectiveLabelStyle = labelStyle ?? 
        TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodyMedium?.color ?? AppColors.textColor);
    
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              total,
              (index) {
                final bool isCompleted = index < current;
                final bool isCurrent = index == current;
                final bool isUpcoming = index > current;
                
                // Connection line between dots (except for last dot)
                if (index < total - 1) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Dot(
                        isActive: isCurrent,
                        isCompleted: isCompleted,
                        isUpcoming: isUpcoming,
                        activeDotWidth: activeDotWidth,
                        inactiveDotWidth: inactiveDotWidth,
                        dotHeight: dotHeight,
                        activeColor: effectiveActiveColor,
                        inactiveColor: effectiveInactiveColor,
                        animationDuration: animationDuration,
                        animationCurve: animationCurve,
                        showStepNumber: showStepNumbers,
                        stepNumber: index + 1,
                        semanticsLabel: 'Step ${index + 1} of $total${isCurrent ? ", current step" : isCompleted ? ", completed" : ""}',
                      ),
                      AnimatedContainer(
                        duration: animationDuration,
                        curve: animationCurve,
                        width: spacing * 2,
                        height: 2,
                        margin: EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isCompleted ? effectiveActiveColor : effectiveInactiveColor,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ],
                  );
                }
                
                // Last dot without connection line
                return _Dot(
                  isActive: isCurrent,
                  isCompleted: isCompleted,
                  isUpcoming: isUpcoming,
                  activeDotWidth: activeDotWidth,
                  inactiveDotWidth: inactiveDotWidth,
                  dotHeight: dotHeight,
                  activeColor: effectiveActiveColor,
                  inactiveColor: effectiveInactiveColor,
                  animationDuration: animationDuration,
                  animationCurve: animationCurve,
                  showStepNumber: showStepNumbers,
                  stepNumber: index + 1,
                  semanticsLabel: 'Step ${index + 1} of $total${isCurrent ? ", current step" : isCompleted ? ", completed" : ""}',
                );
              },
            ),
          ),
          
          // Optional labels
          if (showLabels)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  total,
                  (index) {
                    final bool isCurrent = index == current;
                    return Container(
                      width: (activeDotWidth + spacing) * 1.2,
                      padding: EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        'Step ${index + 1}',
                        style: effectiveLabelStyle.copyWith(
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: isCurrent ? effectiveActiveColor : effectiveLabelStyle.color,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool isActive;
  final bool isCompleted;
  final bool isUpcoming;
  final double activeDotWidth;
  final double inactiveDotWidth;
  final double dotHeight;
  final Color activeColor;
  final Color inactiveColor;
  final Duration animationDuration;
  final Curve animationCurve;
  final String semanticsLabel;
  final bool showStepNumber;
  final int stepNumber;
  
  const _Dot({
    required this.isActive,
    required this.isCompleted,
    required this.isUpcoming,
    required this.activeDotWidth,
    required this.inactiveDotWidth,
    required this.dotHeight,
    required this.activeColor,
    required this.inactiveColor,
    required this.animationDuration,
    required this.animationCurve,
    required this.semanticsLabel,
    required this.showStepNumber,
    required this.stepNumber,
  });

  @override
  Widget build(BuildContext context) {
    final Color dotColor = isCompleted 
        ? activeColor 
        : isActive 
            ? activeColor 
            : inactiveColor;
    
    final dotWidth = isActive ? activeDotWidth : inactiveDotWidth;
    
    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        height: showStepNumber ? dotHeight * 2 : dotHeight,
        width: showStepNumber ? dotWidth * 1.2 : dotWidth,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The actual dot
            AnimatedContainer(
              duration: animationDuration,
              curve: animationCurve,
              height: dotHeight,
              width: dotWidth,
              decoration: BoxDecoration(
                color: dotColor,
                borderRadius: BorderRadius.circular(dotHeight / 2),
                boxShadow: isActive ? [
                  BoxShadow(
                    color: Color.fromRGBO(
                      activeColor.r.round(),
                      activeColor.g.round(),
                      activeColor.b.round(),
                      0.3,
                    ),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ] : null,
                border: isUpcoming 
                    ? Border.all(
                        color: Color.fromRGBO(
                          activeColor.r.round(),
                          activeColor.g.round(),
                          activeColor.b.round(),
                          0.5,
                        ), 
                        width: 1.5
                      ) 
                    : null,
              ),
              child: isCompleted && !isActive 
                  ? Icon(
                      Icons.check,
                      size: dotHeight * 0.7,
                      color: Colors.white,
                    ) 
                  : null,
            ),
            
            // Optional step number
            if (showStepNumber)
              Positioned(
                bottom: -dotHeight * 0.5,
                child: Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isActive ? activeColor : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$stepNumber',
                    style: TextStyle(
                      color: isActive ? Colors.white : activeColor,
                      fontSize: dotHeight * 0.7,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
