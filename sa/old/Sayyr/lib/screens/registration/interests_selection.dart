import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/theme/app_colors.dart';
import 'package:sayyr/widgets/button.dart';
import 'package:sayyr/widgets/loading_overlay.dart';
import 'package:sayyr/widgets/progress_dots.dart';
import 'package:sayyr/widgets/interest_option_grid.dart';
import 'package:sayyr/services/auth_service.dart';
import 'package:sayyr/models/user_interests.dart';
import 'package:sayyr/models/interest_option.dart';
import 'package:sayyr/app/router.dart';
import 'package:sayyr/utils/logger.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart'; // Import SecondaryAppBar

class InterestsSelectionPage extends StatefulWidget {
  final String email;
  final String password;
  final String username; // Changed from name to username
  final GoogleSignInAccount? googleUser; // Change type to GoogleSignInAccount

  const InterestsSelectionPage({
    super.key,
    required this.email,
    required this.password,
    required this.username, // Changed from name to username
    this.googleUser, // Change type to GoogleSignInAccount
  });

  @override
  InterestsSelectionPageState createState() => InterestsSelectionPageState();
}

class InterestsSelectionPageState extends State<InterestsSelectionPage> {
  final AuthService _authService = AuthService();
  final PageController _pageController = PageController();
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 0;
  bool _showLocalTeams = true; // Default to showing local teams

  // Selected options for each category - now lists to allow multiple selections
  final List<String> _selectedOutdoorActivities = [];
  final List<String> _selectedCuisines = [];
  final List<String> _selectedTeams = [];
  final List<String> _selectedCulturalAttractions = [];

  // Define the interest options
  final List<InterestOption> cuisineOptions = [
    InterestOption(
      id: 'italian',
      name: 'أكل إيطالي',
      iconPath: 'assets/icons/cuisine/italian.png',
    ),
    InterestOption(
      id: 'chinese',
      name: 'أكل صيني',
      iconPath: 'assets/icons/cuisine/chinese.png',
    ),
    InterestOption(
      id: 'american',
      name: 'أكل أمريكي',
      iconPath: 'assets/icons/cuisine/american.png',
    ),
    InterestOption(
      id: 'japanese',
      name: 'أكل ياباني',
      iconPath: 'assets/icons/cuisine/japanese.png',
    ),
    InterestOption(
      id: 'spanish',
      name: 'أكل إسباني',
      iconPath: 'assets/icons/cuisine/spanish.png',
    ),
    InterestOption(
      id: 'korean',
      name: 'أكل كوري',
      iconPath: 'assets/icons/cuisine/korean.png',
    ),
    InterestOption(
      id: 'lebanese',
      name: 'أكل لبناني',
      iconPath: 'assets/icons/cuisine/lebanese.png',
    ),
    InterestOption(
      id: 'mexican',
      name: 'أكل مكسيكي',
      iconPath: 'assets/icons/cuisine/mexican.png',
    ),
    InterestOption(
      id: 'arabic',
      name: 'أكل عربي',
      iconPath: 'assets/icons/cuisine/arabic.png',
    ),
    InterestOption(
      id: 'egyptian',
      name: 'أكل مصري',
      iconPath: 'assets/icons/cuisine/egyptian.png',
    ),
    InterestOption(
      id: 'indian',
      name: 'أكل هندي',
      iconPath: 'assets/icons/cuisine/indian.png',
    ),
    InterestOption(
      id: 'french',
      name: 'أكل فرنسي',
      iconPath: 'assets/icons/cuisine/french.png',
    ),
    InterestOption(
      id: 'turkish',
      name: 'أكل تركي',
      iconPath: 'assets/icons/cuisine/turkish.png',
    ),
    InterestOption(
      id: 'malaysian',
      name: 'أكل ماليزي',
      iconPath: 'assets/icons/cuisine/malaysian.png',
    ),
    InterestOption(
      id: 'hungarian',
      name: 'أكل مجري',
      iconPath: 'assets/icons/cuisine/hungarian.png',
    ),
    InterestOption(
      id: 'thai',
      name: 'أكل تايلندي',
      iconPath: 'assets/icons/cuisine/thai.png',
    ),
    InterestOption(
      id: 'caribbean',
      name: 'أكل كاريبي',
      iconPath: 'assets/icons/cuisine/caribbean.png',
    ),
    InterestOption(
      id: 'vietnamese',
      name: 'أكل فيتنامي',
      iconPath: 'assets/icons/cuisine/vietnamese.png',
    ),
    InterestOption(
      id: 'australian',
      name: 'أكل أسترالي',
      iconPath: 'assets/icons/cuisine/australian.png',
    ),
    InterestOption(
      id: 'german',
      name: 'أكل ألماني',
      iconPath: 'assets/icons/cuisine/german.png',
    ),
    InterestOption(
      id: 'moroccan',
      name: 'أكل مغربي',
      iconPath: 'assets/icons/cuisine/moroccan.png',
    ),
    InterestOption(
      id: 'indonesian',
      name: 'أكل إندونيسي',
      iconPath: 'assets/icons/cuisine/indonesian.png',
    ),
    InterestOption(
      id: 'greek',
      name: 'أكل يوناني',
      iconPath: 'assets/icons/cuisine/greek.png',
    ),
    InterestOption(
      id: 'filipino',
      name: 'أكل فلبيني',
      iconPath: 'assets/icons/cuisine/filipino.png',
    ),
  ];
  
  final List<InterestOption> outdoorOptions = [
    InterestOption(
      id: 'padel',
      name: 'بادل',
      iconPath: 'assets/icons/outdoor/padel.png',
    ),
    InterestOption(
      id: 'cricket',
      name: 'كريكت',
      iconPath: 'assets/icons/outdoor/cricket.png',
    ),
    InterestOption(
      id: 'volleyball',
      name: 'كرة الطائرة',
      iconPath: 'assets/icons/outdoor/volleyball.png',
    ),
    InterestOption(
      id: 'swimming',
      name: 'سباحة',
      iconPath: 'assets/icons/outdoor/swimming.png',
    ),
    InterestOption(
      id: 'tabletennis',
      name: 'تنس طاولة',
      iconPath: 'assets/icons/outdoor/tabletennis.png',
    ),
    InterestOption(
      id: 'football',
      name: 'كرة القدم',
      iconPath: 'assets/icons/outdoor/football.png',
    ),
    InterestOption(
      id: 'boxing',
      name: 'ملاكمة',
      iconPath: 'assets/icons/outdoor/boxing.png',
    ),
    InterestOption(
      id: 'badminton',
      name: 'تنس الريشة',
      iconPath: 'assets/icons/outdoor/badminton.png',
    ),
    InterestOption(
      id: 'pool',
      name: 'بلياردو',
      iconPath: 'assets/icons/outdoor/pool.png',
    ),
    InterestOption(
      id: 'cycling',
      name: 'ركوب الدراجات',
      iconPath: 'assets/icons/outdoor/cycling.png',
    ),
    InterestOption(
      id: 'golf',
      name: 'غولف',
      iconPath: 'assets/icons/outdoor/golf.png',
    ),
    InterestOption(
      id: 'basketball',
      name: 'كرة السلة',
      iconPath: 'assets/icons/outdoor/basketball.png',
    ),
    InterestOption(
      id: 'handball',
      name: 'كرة اليد',
      iconPath: 'assets/icons/outdoor/handball.png',
    ),
    InterestOption(
      id: 'tennis',
      name: 'تنس',
      iconPath: 'assets/icons/outdoor/tennis.png',
    ),
    InterestOption(
      id: 'wrestling',
      name: 'مصارعة',
      iconPath: 'assets/icons/outdoor/wrestling.png',
    ),
    InterestOption(
      id: 'hockey',
      name: 'الهوكي',
      iconPath: 'assets/icons/outdoor/hockey.png',
    ),
    InterestOption(
      id: 'rugby',
      name: 'الرغبي',
      iconPath: 'assets/icons/outdoor/rugby.png',
    ),
    InterestOption(
      id: 'bowling',
      name: 'بولينج',
      iconPath: 'assets/icons/outdoor/bowling.png',
    ),
    InterestOption(
      id: 'chess',
      name: 'شطرنج',
      iconPath: 'assets/icons/outdoor/chess.png',
    ),
    InterestOption(
      id: 'autoracing',
      name: 'سباق السيارات',
      iconPath: 'assets/icons/outdoor/autoracing.png',
    ),
    InterestOption(
      id: 'equestrianism',
      name: 'الفروسية',
      iconPath: 'assets/icons/outdoor/equestrianism.png',
    ),
  ];
  
  final List<InterestOption> teamOptions = [
    InterestOption(
      id: 'alhilal',
      name: 'الهلال',
      iconPath: 'assets/icons/teams/alhilal.png',
    ),
    InterestOption(
      id: 'alrayed',
      name: 'الرائد',
      iconPath: 'assets/icons/teams/alrayed.png',
    ),
    InterestOption(
      id: 'alokhdood',
      name: 'الأخدود',
      iconPath: 'assets/icons/teams/alokhdood.png',
    ),
    InterestOption(
      id: 'damak',
      name: 'ضمك',
      iconPath: 'assets/icons/teams/damak.png',
    ),
    InterestOption(
      id: 'alnassr',
      name: 'النصر',
      iconPath: 'assets/icons/teams/alnassr.png',
    ),
    InterestOption(
      id: 'alettifaq',
      name: 'الاتفاق',
      iconPath: 'assets/icons/teams/alettifaq.png',
    ),
    InterestOption(
      id: 'alittihad',
      name: 'الإتحاد',
      iconPath: 'assets/icons/teams/alittihad.png',
    ),
    InterestOption(
      id: 'alahli',
      name: 'الأهلي',
      iconPath: 'assets/icons/teams/alahli.png',
    ),
    InterestOption(
      id: 'alkhaleej',
      name: 'الخليج',
      iconPath: 'assets/icons/teams/alkhaleej.png',
    ),
    InterestOption(
      id: 'alshabab',
      name: 'الشباب',
      iconPath: 'assets/icons/teams/alshabab.png',
    ),
    InterestOption(
      id: 'alfateh',
      name: 'الفتح',
      iconPath: 'assets/icons/teams/alfateh.png',
    ),
    InterestOption(
      id: 'alkhulood',
      name: 'الخلود',
      iconPath: 'assets/icons/teams/alkhulood.png',
    ),
    InterestOption(
      id: 'alriyadh',
      name: 'الرياض',
      iconPath: 'assets/icons/teams/alriyadh.png',
    ),
    InterestOption(
      id: 'alorooba',
      name: 'العروبة',
      iconPath: 'assets/icons/teams/alorooba.png',
    ),
    InterestOption(
      id: 'altaawoun',
      name: 'التعاون',
      iconPath: 'assets/icons/teams/altaawoun.png',
    ),
    InterestOption(
      id: 'alqadsiah',
      name: 'القادسية',
      iconPath: 'assets/icons/teams/alqadsiah.png',
    ),
    InterestOption(
      id: 'alwehda',
      name: 'الوحدة',
      iconPath: 'assets/icons/teams/alwehda.png',
    ),
    InterestOption(
      id: 'alfayha',
      name: 'الفيحاء',
      iconPath: 'assets/icons/teams/alfayha.png',
    ),
  ];

  final List<InterestOption> globalTeamOptions = [
    InterestOption(
      id: 'real_madrid',
      name: 'ريال مدريد',
      iconPath: 'assets/icons/teams/global/real_madrid.png',
    ),
    InterestOption(
      id: 'juventus',
      name: 'يوفنتوس',
      iconPath: 'assets/icons/teams/global/juventus.png',
    ),
    InterestOption(
      id: 'manchester_united',
      name: 'مانشستر يونايتد',
      iconPath: 'assets/icons/teams/global/manchester_united.png',
    ),
    InterestOption(
      id: 'liverpool',
      name: 'ليفربول',
      iconPath: 'assets/icons/teams/global/liverpool.png',
    ),
    InterestOption(
      id: 'tottenham',
      name: 'توتنهام هوتسبير',
      iconPath: 'assets/icons/teams/global/tottenham.png',
    ),
    InterestOption(
      id: 'chelsea',
      name: 'تشيلسي',
      iconPath: 'assets/icons/teams/global/chelsea.png',
    ),
    InterestOption(
      id: 'barcelona',
      name: 'برشلونة',
      iconPath: 'assets/icons/teams/global/barcelona.png',
    ),
    InterestOption(
      id: 'ahly_egypt',
      name: 'الأهلي المصري',
      iconPath: 'assets/icons/teams/global/ahly_egypt.png',
    ),
    InterestOption(
      id: 'zamalek',
      name: 'الزمالك',
      iconPath: 'assets/icons/teams/global/zamalek.png',
    ),
    InterestOption(
      id: 'arsenal',
      name: 'أرسنال',
      iconPath: 'assets/icons/teams/global/arsenal.png',
    ),
    InterestOption(
      id: 'manchester_city',
      name: 'مانشستر سيتي',
      iconPath: 'assets/icons/teams/global/manchester_city.png',
    ),
    InterestOption(
      id: 'newcastle',
      name: 'نيوكاسل يونايتد',
      iconPath: 'assets/icons/teams/global/newcastle.png',
    ),
    InterestOption(
      id: 'napoli',
      name: 'نابولي',
      iconPath: 'assets/icons/teams/global/napoli.png',
    ),
    InterestOption(
      id: 'bayern',
      name: 'بايرن ميونخ',
      iconPath: 'assets/icons/teams/global/bayern.png',
    ),
    InterestOption(
      id: 'dortmund',
      name: 'بوروسيا دورتموند',
      iconPath: 'assets/icons/teams/global/dortmund.png',
    ),
    InterestOption(
      id: 'milan',
      name: 'ميلان',
      iconPath: 'assets/icons/teams/global/milan.png',
    ),
    InterestOption(
      id: 'inter',
      name: 'انتر ميلان',
      iconPath: 'assets/icons/teams/global/inter.png',
    ),
    InterestOption(
      id: 'alain',
      name: 'العين',
      iconPath: 'assets/icons/teams/global/alain.png',
    ),
    InterestOption(
      id: 'alsadd',
      name: 'السد',
      iconPath: 'assets/icons/teams/global/alsadd.png',
    ),
    InterestOption(
      id: 'porto',
      name: 'بورتو',
      iconPath: 'assets/icons/teams/global/porto.png',
    ),
    InterestOption(
      id: 'sporting',
      name: 'سبورتينغ لشبونة',
      iconPath: 'assets/icons/teams/global/sporting.png',
    ),
  ];

  final List<InterestOption> culturalOptions = [
    InterestOption(
      id: 'historical',
      name: 'المواقع التاريخية',
      iconPath: 'assets/icons/cultural/historical.png',
    ),
    InterestOption(
      id: 'museums',
      name: 'المتاحف',
      iconPath: 'assets/icons/cultural/museums.png',
    ),
    InterestOption(
      id: 'festivals',
      name: 'المهرجانات',
      iconPath: 'assets/icons/cultural/festivals.png',
    ),
    InterestOption(
      id: 'arts',
      name: 'العروض الفنية',
      iconPath: 'assets/icons/cultural/arts.png',
    ),
    InterestOption(
      id: 'crafts',
      name: 'الحرف اليدوية',
      iconPath: 'assets/icons/cultural/crafts.png',
    ),
    InterestOption(
      id: 'markets',
      name: 'الأسواق الشعبية',
      iconPath: 'assets/icons/cultural/markets.png',
    ),
    InterestOption(
      id: 'theatre',
      name: 'المسرح',
      iconPath: 'assets/icons/cultural/theatre.png',
    ),
    InterestOption(
      id: 'exhibitions',
      name: 'المعارض الثقافية',
      iconPath: 'assets/icons/cultural/exhibitions.png',
    ),
    InterestOption(
      id: 'heritage',
      name: 'المواقع التراثية',
      iconPath: 'assets/icons/cultural/heritage.png',
    ),
    InterestOption(
      id: 'foodfests',
      name: 'مهرجانات الطعام',
      iconPath: 'assets/icons/cultural/foodfests.png',
    ),
    InterestOption(
      id: 'calligraphy',
      name: 'فن الخط العربي',
      iconPath: 'assets/icons/cultural/calligraphy.png',
    ),
    InterestOption(
      id: 'literature',
      name: 'الفعاليات الأدبية',
      iconPath: 'assets/icons/cultural/literature.png',
    ),
    InterestOption(
      id: 'workshops',
      name: 'ورش العمل',
      iconPath: 'assets/icons/cultural/workshops.png',
    ),
    InterestOption(
      id: 'photography',
      name: 'التصوير',
      iconPath: 'assets/icons/cultural/photography.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentPage = _pageController.page!.round();
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _submitInterests();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleBackNavigation() {
    if (_currentPage == 0) {
      // If on first page, go back to signup page (preserving user data)
      Navigator.of(context).pop();
    } else {
      // If on any other page, go to previous selection page
      _previousPage();
    }
  }

  void _toggleSelection(String id, List<String> selectionList) {
    setState(() {
      // All categories now use the same selection behavior
      if (selectionList.contains(id)) {
        selectionList.remove(id);
      } else {
        selectionList.add(id);
      }
    });
  }

  void _skipInterests() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Create empty interests object
      final interests = UserInterests(
        cuisine: '',
        outdoorActivity: '',
        favoriteTeam: '',
        culturalAttraction: '',
      );

      // For Google sign up, pass empty username to let auth service generate it from email
      String usernameToUse = widget.username;
      if (widget.googleUser != null && widget.username.isEmpty) {
        usernameToUse = ''; // Auth service will generate from email
      }

      // Complete the signup process with empty interests
      final (user, error) = await _authService.completeSignup(
        email: widget.email,
        password: widget.password,
        username: usernameToUse, 
        interests: interests,
        googleUser: widget.googleUser,
      );

      if (!mounted) return;

      if (user != null) {
        // Navigate to home page on success
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => AppRouter()),
        );
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = error ?? 'حدث خطأ أثناء إنشاء الحساب. الرجاء المحاولة مرة أخرى.';
        });
      }
    } catch (e) {
      logger.e('Error creating user: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'حدث خطأ غير متوقع. الرجاء المحاولة مرة أخرى.';
      });
    }
  }

  void _submitInterests() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Use a safer approach to get the names of selected options
      final List<String> cuisineNames = [];
      for (var id in _selectedCuisines) {
        final option = cuisineOptions.where((o) => o.id == id).firstOrNull;
        if (option != null) {
          cuisineNames.add(option.name);
        }
      }
      
      final List<String> outdoorNames = [];
      for (var id in _selectedOutdoorActivities) {
        final option = outdoorOptions.where((o) => o.id == id).firstOrNull;
        if (option != null) {
          outdoorNames.add(option.name);
        }
      }
      
      // Combine both team lists for lookup
      final combinedTeamOptions = [...teamOptions, ...globalTeamOptions];
      final List<String> teamNames = [];
      for (var id in _selectedTeams) {
        final option = combinedTeamOptions.where((o) => o.id == id).firstOrNull;
        if (option != null) {
          teamNames.add(option.name);
        }
      }
      
      final List<String> culturalNames = [];
      for (var id in _selectedCulturalAttractions) {
        final option = culturalOptions.where((o) => o.id == id).firstOrNull;
        if (option != null) {
          culturalNames.add(option.name);
        }
      }
      
      // Create user interests object (use default values if nothing selected)
      final interests = UserInterests(
        cuisine: cuisineNames.isEmpty ? '' : cuisineNames.join(', '),
        outdoorActivity: outdoorNames.isEmpty ? '' : outdoorNames.join(', '),
        favoriteTeam: teamNames.isEmpty ? '' : teamNames.join(', '),
        culturalAttraction: culturalNames.isEmpty ? '' : culturalNames.join(', '),
      );

      // For Google sign up, pass empty username to let auth service generate it from email
      String usernameToUse = widget.username;
      if (widget.googleUser != null && widget.username.isEmpty) {
        usernameToUse = ''; // Auth service will generate from email
      }

      // Complete the signup process with interests
      final (user, error) = await _authService.completeSignup(
        email: widget.email,
        password: widget.password,
        username: usernameToUse, 
        interests: interests,
        googleUser: widget.googleUser,
      );

      if (!mounted) return;

      if (user != null) {
        // Navigate to home page on success
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => AppRouter()),
        );
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = error ?? 'حدث خطأ أثناء إنشاء الحساب. الرجاء المحاولة مرة أخرى.';
        });
      }
    } catch (e) {
      logger.e('Error creating user: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'حدث خطأ غير متوقع. الرجاء المحاولة مرة أخرى.';
      });
    }
  }

  Widget _buildPage({
    required String title,
    required List<InterestOption> options,
    required List<String> selectedIds,
    required Function(String) onToggleSelection,
    bool isTeamPage = false,
  }) {
    if (isTeamPage) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.headlineMedium?.color,
                  fontFamily: 'ThmanyahSans',
                ),
              ),
              SizedBox(height: 8),
              Text(
                'يمكنك اختيار أكثر من خيار (اختياري)',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(height: 16),
              // Modern segmented control for team type selection
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? const Color(0xFF2C2C2C)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _showLocalTeams = true;
                          });
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: _showLocalTeams
                                ? AppColors.primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _showLocalTeams
                                ? [
                                    BoxShadow(
                                      color: Color.fromRGBO(
                                        AppColors.primaryColor.r.round(),
                                        AppColors.primaryColor.g.round(),
                                        AppColors.primaryColor.b.round(),
                                        0.3,
                                      ),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    )
                                  ]
                                : [],
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          child: Text(
                            'محلي',
                            style: TextStyle(
                              color: _showLocalTeams
                                  ? Colors.white
                                  : (Theme.of(context).brightness == Brightness.dark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700),
                              fontWeight: FontWeight.bold,
                              fontFamily: 'ThmanyahSans',
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _showLocalTeams = false;
                          });
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: !_showLocalTeams
                                ? AppColors.primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: !_showLocalTeams
                                ? [
                                    BoxShadow(
                                      color: Color.fromRGBO(
                                        AppColors.primaryColor.r.round(),
                                        AppColors.primaryColor.g.round(),
                                        AppColors.primaryColor.b.round(),
                                        0.3,
                                      ),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    )
                                  ]
                                : [],
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          child: Text(
                            'عالمي',
                            style: TextStyle(
                              color: !_showLocalTeams
                                  ? Colors.white
                                  : (Theme.of(context).brightness == Brightness.dark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700),
                              fontWeight: FontWeight.bold,
                              fontFamily: 'ThmanyahSans',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              InterestOptionGrid(
                options: _showLocalTeams ? teamOptions : globalTeamOptions,
                selectedIds: selectedIds,
                onToggleSelection: onToggleSelection,
                columnCount: 3,
                useCircularBackground: false, // Teams display with logos only
                itemSize: 70,
              ),
              SizedBox(height: 120),
            ],
          ),
        ),
      );
    } else {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.headlineMedium?.color,
                  fontFamily: 'ThmanyahSans',
                ),
              ),
              SizedBox(height: 8),
              Text(
                'يمكنك اختيار أكثر من خيار (اختياري)',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(height: 24),
              InterestOptionGrid(
                options: options,
                selectedIds: selectedIds,
                onToggleSelection: onToggleSelection,
                columnCount: 3,
                useCircularBackground: true, // Other options use circular background
              ),
              SizedBox(height: 120),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return LoadingOverlay(
      isLoading: _isLoading,
      message: l10n.creatingAccount,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SecondaryAppBar(
              showTitle: true,
              expandedHeight: 60.0,
              onLeadingPressed: _handleBackNavigation,
              centerWidget: ProgressDots(current: _currentPage, total: 4),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: IconButton(
                    icon: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(0, 0, 0, 0.3),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.1),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Text(
                        l10n.skip,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          fontFamily: 'ThmanyahSans',
                        ),
                      ),
                    ),
                    onPressed: _isLoading ? null : _skipInterests,
                  ),
                ),
              ],
            ),
          ],
          body: Column(
            children: [
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              
              // Page content
              Expanded(
                child: Stack(
                  children: [
                    PageView(
                      controller: _pageController,
                      physics: NeverScrollableScrollPhysics(),
                      children: [
                        _buildPage(
                          title: l10n.whatIsFavoriteSport,
                          options: outdoorOptions,
                          selectedIds: _selectedOutdoorActivities,
                          onToggleSelection: (id) =>
                              _toggleSelection(id, _selectedOutdoorActivities),
                        ),
                        _buildPage(
                          title: l10n.whatIsFavoriteCuisine,
                          options: cuisineOptions,
                          selectedIds: _selectedCuisines,
                          onToggleSelection: (id) =>
                              _toggleSelection(id, _selectedCuisines),
                        ),
                        _buildPage(
                          title: l10n.whatAreFavoriteTeams,
                          options: teamOptions,
                          selectedIds: _selectedTeams,
                          onToggleSelection: (id) =>
                              _toggleSelection(id, _selectedTeams),
                          isTeamPage: true,
                        ),
                        _buildPage(
                          title: l10n.whatAreCulturalInterests,
                          options: culturalOptions,
                          selectedIds: _selectedCulturalAttractions,
                          onToggleSelection: (id) => _toggleSelection(
                              id, _selectedCulturalAttractions),
                        ),
                      ],
                    ),
                    Positioned(
                      bottom: 24,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: CustomButton(
                          text: _currentPage == 3 ? l10n.createAccountButton : l10n.next,
                          onPressed: _nextPage,
                          isPrimary: true,
                          width: 160,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
