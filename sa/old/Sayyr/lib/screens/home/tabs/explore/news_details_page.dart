import 'package:flutter/material.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';

class QiddiyaNewsDetailsPage extends StatelessWidget {
  final String title;
  final String imagePath;
  final String newsText;

  const QiddiyaNewsDetailsPage({
    super.key,
    required this.title,
    required this.imagePath,
    required this.newsText,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SecondaryAppBar(title: title),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontFamily: 'ThmanyahSans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    newsText,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.7,
                      fontFamily: 'ThmanyahSans',
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
