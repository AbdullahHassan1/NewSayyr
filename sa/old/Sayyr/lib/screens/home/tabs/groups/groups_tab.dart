import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:sayyr/widgets/primary_app_bar.dart';
import 'package:sayyr/screens/home/tabs/groups/group_chat_page.dart';
// intl not used here

class GroupsTab extends StatelessWidget {
  const GroupsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final groups = [
      {
        'id': 'g1',
        'titleAr': 'قروب طلعة الويكند',
        'titleEn': 'Weekend Group',
        'lastMessage': isArabic ? 'هل نلتقي الساعة 10؟' : 'Meet at 10?',
        'time': '09:12',
        'unread': 2,
        'image': null,
      },
      {
        'id': 'g2',
        'titleAr': 'عشاق سكس فلاقز',
        'titleEn': 'Six Flags Fans',
        'lastMessage': isArabic ? 'تذاكر مخفضة!' : 'Discounted tickets!',
        'time': '08:04',
        'unread': 0,
        'image': null,
      },
      {
        'id': 'g3',
        'titleAr': 'رحلة أكوارابيا',
        'titleEn': 'AquaArabia Trip',
        'lastMessage': isArabic ? 'تم تأكيد الحجز' : 'Booking confirmed',
        'time': 'Yesterday',
        'unread': 5,
        'image': null,
      },
    ];

    return Directionality(
      textDirection: isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            PrimaryAppBar(
              showLocationSelector: true,
              showSearch: true,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        isArabic ? 'المجموعات' : 'Groups',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'ThmanyahSans',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...groups.map((g) => Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            leading: CircleAvatar(
                              radius: 26,
                              child: Icon(Icons.group, size: 28),
                            ),
                            title: Text(
                              isArabic ? g['titleAr'] as String : g['titleEn'] as String,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              g['lastMessage'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  g['time'] as String,
                                  style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
                                ),
                                const SizedBox(height: 6),
                                if ((g['unread'] as int) > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.primary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${g['unread']}',
                                      style: const TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () {
                              final title = isArabic ? g['titleAr'] as String : g['titleEn'] as String;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => GroupChatPage(
                                    groupId: g['id'] as String,
                                    groupName: title,
                                    isArabic: isArabic,
                                  ),
                                ),
                              );
                            },
                          ),
                        )),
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
