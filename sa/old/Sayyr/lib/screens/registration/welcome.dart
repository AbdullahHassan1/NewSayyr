import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import 'login.dart';
import 'signup.dart';
import '../../widgets/button.dart';
import '../../widgets/splash_animation.dart';
import '../../services/language_service.dart';
import '../../widgets/restart_widget.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _textOpacityAnimation;
  late Animation<Offset> _buttonsSlideAnimation;
  late Animation<double> _buttonsOpacityAnimation;
  
  bool _isAnimationComplete = false;
  final LanguageService _languageService = LanguageService();
  String _currentLanguageCode = 'ar';

  @override
  void initState() {
    super.initState();
    
    _loadCurrentLanguage();
    
    // Initialize main controller and its animations
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000),
    );

    // Text animations
    _textSlideAnimation = Tween<Offset>(
      begin: Offset(0.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(0.3, 0.7, curve: Curves.easeOut),
    ));
    _textOpacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: Interval(0.3, 0.7, curve: Curves.easeIn),
    );

    // Buttons animations
    _buttonsSlideAnimation = Tween<Offset>(
      begin: Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(0.6, 1.0, curve: Curves.easeOut),
    ));
    _buttonsOpacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: Interval(0.6, 1.0, curve: Curves.easeIn),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isAnimationComplete = true;
        });
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    if (mounted) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleNavigation(Widget page) {
    if (!mounted || !_isAnimationComplete) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  Future<void> _loadCurrentLanguage() async {
    final languageCode = await _languageService.getSavedLanguageCode();
    if (mounted) {
      setState(() {
        _currentLanguageCode = languageCode;
      });
    }
  }

  Future<void> _toggleLanguage() async {
    try {
      final newLanguageCode = _currentLanguageCode == 'ar' ? 'en' : 'ar';
      
      // Show a brief loading indicator
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _currentLanguageCode == 'ar' 
                ? l10n.switchingToEnglish 
                : l10n.switchingToArabic
            ),
            duration: const Duration(milliseconds: 500),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      
      await _languageService.changeLanguage(
        newLanguageCode,
        onLanguageChanged: () {
          if (mounted) {
            RestartWidget.restartApp(context);
          }
        },
      );
    } catch (e) {
      debugPrint('Error toggling language: $e');
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.languageChangeError),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: Stack(
          children: [
            // Enhanced background pattern
            Positioned.fill(
              child: CustomPaint(
                painter: EnhancedBackgroundPatternPainter(isDark: isDark),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(height: 80),
                            SplashAnimation(size: 140),
                            SizedBox(height: 60),
                            SlideTransition(
                              position: _textSlideAnimation,
                              child: FadeTransition(
                                opacity: _textOpacityAnimation,
                                child: Column(
                                  children: [
                                    Text(
                                      l10n.welcomeTitle,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            color: Theme.of(context).textTheme.headlineMedium?.color,
                                            fontFamily: 'ThmanyahSans',
                                            fontWeight: FontWeight.bold,
                                            fontSize: 32,
                                            letterSpacing: 0.5,
                                          ),
                                    ),
                                    SizedBox(height: 20),
                                    Text(
                                      l10n.welcomeSubtitle,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(200),
                                        fontSize: 18,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SlideTransition(
                    position: _buttonsSlideAnimation,
                    child: FadeTransition(
                      opacity: _buttonsOpacityAnimation,
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildAnimatedButton(
                              l10n.login,
                              () => _handleNavigation(LoginPage()),
                              true,
                            ),
                            SizedBox(height: 20),
                            _buildAnimatedButton(
                              l10n.createAccount,
                              () => _handleNavigation(SignUpPage()),
                              false,
                              isBronze: false, // Changed from true to false
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Language switcher button - positioned at the end to be on top of other widgets
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              right: 16,
              child: _buildLanguageSwitcher(context, l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSwitcher(BuildContext context, AppLocalizations l10n) {
    final isArabic = _currentLanguageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () {
        debugPrint('Language switcher tapped - current: $_currentLanguageCode');
        _toggleLanguage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : Colors.black).withAlpha((isDark ? 51 : (0.15 * 255).round())),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: AppColors.primaryColor.withAlpha((0.3 * 255).round()),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.language,
              color: AppColors.primaryColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isArabic ? 'English' : 'العربية',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: isArabic ? null : 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedButton(String text, VoidCallback onPressed, bool isPrimary, {bool isBronze = false}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1.0, end: 1.0),
        duration: Duration(milliseconds: 200),
        builder: (context, scale, child) {
          final l10n = AppLocalizations.of(context)!;
          return Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                boxShadow: (isPrimary || isBronze) && text != l10n.login
                    ? [
                        BoxShadow(
                          color: isBronze 
                              ? AppColors.luxuryAccentColor.withAlpha(77)
                              : AppColors.primaryColor.withAlpha(77),
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: CustomButton(
                text: text,
                onPressed: onPressed,
                isPrimary: isPrimary,
                isBronze: isBronze,
              ),
            ),
          );
        },
      ),
    );
  }
}

class EnhancedBackgroundPatternPainter extends CustomPainter {
  final bool isDark;
  
  EnhancedBackgroundPatternPainter({required this.isDark});
  
  @override
  void paint(Canvas canvas, Size size) {
    // Simple subtle gradient overlay
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          (isDark ? Colors.white : Colors.white).withAlpha(isDark ? 3 : 5),
          (isDark ? Colors.white : Colors.white).withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
