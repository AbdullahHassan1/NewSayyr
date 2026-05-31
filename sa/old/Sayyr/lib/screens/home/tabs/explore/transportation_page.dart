import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:sayyr/widgets/primary_app_bar.dart';

class TransportationPage extends StatelessWidget {
  const TransportationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final routes = [
      _TransitRoute(
        destinationAr: 'سكس فلاقز',
        destinationEn: 'Six Flags',
        etaMinutes: 5,
        routeId: 'SF',
        color: const Color(0xFF1E7A4B),
        accent: Icons.directions_bus_rounded,
      ),
      _TransitRoute(
        destinationAr: 'سبيد بارك',
        destinationEn: 'Speed Park',
        etaMinutes: 8,
        routeId: 'AQ',
        color: const Color(0xFF136F63),
        accent: Icons.directions_bus_rounded,
      ),
      _TransitRoute(
        destinationAr: 'ملعب محمد بن سلمان',
        destinationEn: 'Mohammad bin Salman Stadium',
        etaMinutes: 12,
        routeId: 'MBS',
        color: const Color(0xFF235789),
        accent: Icons.directions_bus_rounded,
      ),
    ];

    return Directionality(
      textDirection: isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: CustomScrollView(
          slivers: [
            PrimaryAppBar(
              showLocationSelector: true,
              showSearch: true,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'المواصلات' : 'Transportation',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...routes.asMap().entries.map(
                      (entry) => Padding(
                        padding: EdgeInsets.only(bottom: entry.key == routes.length - 1 ? 0 : 12),
                        child: _TransitCard(route: entry.value, isArabic: isArabic),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransitRoute {
  final String destinationAr;
  final String destinationEn;
  final int etaMinutes;
  final String routeId;
  final Color color;
  final IconData accent;

  _TransitRoute({
    required this.destinationAr,
    required this.destinationEn,
    required this.etaMinutes,
    required this.routeId,
    required this.color,
    required this.accent,
  });
}

class _TransitCard extends StatelessWidget {
  final _TransitRoute route;
  final bool isArabic;

  const _TransitCard({required this.route, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final destination = isArabic ? route.destinationAr : route.destinationEn;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: route.color.withOpacity(0.10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: route.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(route.accent, color: route.color, size: 16),
                  const SizedBox(height: 2),
                  Text(
                    route.routeId,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: route.color,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isArabic ? 'متجه إلى $destination' : 'To $destination',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.72),
                      fontFamily: 'ThmanyahSans',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        isArabic ? 'الوصول خلال ${route.etaMinutes} دقيقة' : 'ETA ${route.etaMinutes} min',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary,
                          fontFamily: 'ThmanyahSans',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
