import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sayyr/services/booking_service.dart';

class EntryQrCard extends StatefulWidget {
  const EntryQrCard({super.key});

  @override
  Widget build(BuildContext context) => const EntryBarcodeCard();
}
class EntryQrCard extends StatelessWidget {
  const EntryQrCard({super.key});

  @override
  Widget build(BuildContext context) => const EntryBarcodeCard();
}
}

class _EntryQrCardState extends State<EntryQrCard> with SingleTickerProviderStateMixin {
  bool _showBarcode = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final primary = Theme.of(context).colorScheme.primary;

    return FutureBuilder<BookingSnapshot>(
      future: BookingService.getSnapshot(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingCard(context, isArabic, primary);
        }

        final data = snapshot.data ?? BookingSnapshot(bookings: const [], qrPayload: '{}');

        return AnimatedSize(
        State<EntryQrCard> createState() => _EntryQrCardState();
          curve: Curves.easeOutCubic,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: primary.withOpacity(0.10)),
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
                Row(
                  children: [
                    Container(
                      width: 44,
                      }
  }
}
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sayyr/services/booking_service.dart';

class EntryQrCard extends StatelessWidget {
  const EntryQrCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final primary = Theme.of(context).colorScheme.primary;

    return FutureBuilder<BookingSnapshot>(
      future: BookingService.getSnapshot(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingCard(context, isArabic, primary);
        }

        final data = snapshot.data ?? BookingSnapshot(bookings: const [], qrPayload: '{}');
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: primary.withOpacity(0.10)),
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
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.qr_code_rounded, color: primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'الباركود' : 'Barcode',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'ThmanyahSans',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isArabic
                              ? 'استخدم الرمز للدخول إلى حجوزاتك داخل القدية'
                              : 'Use this code to access your bookings inside Qiddiya',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.72),
                            fontFamily: 'ThmanyahSans',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isArabic
                          ? '${data.bookings.length} حجوزات'
                          : '${data.bookings.length} bookings',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _showBarcode
                    ? Center(
                        key: const ValueKey('barcode_visible'),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAF9),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.18)),
                          ),
                          child: QrImageView(
                            data: data.qrPayload,
                            version: QrVersions.auto,
                            size: 170,
                            gapless: false,
                            backgroundColor: Colors.white,
                            eyeStyle: QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: primary,
                            ),
                            dataModuleStyle: QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: primary,
                            ),
                          ),
                        ),
                      )
                    : Container(
                        key: const ValueKey('barcode_hidden'),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAF9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.18)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.qr_code_rounded, size: 44, color: primary.withOpacity(0.25)),
                            const SizedBox(height: 12),
                            Text(
                              isArabic ? 'اضغط لإظهار الباركود' : 'Tap to reveal your barcode',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.70),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: () => setState(() => _showBarcode = !_showBarcode),
                  icon: Icon(_showBarcode ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                  label: Text(isArabic ? 'إظهار الباركود' : 'Show Barcode'),
                  style: TextButton.styleFrom(
                    foregroundColor: primary,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.lock_outline_rounded, size: 16, color: Theme.of(context).hintColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'الرمز شخصي ومربوط بحجوزات حسابك الحالي'
                          : 'This code is personal and linked to your active bookings',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Theme.of(context).hintColor,
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _showBookingsSheet(context, data.bookings),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primary,
                    side: BorderSide(color: primary.withOpacity(0.25)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    isArabic ? 'عرض حجوزاتي' : 'View My Bookings',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'ThmanyahSans'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingCard(BuildContext context, bool isArabic, Color primary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primary.withOpacity(0.10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.qr_code_rounded, color: primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isArabic ? 'جارٍ تحميل رمز الدخول...' : 'Loading your entry QR...',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'ThmanyahSans'),
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingsSheet(BuildContext context, List<Map<String, dynamic>> bookings) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Container(
            margin: const EdgeInsets.only(top: 24),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isArabic ? 'حجوزاتي' : 'My Bookings',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'ThmanyahSans'),
                  ),
                  const SizedBox(height: 12),
                  if (bookings.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        isArabic ? 'لا توجد حجوزات نشطة بعد' : 'No active bookings yet',
                        style: TextStyle(color: Theme.of(context).hintColor),
                      ),
                    )
                  else
                    ...bookings.map(
                      (booking) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _BookingTile(booking: booking, isArabic: isArabic),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BookingTile extends StatelessWidget {
  final Map<String, dynamic> booking;
  final bool isArabic;

  const _BookingTile({required this.booking, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final title = booking['title']?.toString() ?? '';
    final type = booking['type']?.toString() ?? '';
    final subtitle = booking['subtitle']?.toString() ?? '';
    final date = booking['date']?.toString() ?? '';
    final time = booking['time']?.toString() ?? '';
    final seats = booking['seats']?.toString() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primary.withOpacity(0.10)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_iconForType(type), color: primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, fontFamily: 'ThmanyahSans'),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11.5, color: Theme.of(context).hintColor),
                  ),
                ],
                if (date.isNotEmpty || time.isNotEmpty || seats.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    _bookingMeta(isArabic, date, time, seats),
                    style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.72)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'hotel':
        return Icons.hotel_rounded;
      case 'match':
        return Icons.stadium_rounded;
      default:
        return Icons.confirmation_number_rounded;
    }
  }

  String _bookingMeta(bool isArabic, String date, String time, String seats) {
    final parts = <String>[];
    if (date.isNotEmpty) parts.add(date);
    if (time.isNotEmpty) parts.add(time);
    if (seats.isNotEmpty) {
      parts.add(isArabic ? 'المقاعد: $seats' : 'Seats: $seats');
    }
    return parts.join(' • ');
  }
}
