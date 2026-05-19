import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 150.0});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            isDark ? 'assets/Dark_T_Sayyr _Logo.png' : 'assets/T_Sayyr_Logo.png',
          ),
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
