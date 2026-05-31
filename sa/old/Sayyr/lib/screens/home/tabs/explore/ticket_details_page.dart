import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sayyr/services/booking_service.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';

class TicketDetailsPage extends StatefulWidget {
  final String imagePath;
  final String title;
  final String subtitle;
  final bool isMatch;

  const TicketDetailsPage({super.key, required this.imagePath, required this.title, this.subtitle = '', this.isMatch = false});

  @override
  State<TicketDetailsPage> createState() => _TicketDetailsPageState();
}

class _TicketDetailsPageState extends State<TicketDetailsPage> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _seats = 1;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'اختر التاريخ',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
      locale: const Locale('ar'),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      helpText: 'اختر الوقت',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _bookNow() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    if (widget.isMatch) {
      await BookingService.saveBooking(
        type: 'match',
        title: widget.title,
        subtitle: widget.subtitle.isNotEmpty ? widget.subtitle : null,
        imagePath: widget.imagePath,
        seats: _seats,
      );

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(isArabic ? 'تم حجز التذكرة بنجاح' : 'Ticket booked successfully'),
          content: Text(isArabic
              ? 'تم حجز التذكرة بنجاح. عدد التذاكر: $_seats'
              : 'Ticket booked successfully. Seats: $_seats'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(isArabic ? 'حسناً' : 'OK')),
          ],
        ),
      );
      return;
    }

    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isArabic ? 'يرجى اختيار التاريخ والوقت' : 'Please select date and time')));
      return;
    }
    final dateText = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final timeText = _selectedTime!.format(context);

    await BookingService.saveBooking(
      type: 'ticket',
      title: widget.title,
      subtitle: widget.subtitle.isNotEmpty ? widget.subtitle : null,
      imagePath: widget.imagePath,
      date: dateText,
      time: timeText,
      seats: _seats,
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isArabic ? 'تم حجز التذكرة بنجاح' : 'Ticket booked successfully'),
        content: Text(isArabic
            ? 'تم حجز التذكرة بتاريخ $dateText في الساعة $timeText. عدد التذاكر: $_seats'
            : 'Your ticket has been booked for $dateText at $timeText. Seats: $_seats'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(isArabic ? 'حسناً' : 'OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final dateLabel = _selectedDate == null ? (isArabic ? 'تاريخ' : 'Date') : DateFormat('EEE, MMM d, yyyy', isArabic ? 'ar' : 'en').format(_selectedDate!);
    final timeLabel = _selectedTime == null ? (isArabic ? 'الوقت' : 'Time') : _selectedTime!.format(context);

    return Directionality(
      textDirection: isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SecondaryAppBar(title: widget.title),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(widget.imagePath, height: 200, width: double.infinity, fit: BoxFit.cover)),
                    const SizedBox(height: 12),
                    Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'ThmanyahSans')),
                    if (widget.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(widget.subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey, fontFamily: 'ThmanyahSans')),
                    ],
                    const SizedBox(height: 16),
                    // If this is NOT a match event, show date/time pickers. For match tickets we only allow seat selection.
                    if (!widget.isMatch) ...[
                      _buildPickerTile(context, icon: Icons.date_range, title: dateLabel, onTap: _pickDate),
                      const SizedBox(height: 12),
                      _buildPickerTile(context, icon: Icons.access_time, title: timeLabel, onTap: _pickTime),
                      const SizedBox(height: 12),
                    ],
                    _buildSeatSelector(),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(onPressed: _bookNow, style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: Text(isArabic ? 'احجز الآن' : 'Book Now')),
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
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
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
              Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontFamily: 'ThmanyahSans', fontWeight: FontWeight.w600))),
              Icon(isArabic ? Icons.chevron_left : Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeatSelector() {
    return Row(
      children: [
        const Text('عدد التذاكر:', style: TextStyle(fontFamily: 'ThmanyahSans', fontWeight: FontWeight.w600)),
        const SizedBox(width: 12),
        DropdownButton<int>(
          value: _seats,
          items: List.generate(6, (i) => i + 1).map((v) => DropdownMenuItem(value: v, child: Text('$v'))).toList(),
          onChanged: (v) => setState(() { _seats = v ?? 1; }),
        ),
      ],
    );
  }
}
