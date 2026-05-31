import 'package:flutter/material.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';

class DiningPlaceDetailsPage extends StatelessWidget {
  final Map<String, dynamic> place;

  const DiningPlaceDetailsPage({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final name = isArabic
        ? (place['nameAr'] as String? ?? place['name'] as String? ?? '')
        : (place['name'] as String? ?? place['nameAr'] as String? ?? '');
    final slogan = isArabic
        ? (place['sloganAr'] as String? ?? place['slogan'] as String? ?? '')
        : (place['slogan'] as String? ?? place['sloganAr'] as String? ?? '');
    final description = isArabic
        ? (place['descriptionAr'] as String? ?? place['description'] as String? ?? '')
        : (place['description'] as String? ?? place['descriptionAr'] as String? ?? '');
    final imagePath = place['assetImage'] as String? ?? '';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SecondaryAppBar(title: name),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: imagePath.isNotEmpty
                            ? Image.asset(
                                imagePath,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                            : Container(color: const Color(0xFFF3F5F4)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 24,
                              height: 1.2,
                              fontFamily: 'ThmanyahSans',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            slogan,
                            style: TextStyle(
                              fontSize: 17,
                              height: 1.45,
                              fontFamily: 'ThmanyahSans',
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            description,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.7,
                              fontFamily: 'ThmanyahSans',
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.start,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
