import 'package:flutter/material.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:sayyr/screens/home/tabs/explore/ticket_details_page.dart';

class TicketBookingPage extends StatelessWidget {
  const TicketBookingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SecondaryAppBar(title: isArabic ? 'حجز التذاكر' : 'Ticket Booking'),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildTicketCard(
                      context,
                      image: 'assets/SixFlags.jpg',
                      titleAr: 'تذكرة سكس فلاقز',
                      titleEn: 'Six Flags Ticket',
                      subtitleAr: '',
                      subtitleEn: '',
                      onTap: () => _openDetails(context, 'Six Flags', 'تذكرة سكس فلاقز', 'Six Flags Ticket', 'assets/SixFlags.jpg'),
                    ),
                    const SizedBox(height: 12),
                    _buildTicketCard(
                      context,
                      image: 'assets/AquaArabia.jpg',
                      titleAr: 'تذكرة أكوارابيا',
                      titleEn: 'AquaArabia Ticket',
                      subtitleAr: '',
                      subtitleEn: '',
                      onTap: () => _openDetails(context, 'AquaArabia', 'تذكرة أكوارابيا', 'AquaArabia Ticket', 'assets/AquaArabia.jpg'),
                    ),
                    const SizedBox(height: 12),
                    _buildMatchCard(
                      context,
                      image: 'assets/MBS_Stadium.jpg',
                      titleAr: 'السعودية ضد إسبانيا',
                      titleEn: 'Saudi Arabia vs Spain',
                      subtitleAr: 'كأس العالم',
                      subtitleEn: 'FIFA World Cup',
                      onTap: () => _openDetails(context, 'Match', 'السعودية ضد إسبانيا', 'Saudi Arabia vs Spain', 'assets/MBS_Stadium.jpg', isMatch: true, matchSubtitleAr: 'كأس العالم', matchSubtitleEn: 'FIFA World Cup'),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketCard(BuildContext context, {required String image, required String titleAr, required String titleEn, required String subtitleAr, required String subtitleEn, required VoidCallback onTap}) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = isArabic ? titleAr : titleEn;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).cardColor,
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(16), blurRadius: 8, offset: Offset(0,4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
              child: Image.asset(image, height: 160, width: double.infinity, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'ThmanyahSans')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchCard(BuildContext context, {required String image, required String titleAr, required String titleEn, required String subtitleAr, required String subtitleEn, required VoidCallback onTap}) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = isArabic ? titleAr : titleEn;
    final subtitle = isArabic ? subtitleAr : subtitleEn;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).cardColor,
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(18), blurRadius: 10, offset: Offset(0,6))],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(image, height: 220, width: double.infinity, fit: BoxFit.cover),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(colors: [Colors.black.withOpacity(0.45), Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.center),
              ),
            ),
            // Year badge (prominent) and time
            Positioned(
              top: 16,
              left: isArabic ? null : 16,
              right: isArabic ? 16 : null,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0,3))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '2034',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      isArabic ? '11:00 م' : '11:00 PM',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'ThmanyahSans')),
                  SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 14, fontFamily: 'ThmanyahSans')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetails(BuildContext context, String key, String titleAr, String titleEn, String image, {bool isMatch = false, String? matchSubtitleAr, String? matchSubtitleEn}){
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TicketDetailsPage(
          imagePath: image,
          title: isArabic ? titleAr : titleEn,
          subtitle: isMatch ? (isArabic ? (matchSubtitleAr ?? '') : (matchSubtitleEn ?? '')) : '',
          isMatch: isMatch,
        ),
      ),
    );
  }
}
