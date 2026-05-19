import 'package:flutter/material.dart';
import 'package:sayyr/utils/theme_utils.dart';

class TripLegInfo extends StatelessWidget {
  final String duration;
  final String distance;
  final bool isLoading;

  const TripLegInfo({
    super.key,
    required this.duration,
    required this.distance,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ThemeUtils.getPlaceholderColor(context),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: ThemeUtils.getCardShadowColor(context),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: SizedBox(
          width: 60,
          height: 40,
          child: Center(
            child: SizedBox(
              height: 15,
              width: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: ThemeUtils.getCardColor(context),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: ThemeUtils.getCardShadowColor(context),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
        border: Border.all(color: ThemeUtils.getBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.access_time, size: 12, color: Colors.blue),
              SizedBox(width: 2),
              Text(
                duration,
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'ThmanyahSans',
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.straight, size: 12, color: Colors.green),
              SizedBox(width: 2),
              Text(
                distance,
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'ThmanyahSans', 
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}