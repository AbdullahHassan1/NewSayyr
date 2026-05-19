import 'package:flutter/material.dart';
import 'package:sayyr/models/interest_option.dart';
import 'package:sayyr/theme/app_colors.dart';

class InterestOptionGrid extends StatelessWidget {
  final List<InterestOption> options;
  final List<String> selectedIds;
  final Function(String) onToggleSelection;
  final int columnCount;
  final bool useCircularBackground;
  final double itemSize;

  const InterestOptionGrid({
    super.key,
    required this.options,
    required this.selectedIds,
    required this.onToggleSelection,
    this.columnCount = 3,
    this.useCircularBackground = true,
    this.itemSize = 80,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        childAspectRatio: useCircularBackground ? 0.85 : 1.0,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        final isSelected = selectedIds.contains(option.id);

        if (useCircularBackground) {
          return _buildCircularItem(option, isSelected);
        } else {
          return _buildTeamLogoItem(option, isSelected);
        }
      },
    );
  }

  Widget _buildCircularItem(InterestOption option, bool isSelected) {
    return Builder(
      builder: (context) => GestureDetector(
        onTap: () => onToggleSelection(option.id),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primaryColor.withAlpha((0.2 * 255).round()),
                          blurRadius: 4,
                          spreadRadius: 1,
                        )
                      ]
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Circle container
                  Container(
                    height: itemSize,
                    width: itemSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF2C2C2C)
                          : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryColor
                            : (Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey.shade700
                                : Colors.grey.shade300),
                        width: isSelected ? 2.5 : 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        option.iconPath,
                        fit: BoxFit.cover,
                        width: itemSize,
                        height: itemSize,
                        errorBuilder: (ctx, error, _) => Container(
                          color: Colors.grey.shade200,
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey.shade400,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Selected indicator checkmark
                  if (isSelected)
                    Positioned(
                      right: 2,
                      bottom: 0,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryColor,
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha((0.1 * 255).round()),
                              blurRadius: 2,
                              spreadRadius: 0,
                            )
                          ],
                        ),
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 6),
            Text(
              option.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected 
                    ? AppColors.primaryColor 
                    : Theme.of(context).textTheme.bodyMedium?.color,
                fontFamily: 'ThmanyahSans',
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamLogoItem(InterestOption option, bool isSelected) {
    return Builder(
      builder: (context) => GestureDetector(
        onTap: () => onToggleSelection(option.id),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: itemSize,
              width: itemSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: isSelected
                    ? Border.all(
                        color: AppColors.primaryColor,
                        width: 2,
                      )
                    : null,
                color: isSelected 
                    ? AppColors.primaryColor.withAlpha(25) // Using withAlpha instead of withOpacity
                    : Colors.transparent,
              ),
              padding: EdgeInsets.all(8),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Team logo
                  Image.asset(
                    option.iconPath,
                    fit: BoxFit.contain,
                    width: itemSize - 16,
                    height: itemSize - 16,
                    errorBuilder: (ctx, error, _) => Container(
                      color: Colors.grey.shade200,
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey.shade400,
                        size: 30,
                      ),
                    ),
                  ),
                  
                  // Selection indicator (subtle glow)
                  if (isSelected)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryColor,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha((0.1 * 255).round()),
                              blurRadius: 2,
                              spreadRadius: 0,
                            )
                          ],
                        ),
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 4),
            Text(
              option.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected 
                    ? AppColors.primaryColor 
                    : Theme.of(context).textTheme.bodyMedium?.color,
                fontFamily: 'ThmanyahSans',
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
