import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/services/auth_service.dart';
import 'package:sayyr/services/user_service.dart';
import 'package:sayyr/services/language_service.dart';
import 'package:sayyr/services/theme_service.dart';
import '../screens/registration/welcome.dart';
import '../theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'router.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final LanguageService _languageService = LanguageService();
  final ThemeService _themeService = ThemeService();

  @override
  void initState() {
    super.initState();
    _languageService.addListener(_onLanguageChanged);
    _themeService.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    _languageService.removeListener(_onLanguageChanged);
    _themeService.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    setState(() {});
  }
  
  void _onThemeChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sayyr',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeService.themeMode,

      // Localization configuration
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'SA'), // Arabic
        Locale('en', 'US'), // English
      ],
      locale: _languageService.currentLocale,
      
      home: AuthWrapper(),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return Directionality(
          textDirection: _languageService.textDirection,
          child: child!,
        );
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  
  AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    Widget logoLoader = Center(
      child: Image.asset(
        isDark ? 'assets/Dark_T_Sayyr _Logo.png' : 'assets/T_Sayyr_Logo.png',
        width: 120,
        height: 125,
      ),
    );
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        // Show logo while connection state is in progress
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: logoLoader,
          );
        }
        // Check if user is logged in
        if (snapshot.connectionState == ConnectionState.active) {
          User? user = snapshot.data;
          if (user == null) {
            return RegistrationPage(); // Show registration screen if not logged in
          } else {
            // If user is logged in, ensure data is refreshed before showing home page
            return FutureBuilder(
              future: _userService.refreshUserData(),
              builder: (context, dataSnapshot) {
                if (dataSnapshot.connectionState == ConnectionState.waiting) {
                  return Scaffold(
                    body: logoLoader,
                  );
                }
                return AppRouter(); // Show home page after user data is refreshed
              },
            );
          }
        }
        // Fallback for other connection states
        return Scaffold(
          body: Center(
            child: Text('جاري التحميل...'),
          ),
        );
      },
    );
  }
}