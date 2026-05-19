import 'package:flutter/material.dart';
import 'package:sayyr/utils/theme_utils.dart';

class BottomMenuItem {
  final IconData icon;
  final String title;
  final Color? color;
  final VoidCallback? onTap;
  final bool enabled;

  BottomMenuItem({
    required this.icon,
    required this.title,
    this.color,
    this.onTap,
    this.enabled = true,
  });
}

class BottomMenu extends StatelessWidget {
  final String? title;
  final List<BottomMenuItem> items;

  const BottomMenu({
    super.key,
    this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeUtils.getBottomSheetColor(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: ThemeUtils.getBorderColor(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          if (title != null) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                title!,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'ThmanyahSans',
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16),
            Divider(height: 1),
          ],
          ...items.map((item) => ListTile(
                leading: Icon(item.icon, color: item.color ?? Colors.blue),
                title: Text(
                  item.title,
                  style: TextStyle(
                    color: item.enabled
                        ? (item.color ?? Colors.blue)
                        : Colors.grey,
                    fontFamily: 'ThmanyahSans',
                  ),
                ),
                enabled: item.enabled,
                onTap: item.enabled ? item.onTap : null,
              )),
          SizedBox(height: 8),
        ],
      ),
    );
  }
}
