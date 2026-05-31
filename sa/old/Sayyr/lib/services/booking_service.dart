import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class BookingSnapshot {
  final List<Map<String, dynamic>> bookings;
  final String qrPayload;

  BookingSnapshot({required this.bookings, required this.qrPayload});
}

class BookingService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static const _uuid = Uuid();

  static String _bookingsKey(String userId) => 'sayyr_active_bookings_$userId';

  static String _currentUserId() {
    return _auth.currentUser?.uid ?? 'guest';
  }

  static Future<List<Map<String, dynamic>>> getActiveBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bookingsKey(_currentUserId()));

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final bookings = decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      bookings.sort((a, b) {
        final aTime = DateTime.tryParse(a['createdAt']?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = DateTime.tryParse(b['createdAt']?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      return bookings;
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveBooking({
    required String type,
    required String title,
    String? subtitle,
    String? imagePath,
    String? date,
    String? time,
    int? seats,
    Map<String, dynamic>? extras,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = _currentUserId();
    final bookings = await getActiveBookings();

    bookings.insert(0, {
      'id': _uuid.v4(),
      'type': type,
      'title': title,
      'subtitle': subtitle,
      'imagePath': imagePath,
      'date': date,
      'time': time,
      'seats': seats,
      'extras': extras ?? {},
      'createdAt': DateTime.now().toIso8601String(),
    });

    await prefs.setString(_bookingsKey(userId), jsonEncode(bookings));
  }

  static Future<String> getQrPayload() async {
    final userId = _currentUserId();
    final bookings = await getActiveBookings();

    final active = bookings.map((booking) {
      return {
        'type': booking['type'],
        'title': booking['title'],
        'date': booking['date'],
        'time': booking['time'],
        'seats': booking['seats'],
      };
    }).toList();

    return jsonEncode({
      'app': 'Sayyr',
      'uid': userId,
      'activeBookings': active,
    });
  }

  static Future<BookingSnapshot> getSnapshot() async {
    final bookings = await getActiveBookings();
    final qrPayload = await getQrPayload();
    return BookingSnapshot(bookings: bookings, qrPayload: qrPayload);
  }
}
