import 'package:flutter/material.dart';

class HorizontalActivityCards extends StatelessWidget {
  final List<Map<String, dynamic>>? activities;
  final void Function(Map<String, dynamic>)? onTap;
  final bool showTitle;
  final double titleFontSize;

  const HorizontalActivityCards({
    Key? key,
    this.activities,
    this.onTap,
    this.showTitle = true,
    this.titleFontSize = 16,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = (activities == null || activities!.isEmpty) ? _defaultActivities() : activities!;

    // Responsive card sizing using LayoutBuilder
    return LayoutBuilder(builder: (context, constraints) {
      final maxWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.of(context).size.width;
      // Card width: prefer 75% of available width but cap at 320
      final cardWidth = (maxWidth * 0.75).clamp(240.0, 320.0);
      final cardHeight = 240.0; // increased height to prevent overflow
      final imageHeight = cardHeight * 0.54; // leaves room for text and padding

      return SizedBox(
        height: cardHeight,
        child: ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final activity = items[index];
            final title = activity['title'] as String? ?? 'Six Flags';
            final subtitle = activity['subtitle'] as String? ?? '';
            final image = activity['image'] as String? ?? 'assets/SixFlags.jpg';

            return ConstrainedBox(
              constraints: BoxConstraints.tightFor(width: cardWidth, height: cardHeight),
              child: Container(
                margin: EdgeInsets.only(right: 16, bottom: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(18),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onTap?.call(activity),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image portion
                        ClipRRect(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                          child: Image.asset(
                            image,
                            height: imageHeight,
                            width: cardWidth,
                            fit: BoxFit.cover,
                          ),
                        ),

                        // Text content with proper padding and flexible layout
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: showTitle
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: TextStyle(
                                          fontSize: titleFontSize,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'ThmanyahSans',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 6),
                                      Expanded(
                                        child: Text(
                                          subtitle,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                            fontFamily: 'ThmanyahSans',
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  )
                                : Center(
                                    child: Text(
                                      subtitle,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        height: 1.45,
                                        color: Colors.grey[700],
                                        fontFamily: 'ThmanyahSans',
                                      ),
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.start,
                                    ),
                                  ),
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
      );
    });
  }

  List<Map<String, dynamic>> _defaultActivities() {
    return [
      {
        'title': 'Six Flags',
        'subtitle': 'Theme park & attractions',
        'image': 'assets/SixFlags.jpg',
      },
      {
        'title': 'AquaArabia',
        'subtitle': 'Water park & slides',
        'image': 'assets/AquaArabia.jpg',
      },
    ];
  }
}
