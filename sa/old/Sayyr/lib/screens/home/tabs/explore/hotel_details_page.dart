import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sayyr/services/booking_service.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';

class AquaArabiaHotelDetailsPage extends StatefulWidget {
  const AquaArabiaHotelDetailsPage({super.key});

  @override
  State<AquaArabiaHotelDetailsPage> createState() => _AquaArabiaHotelDetailsPageState();
}

class _AquaArabiaHotelDetailsPageState extends State<AquaArabiaHotelDetailsPage> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'اختر تاريخ الدخول',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
      locale: const Locale('ar'),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      helpText: 'اختر وقت الدخول',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _bookNow() async {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار التاريخ والوقت')),
      );
      return;
    }

    final dateText = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final timeText = _selectedTime!.format(context);

    await BookingService.saveBooking(
      type: 'hotel',
      title: 'فندق أكوا أرابيا',
      subtitle: 'AquaArabia Hotel',
      imagePath: 'assets/Hotel_AquaArabia.jpg',
      date: dateText,
      time: timeText,
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تم تأكيد الحجز'),
        content: Text('تم تأكيد حجزك في فندق أكوا أرابيا بتاريخ $dateText في الساعة $timeText.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _selectedDate == null ? 'تاريخ الدخول' : DateFormat('EEE, MMM d, yyyy', 'ar').format(_selectedDate!);
    final timeLabel = _selectedTime == null ? 'وقت الدخول' : _selectedTime!.format(context);

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            const SecondaryAppBar(title: 'فندق أكوا أرابيا'),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/Hotel_AquaArabia.jpg',
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'فندق أكوا أرابيا',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'ThmanyahSans',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'يبعد عن سكس فلاقز وأكوارابيا خمس دقائق فقط',
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.7,
                        fontFamily: 'ThmanyahSans',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildPickerTile(
                      context,
                      icon: Icons.date_range,
                      title: dateLabel,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 12),
                    _buildPickerTile(
                      context,
                      icon: Icons.access_time,
                      title: timeLabel,
                      onTap: _pickTime,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _bookNow,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text(
                          'احجز الآن',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'ThmanyahSans',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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

  Widget _buildPickerTile(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontFamily: 'ThmanyahSans',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_left),
            ],
          ),
        ),
      ),
    );
  }
}
