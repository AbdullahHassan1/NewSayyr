// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'صير';

  @override
  String get settings => 'الإعدادات';

  @override
  String get account => 'الحساب';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get personalInfoSubtitle => 'البريد الإلكتروني وتاريخ الميلاد';

  @override
  String get language => 'اللغة';

  @override
  String get languageSubtitle => 'اختر لغة التطبيق';

  @override
  String get support => 'الدعم';

  @override
  String get contactUs => 'تواصل معنا';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get languageSelection => 'اختيار اللغة';

  @override
  String get selectLanguage => 'اختر لغة التطبيق';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get currentLanguage => 'اللغة الحالية';

  @override
  String get languageChanged => 'تم تغيير اللغة بنجاح';

  @override
  String get restartApp =>
      'قد تحتاج إلى إعادة تشغيل التطبيق لرؤية جميع التغييرات';

  @override
  String get themeSelection => 'اختيار المظهر';

  @override
  String get selectTheme => 'اختر مظهر التطبيق';

  @override
  String get lightTheme => 'المظهر الفاتح';

  @override
  String get darkTheme => 'المظهر الداكن';

  @override
  String get systemTheme => 'مظهر النظام';

  @override
  String get lightThemeDescription => 'مظهر فاتح مريح للعين في النهار';

  @override
  String get darkThemeDescription => 'مظهر داكن يريح العين في الليل';

  @override
  String get systemThemeDescription => 'يتبع إعدادات مظهر جهازك';

  @override
  String get currentTheme => 'المظهر الحالي';

  @override
  String get themeChanged => 'تم تغيير المظهر إلى';

  @override
  String get themeSelectionInfo =>
      'سيتم تطبيق المظهر على جميع شاشات التطبيق فوراً';

  @override
  String get appearance => 'المظهر';

  @override
  String get appearanceSubtitle => 'اختر مظهر التطبيق';

  @override
  String get welcomeTitle => 'مرحبًا بك في سَيِّر';

  @override
  String get welcomeSubtitle => 'اكتشف أماكن جديدة وشارك تجاربك';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حساب جديد';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get signup => 'تسجيل';

  @override
  String get orContinueWith => 'أو تابع باستخدام';

  @override
  String get continueWithGoogle => 'متابعة مع جوجل';

  @override
  String get agreeToTerms => 'بالتسجيل، أنت توافق على';

  @override
  String get termsAndConditions => 'الشروط والأحكام';

  @override
  String get and => 'و';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get verifying => 'جاري التحقق...';

  @override
  String get usernameAlreadyExists => 'اسم المستخدم موجود بالفعل';

  @override
  String get usernameTooLong => 'اسم المستخدم طويل جداً';

  @override
  String get usernameAvailable => 'اسم المستخدم متاح';

  @override
  String get usernameMinLength =>
      'يجب أن يحتوي اسم المستخدم على 3 أحرف على الأقل';

  @override
  String get name => 'الإسم';

  @override
  String get nameTooLong => 'الإسم طويل جداً';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get saveProfile => 'حفظ الملف';

  @override
  String get profileSavedSuccessfully => 'تم حفظ الملف الشخصي بنجاح';

  @override
  String get photoGallery => 'معرض الصور';

  @override
  String get camera => 'الكاميرا';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String imageTooLarge(String size, String maxSize) {
    return 'الصورة كبيرة جداً ($size). الحد الأقصى هو $maxSize.';
  }

  @override
  String get ok => 'حسناً';

  @override
  String permissionDenied(String source) {
    return 'لم يتم السماح بالوصول إلى $source';
  }

  @override
  String get settingsAction => 'الإعدادات';

  @override
  String errorOccurred(String message) {
    return 'حدث خطأ: $message';
  }

  @override
  String get profilePhotoRemoved => 'تم إزالة الصورة الشخصية';

  @override
  String get undo => 'تراجع';

  @override
  String get gender => 'الجنس';

  @override
  String get male => 'ذكر';

  @override
  String get female => 'أنثى';

  @override
  String get preferNotToSay => 'أفضل عدم الإفصاح';

  @override
  String get selectGender => 'اختر الجنس';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get explore => 'استكشف';

  @override
  String get search => 'ابحث';

  @override
  String get plans => 'خططك';

  @override
  String get collections => 'مجموعاتك';

  @override
  String get yourPlans => 'خططك';

  @override
  String get yourCollections => 'مجموعاتك';

  @override
  String get interests => 'الاهتمامات';

  @override
  String get selectInterests => 'اختر اهتماماتك';

  @override
  String get selectInterestsSubtitle =>
      'اختر 3 اهتمامات على الأقل لمساعدتنا في تخصيص تجربتك';

  @override
  String get continueButton => 'متابعة';

  @override
  String get skip => 'تخطي';

  @override
  String get creatingAccount => 'جاري إنشاء الحساب...';

  @override
  String get whatIsFavoriteSport => 'ما هي رياضتك المفضلة؟';

  @override
  String get whatIsFavoriteCuisine => 'ما هو مطبخك المفضل؟';

  @override
  String get whatAreFavoriteTeams => 'ما هي فرقك المفضلة؟';

  @override
  String get whatAreCulturalInterests => 'ما هي اهتماماتك الثقافية؟';

  @override
  String get loadingError => 'حدث خطأ أثناء تحميل البيانات';

  @override
  String get dateOfBirthUpdated => 'تم تحديث تاريخ الميلاد بنجاح';

  @override
  String get updateDateOfBirthError => 'حدث خطأ أثناء تحديث تاريخ الميلاد';

  @override
  String get createNewPlan => 'إنشاء خطة جديدة';

  @override
  String get planName => 'اسم الخطة';

  @override
  String get enterPlanName => 'أدخل اسم الخطة';

  @override
  String get pleaseEnterPlanName => 'الرجاء إدخال اسم للخطة';

  @override
  String get create => 'إنشاء';

  @override
  String get cancel => 'إلغاء';

  @override
  String get addDestination => 'إضافة وجهة';

  @override
  String get noDestinations => 'لم تتم إضافة وجهات بعد';

  @override
  String get noCurrentPlans => 'لا توجد خطط حالية';

  @override
  String get createNewCollection => 'إنشاء مجموعة جديدة';

  @override
  String get collectionName => 'اسم المجموعة';

  @override
  String get enterCollectionName => 'أدخل اسم المجموعة';

  @override
  String get selectIcon => 'اختر أيقونة';

  @override
  String get addToCollection => 'إضافة إلى مجموعة';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get share => 'مشاركة';

  @override
  String get favorites => 'المفضلة';

  @override
  String get addToFavorites => 'إضافة إلى المفضلة';

  @override
  String get removeFromFavorites => 'إزالة من المفضلة';

  @override
  String get searchDestinations => 'ابحث عن وجهات';

  @override
  String get nearbyPlaces => 'أماكن قريبة';

  @override
  String get topRated => 'الأعلى تقييماً';

  @override
  String get recommended => 'موصى به';

  @override
  String get categories => 'الفئات';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get getDirections => 'الحصول على الاتجاهات';

  @override
  String get openingHours => 'ساعات العمل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get website => 'الموقع';

  @override
  String get address => 'العنوان';

  @override
  String get rating => 'التقييم';

  @override
  String get reviews => 'المراجعات';

  @override
  String get photos => 'الصور';

  @override
  String get description => 'الوصف';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get details => 'التفاصيل';

  @override
  String get location => 'الموقع';

  @override
  String get selectLocation => 'اختر الموقع';

  @override
  String get currentLocation => 'الموقع الحالي';

  @override
  String get searchLocation => 'ابحث عن موقع';

  @override
  String get confirm => 'تأكيد';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get done => 'تم';

  @override
  String get close => 'إغلاق';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get areYouSure => 'هل أنت متأكد؟';

  @override
  String get deleteConfirmation => 'هل أنت متأكد من أنك تريد حذف هذا؟';

  @override
  String get distance => 'المسافة';

  @override
  String get duration => 'المدة';

  @override
  String get route => 'المسار';

  @override
  String get start => 'بداية';

  @override
  String get end => 'نهاية';

  @override
  String get stops => 'محطات';

  @override
  String get noPlans => 'لا توجد خطط بعد';

  @override
  String get noCollections => 'لا توجد مجموعات بعد';

  @override
  String get createYourFirstPlan => 'أنشئ خطتك الأولى';

  @override
  String get createYourFirstCollection => 'أنشئ مجموعتك الأولى';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirmation => 'هل أنت متأكد من تسجيل الخروج؟';

  @override
  String get open => 'مفتوح';

  @override
  String get closed => 'مغلق';

  @override
  String get closingSoon => 'سيغلق قريباً';

  @override
  String get openingSoon => 'سيفتح قريباً';

  @override
  String get allDay => 'طوال اليوم';

  @override
  String get notAvailable => 'غير متوفر';

  @override
  String get filters => 'الفلاتر';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get sortByDistance => 'المسافة';

  @override
  String get sortByRating => 'التقييم';

  @override
  String get sortByNewest => 'الأحدث';

  @override
  String get all => 'الكل';

  @override
  String get unitKilometer => 'كم';

  @override
  String get unitMeter => 'م';

  @override
  String get unitMinute => 'دقيقة';

  @override
  String get unitMinutes => 'دقائق';

  @override
  String get unitHour => 'ساعة';

  @override
  String get unitHours => 'ساعات';

  @override
  String get apply => 'تطبيق';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get selectAll => 'اختر الكل';

  @override
  String get deselectAll => 'إلغاء اختيار الكل';

  @override
  String get selectYourLocation => 'اختر موقعك';

  @override
  String get categoryRestaurants => 'المطاعم';

  @override
  String get categoryCafes => 'المقاهي';

  @override
  String get categoryParks => 'المتنزهات';

  @override
  String get categoryShopping => 'التسوق';

  @override
  String get categoryTouristAttractions => 'المعالم السياحية';

  @override
  String get categoryEntertainment => 'الترفيه';

  @override
  String get categoryHealthBeauty => 'الصحة والجمال';

  @override
  String get categoryServices => 'الخدمات';

  @override
  String get filterArabic => 'عربي';

  @override
  String get filterItalian => 'إيطالي';

  @override
  String get filterAsian => 'آسيوي';

  @override
  String get filterAmerican => 'أمريكي';

  @override
  String get filterDesserts => 'حلويات';

  @override
  String get filterSpecialtyCoffee => 'قهوة مختصة';

  @override
  String get filterPopularCafes => 'مقاهي شعبية';

  @override
  String get filterQuietCafes => 'مقاهي هادئة';

  @override
  String get filterWorkCafes => 'مقاهي عمل';

  @override
  String get filterPublicGardens => 'حدائق عامة';

  @override
  String get filterPlaygrounds => 'ملاعب أطفال';

  @override
  String get filterPicnicAreas => 'مناطق تنزه';

  @override
  String get filterNaturalGardens => 'حدائق طبيعية';

  @override
  String get filterMalls => 'مولات';

  @override
  String get filterTraditionalMarkets => 'أسواق شعبية';

  @override
  String get filterSpecialtyStores => 'متاجر متخصصة';

  @override
  String get filterOutlets => 'منافذ تجارية';

  @override
  String get filterHistorical => 'تاريخية';

  @override
  String get filterCultural => 'ثقافية';

  @override
  String get filterNatural => 'طبيعية';

  @override
  String get filterRecreational => 'ترفيهية';

  @override
  String get filterGames => 'ألعاب';

  @override
  String get filterCinema => 'سينما';

  @override
  String get filterBowling => 'بولينغ';

  @override
  String get filterKarting => 'كارتينغ';

  @override
  String get filterTrampoline => 'ترامبولين';

  @override
  String get filterSalons => 'صالونات';

  @override
  String get filterBeautyCenters => 'مراكز تجميل';

  @override
  String get filterMassage => 'مساج';

  @override
  String get filterGyms => 'نوادي رياضية';

  @override
  String get filterBanks => 'بنوك';

  @override
  String get filterATMs => 'صرافات';

  @override
  String get filterHospitals => 'مستشفيات';

  @override
  String get filterPharmacies => 'صيدليات';

  @override
  String get filterPostOffices => 'مكاتب بريد';

  @override
  String get categoryRestaurantsSubtitle => 'اكتشف أفضل المطاعم';

  @override
  String get categoryCafesSubtitle => 'أجواء مميزة ومشروبات';

  @override
  String get categoryParksSubtitle => 'استمتع بالطبيعة';

  @override
  String get categoryShoppingSubtitle => 'مراكز التسوق والمولات';

  @override
  String get categoryTouristAttractionsSubtitle => 'اكتشف تاريخ المدينة';

  @override
  String get categoryEntertainmentSubtitle => 'أنشطة ممتعة ومثيرة';

  @override
  String get categoryHealthBeautySubtitle => 'مراكز الصحة والعناية';

  @override
  String get categoryServicesSubtitle => 'بنوك ومصارف وخدمات';

  @override
  String get browseCategories => 'تصفح الفئات';

  @override
  String get sortAndFilter => 'ترتيب وتصفية:';

  @override
  String get filterOptions => 'خيارات التصفية والترتيب';

  @override
  String get sortByLabel => 'ترتيب حسب:';

  @override
  String get filterByType => 'تصفية حسب النوع:';

  @override
  String placesFound(int count) {
    return 'تم العثور على $count مكان';
  }

  @override
  String get nearYou => 'بالقرب منك';

  @override
  String noResultsFor(String query) {
    return 'لا توجد نتائج للبحث \"$query\"';
  }

  @override
  String get filterOptionsTooltip => 'خيارات التصفية';

  @override
  String get noPlacesInCategory => 'لا توجد أماكن في هذه الفئة';

  @override
  String get tryOtherKeywords => 'جرب البحث بكلمات أخرى';

  @override
  String get tryOtherArea => 'جرب البحث في منطقة أخرى';

  @override
  String searchInCategory(String category) {
    return 'ابحث في $category...';
  }

  @override
  String get searchHint => 'ابحث عن وجهات، مطاعم، مقاهي...';

  @override
  String get tryOtherKeywordsOrSuggestions =>
      'جرب البحث بكلمات أخرى أو اختر من الاقتراحات';

  @override
  String get newSearch => 'بحث جديد';

  @override
  String get searchHistory => 'البحث السابق';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get noPreviousSearches => 'لا يوجد عمليات بحث سابقة';

  @override
  String get yourCurrentLocation => 'موقعك الحالي';

  @override
  String get startingPoint => 'نقطة البداية';

  @override
  String get placeTypeCafe => 'مقهى';

  @override
  String get placeTypeRestaurant => 'مطعم';

  @override
  String get placeTypeBakery => 'مخبز';

  @override
  String get placeTypeBar => 'بار';

  @override
  String get placeTypeTouristAttraction => 'معلم سياحي';

  @override
  String get placeTypeLandmark => 'معلم بارز';

  @override
  String get placeTypePointOfInterest => 'نقطة اهتمام';

  @override
  String get placeTypeStore => 'متجر';

  @override
  String get placeTypeShoppingMall => 'مركز تسوق';

  @override
  String get placeTypeClothing => 'ملابس';

  @override
  String get placeTypeHotel => 'فندق';

  @override
  String get placeTypeResort => 'منتجع';

  @override
  String get placeTypeMuseum => 'متحف';

  @override
  String get placeTypeArtGallery => 'معرض فني';

  @override
  String get placeTypePark => 'حديقة';

  @override
  String get placeTypeMosque => 'مسجد';

  @override
  String get placeTypeStadium => 'استاد';

  @override
  String get placeTypeGym => 'صالة رياضية';

  @override
  String get placeTypeSalon => 'صالون تجميل';

  @override
  String get placeTypeBarber => 'حلاق';

  @override
  String get placeTypeSupermarket => 'سوبرماركت';

  @override
  String get placeTypeLibrary => 'مكتبة';

  @override
  String get placeTypeCinema => 'سينما';

  @override
  String get placeTypeSchool => 'مدرسة';

  @override
  String get placeTypeUniversity => 'جامعة';

  @override
  String get placeTypePharmacy => 'صيدلية';

  @override
  String get placeTypeHospital => 'مستشفى';

  @override
  String get placeTypeSpa => 'سبا';

  @override
  String get placeTypeEntertainment => 'ترفيه';

  @override
  String get placeTypeElectronics => 'إلكترونيات';

  @override
  String get placeTypeDestination => 'وجهة';

  @override
  String get savingChanges => 'جاري الحفظ...';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get onlyEnglishLetters => 'يسمح فقط بالأحرف الإنجليزية والأرقام';

  @override
  String get publicProfile => 'لن تكون هذه جزءًا من ملفك العام';

  @override
  String get selectDateOfBirth => 'اختر تاريخ الميلاد';

  @override
  String get genderSelected => 'تم اختيار الجنس';

  @override
  String get nameMaxLength => 'يجب ألا يتجاوز الاسم 30 حرفًا';

  @override
  String get usernameMaxLength => 'يجب ألا يتجاوز اسم المستخدم 15 حرفًا';

  @override
  String get usernameMinLengthValidation =>
      'يجب أن يحتوي اسم المستخدم على 3 أحرف على الأقل';

  @override
  String get yourStats => 'إحصائياتك';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodAfternoon => 'مساء الخير';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String get whereDoYouWantToExplore => 'وين تبي تسَيِّر اليوم؟';

  @override
  String get sayyrSelections => 'اختيارات سَيِّر';

  @override
  String get gamesAndActivities => 'استكشاف الألعاب والأنشطة';

  @override
  String get noGamesAndActivities => 'لا توجد ألعاب وأنشطة قريبة';

  @override
  String get hotelBooking => 'حجز الفنادق';

  @override
  String get ticketBooking => 'حجز التذاكر';

  @override
  String get alqiddiyaNews => 'اخبار القدية';

  @override
  String get noNews => 'لا توجد اخبار';

  @override
  String get nearbyRestaurants => 'مطاعم قريبة منك';

  @override
  String get nearbyCoffeeShops => 'مقاهي قريبة منك';

  @override
  String get noSelectionsAvailable => 'لا توجد اختيارات متاحة';

  @override
  String get noNearbyRestaurants => 'لا توجد مطاعم قريبة';

  @override
  String get noNearbyCoffeeShops => 'لا توجد مقاهي قريبة';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get call => 'اتصال';

  @override
  String get enterYourLocation => 'ادخل موقعك';

  @override
  String get lookingForYou => 'قاعدين ندورك ...';

  @override
  String get confirmLocation => 'تأكيد الموقع';

  @override
  String get saving => 'جاري الحفظ...';

  @override
  String get selectLocationInSaudi =>
      'الرجاء اختيار موقع داخل المملكة العربية السعودية';

  @override
  String get pleaseSelectLocation => '❗ الرجاء اختيار موقع';

  @override
  String get enterAddressManually => 'أدخل العنوان يدوياً';

  @override
  String get locationNotFound =>
      '⚠️ تعذر العثور على هذا العنوان، يرجى المحاولة مرة أخرى';

  @override
  String get locationPermissionDenied =>
      'تم رفض إذن الموقع. يرجى تفعيله من إعدادات الجهاز للحصول على تجربة أفضل.';

  @override
  String get unknownLocation => 'موقع غير معروف';

  @override
  String get directions => 'الإتجاهات';

  @override
  String get destinationNotAvailable => 'موقع الوجهة غير متوفر';

  @override
  String get failedToCall => 'فشل في الاتصال بالوجهة';

  @override
  String get phoneNotAvailable => 'رقم الهاتف غير متوفر';

  @override
  String get failedToOpenWebsite => 'فشل في فتح الموقع الإلكتروني';

  @override
  String get websiteNotAvailable => 'الموقع الإلكتروني غير متوفر';

  @override
  String get openNow => 'مفتوح الآن';

  @override
  String get closedNow => 'مغلق الآن';

  @override
  String get unavailable => 'غير متوفر';

  @override
  String notAvailableWith(String item) {
    return '$item غير متوفر';
  }

  @override
  String ratingsCount(int count) {
    return '$count تقييم';
  }

  @override
  String get reviewsSingular => 'تقييم';

  @override
  String get noReviewsAvailable => 'لا توجد تقييمات متاحة';

  @override
  String get anonymousUser => 'مستخدم مجهول';

  @override
  String get arrivalTime => 'وقت الوصول';

  @override
  String get withTraffic => 'مع حركة المرور';

  @override
  String arrivalTimeWithTraffic(String time) {
    return 'وقت الوصول: $time (مع حركة المرور)';
  }

  @override
  String arrivalTimeNormal(String time) {
    return 'وقت الوصول: $time';
  }

  @override
  String get changeTransportMode => 'تغيير وسيلة النقل';

  @override
  String get cannotCalculateTravelTime =>
      'لا يمكن حساب وقت السفر، معلومات الموقع غير متوفرة';

  @override
  String get selectTransportMode => 'اختر وسيلة النقل';

  @override
  String get from => 'من';

  @override
  String fromLocation(String location) {
    return 'من: $location';
  }

  @override
  String get car => 'سيارة';

  @override
  String get walking => 'مشي';

  @override
  String get transit => 'مواصلات';

  @override
  String get bicycle => 'دراجة';

  @override
  String get locationNotAvailable => 'الموقع غير متوفر';

  @override
  String get travelInfoNotAvailable => 'معلومات الوصول غير متوفرة';

  @override
  String distanceLabel(String distance) {
    return 'المسافة: $distance';
  }

  @override
  String get unknownDestination => 'وجهة غير معروفة';

  @override
  String get failedToShareDestination => 'فشل في مشاركة الوجهة';

  @override
  String get addedToCollections => 'تمت الإضافة للمجموعات';

  @override
  String get saveToCollections => 'حفظ في المجموعات';

  @override
  String get additionalInformation => 'معلومات إضافية';

  @override
  String get locationOnMap => 'الموقع على الخريطة';

  @override
  String get ratingsSection => 'التقييمات';

  @override
  String get arrivalTimeSection => 'وقت الوصول';

  @override
  String get dineIn => 'تناول الطعام في المكان';

  @override
  String get takeout => 'طلب خارجي';

  @override
  String get delivery => 'توصيل';

  @override
  String get curbsidePickup => 'استلام من السيارة';

  @override
  String get reservable => 'قابل للحجز';

  @override
  String get servesBreakfast => 'يقدم فطور';

  @override
  String get servesLunch => 'يقدم غداء';

  @override
  String get servesDinner => 'يقدم عشاء';

  @override
  String get servesBeer => 'يقدم بيرة';

  @override
  String get servesWine => 'يقدم نبيذ';

  @override
  String get servesBrunch => 'يقدم برنش';

  @override
  String get servesVegetarianFood => 'يقدم طعام نباتي';

  @override
  String get outdoorSeating => 'جلسات خارجية';

  @override
  String get liveMusic => 'موسيقى حية';

  @override
  String get menuForChildren => 'قائمة للأطفال';

  @override
  String get servesCocktails => 'يقدم كوكتيلات';

  @override
  String get servesDessert => 'يقدم حلويات';

  @override
  String get servesCoffee => 'يقدم قهوة';

  @override
  String get goodForChildren => 'مناسب للأطفال';

  @override
  String get allowsDogs => 'يسمح بالكلاب';

  @override
  String get restroom => 'دورة مياه';

  @override
  String get goodForGroups => 'مناسب للمجموعات';

  @override
  String get goodForWatchingSports => 'مناسب لمشاهدة الرياضة';

  @override
  String get paymentOptions => 'خيارات الدفع';

  @override
  String get parkingOptions => 'خيارات الوقوف';

  @override
  String get accessibilityOptions => 'خيارات الوصول';

  @override
  String get destinationOrderSaved => 'تم حفظ ترتيب الوجهات بنجاح';

  @override
  String get changesCancelled => 'تم إلغاء التغييرات';

  @override
  String get notEnoughDestinationsForDirections =>
      'لا توجد وجهات كافية للتوجيه';

  @override
  String get reorderDestinations => 'إعادة ترتيب الوجهات';

  @override
  String get more => 'المزيد';

  @override
  String get dragToReorder => 'اسحب الوجهات لإعادة ترتيبها';

  @override
  String get byUser => 'بواسطة المستخدم';

  @override
  String get destination => 'وجهة';

  @override
  String get destinations => 'وجهات';

  @override
  String get calculatingTime => 'جاري حساب الوقت...';

  @override
  String get calculatingDistance => 'جاري حساب المسافة...';

  @override
  String get destinationChangedSuccessfully => 'تم تغيير الوجهة بنجاح';

  @override
  String get failedToChangeDestination => 'فشل في تغيير الوجهة';

  @override
  String get deleteDestination => 'حذف الوجهة';

  @override
  String deleteDestinationConfirmation(String name) {
    return 'هل أنت متأكد من حذف $name؟\nلا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get thisDestination => 'هذه الوجهة';

  @override
  String destinationDeleted(String name) {
    return 'تم حذف $name بنجاح';
  }

  @override
  String get theDestination => 'الوجهة';

  @override
  String get failedToDeleteDestination => 'فشل في حذف الوجهة';

  @override
  String get failedToAddDestination => 'فشل في إضافة الوجهة';

  @override
  String destinationAdded(String name) {
    return 'تمت إضافة $name بنجاح';
  }

  @override
  String get planUpdatedSuccessfully => 'تم تحديث الخطة بنجاح';

  @override
  String get planDeletedSuccessfully => 'تم حذف الخطة بنجاح';

  @override
  String maxDestinationsReached(int max) {
    return 'لقد وصلت إلى الحد الأقصى من الوجهات ($max)';
  }

  @override
  String get editPlan => 'تعديل الخطة';

  @override
  String get deletePlan => 'حذف الخطة';

  @override
  String get deletePlanConfirmation => 'هل أنت متأكد من حذف هذه الخطة؟';

  @override
  String get planCreatedSuccessfully => 'تم إنشاء الخطة بنجاح';

  @override
  String get errorCreatingPlan => 'حدث خطأ أثناء إنشاء الخطة';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get searchInPlans => 'ابحث في الخطط';

  @override
  String get noSearchResultsFound => 'لا توجد نتائج بحث';

  @override
  String get tryDifferentKeywords => 'حاول بكلمات بحث أخرى';

  @override
  String get addNewPlanPrompt => 'أضف خطة جديدة بالنقر على زر الإضافة';

  @override
  String get searchForDestinations => 'ابحث عن وجهات، مطاعم، مقاهي...';

  @override
  String get nearbyCafes => 'مقاهي قريبة';

  @override
  String get parks => 'متنزهات';

  @override
  String get shoppingMall => 'مركز تسوق';

  @override
  String get touristAttractions => 'معالم سياحية';

  @override
  String get smartSearch => 'البحث الذكي';

  @override
  String get smartSearchDescription => 'اوصف اللي تبحث عنه وسَيِّر بيلقاه لك';

  @override
  String get loadingPlanDetails => 'جاري تحميل تفاصيل الخطة...';

  @override
  String cannotAddMoreDestinations(int max) {
    return 'لا يمكن إضافة أكثر من $max وجهات';
  }

  @override
  String get error => 'خطأ';

  @override
  String get mapServiceTakingTooLong =>
      'خدمة الخرائط تستغرق وقتًا طويلًا. يرجى المحاولة مرة أخرى.';

  @override
  String get connectionTimeout =>
      'انتهت مهلة الاتصال. يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.';

  @override
  String get errorLoadingMap =>
      'حدث خطأ أثناء تحميل الخريطة. يرجى المحاولة مرة أخرى.';

  @override
  String get noDestinationsSpecified => 'لا توجد وجهات محددة';

  @override
  String get calculatingRoute => 'جاري حساب المسار...';

  @override
  String get cannotFindRoute =>
      'لا يمكن إيجاد مسار بين الوجهات المحددة. يرجى المحاولة مرة أخرى.';

  @override
  String get needTwoDestinations => 'يرجى تحديد وجهتين على الأقل لعرض المسار';

  @override
  String destinationNumber(int number) {
    return 'وجهة $number';
  }

  @override
  String get planOnMap => 'الخطة على الخريطة';

  @override
  String get loadingMap => 'جاري تحميل الخريطة...';

  @override
  String maxDestinationsReachedInfo(int max) {
    return 'تم الوصول للحد الأقصى ($max وجهات)';
  }

  @override
  String get changeDestination => 'تغيير الوجهة';

  @override
  String get deleteDestinationMenu => 'حذف الوجهة';

  @override
  String get unknown => 'غير معروف';

  @override
  String get addressNotAvailable => 'عنوان غير متوفر';

  @override
  String get searchInCollections => 'ابحث في المجموعات';

  @override
  String get noSearchResults => 'لا توجد نتائج بحث';

  @override
  String get tryDifferentSearchTerms => 'حاول بكلمات بحث أخرى';

  @override
  String get noDestinationsYet => 'لا توجد وجهات';

  @override
  String get singleDestination => 'وجهة واحدة';

  @override
  String destinationsCount(int count) {
    return '$count وجهات';
  }

  @override
  String get errorRemovingDestination => 'حدث خطأ أثناء إزالة الوجهة';

  @override
  String get cannotDeleteDefaultCollection => 'لا يمكن حذف المجموعة الافتراضية';

  @override
  String collectionDeletedSuccessfully(String name) {
    return 'تم حذف \"$name\" بنجاح';
  }

  @override
  String get errorDeletingCollection => 'حدث خطأ أثناء حذف المجموعة';

  @override
  String get collectionWillBeDeletedPermanently =>
      'سيتم حذف المجموعة من قائمة مجموعاتك نهائيًا.';

  @override
  String get destinationsOrderSavedSuccessfully => 'تم حفظ ترتيب الوجهات بنجاح';

  @override
  String get errorSavingDestinationsOrder => 'حدث خطأ أثناء حفظ ترتيب الوجهات';

  @override
  String get cannotReorderEmptyList => 'لا يمكن إعادة ترتيب قائمة فارغة';

  @override
  String get dragItemsToReorder =>
      'اسحب العناصر لإعادة ترتيبها ثم اضغط على حفظ';

  @override
  String get cannotEditDefaultCollection => 'لا يمكن تعديل المجموعة الافتراضية';

  @override
  String get newCollection => 'مجموعة جديدة';

  @override
  String get enterCollectionNameHint => 'أدخل اسمًا للمجموعة';

  @override
  String get chooseIcon => 'اختر أيقونة';

  @override
  String get chooseColor => 'اختر لون';

  @override
  String get pleaseEnterCollectionName => 'يرجى إدخال اسم للمجموعة';

  @override
  String get collectionCreatedSuccessfully => 'تم إنشاء المجموعة بنجاح';

  @override
  String get errorCreatingCollection => 'حدث خطأ أثناء إنشاء المجموعة';

  @override
  String removedFromCollection(String destinationName, String collectionName) {
    return 'تمت إزالة \"$destinationName\" من $collectionName';
  }

  @override
  String get errorRemovingDestinationMessage => 'حدث خطأ أثناء إزالة الوجهة';

  @override
  String get cannotDeleteDefaultCollectionMessage =>
      'لا يمكن حذف المجموعة الافتراضية';

  @override
  String collectionDeletedMessage(String collectionName) {
    return 'تم حذف \"$collectionName\" بنجاح';
  }

  @override
  String get confirmDelete => 'تأكيد الحذف';

  @override
  String confirmDeleteCollection(String collectionName) {
    return 'هل أنت متأكد من حذف مجموعة \"$collectionName\"؟';
  }

  @override
  String get destinationsOrderSavedMessage => 'تم حفظ ترتيب الوجهات بنجاح';

  @override
  String get errorSavingDestinationsOrderMessage =>
      'حدث خطأ أثناء حفظ ترتيب الوجهات';

  @override
  String get cannotReorderEmptyListMessage => 'لا يمكن إعادة ترتيب قائمة فارغة';

  @override
  String get dragItemsToReorderMessage =>
      'اسحب العناصر لإعادة ترتيبها ثم اضغط على حفظ';

  @override
  String get errorSavingDestination => 'حدث خطأ أثناء حفظ الوجهة';

  @override
  String addedToCollectionSuccess(
      String destinationName, String collectionName) {
    return 'تمت إضافة \"$destinationName\" إلى $collectionName';
  }

  @override
  String removedFromCollectionSuccess(
      String destinationName, String collectionName) {
    return 'تمت إزالة \"$destinationName\" من $collectionName';
  }

  @override
  String get savedToCollections => 'تم الحفظ في المجموعات';

  @override
  String get editCollection => 'تعديل المجموعة';

  @override
  String get cannotEditDefaultCollectionMessage =>
      'لا يمكن تعديل المجموعة الافتراضية';

  @override
  String get reorder => 'إعادة الترتيب';

  @override
  String get deleteCollection => 'حذف المجموعة';

  @override
  String get cannotDeleteDefaultCollectionMenuItem =>
      'لا يمكن حذف المجموعة الافتراضية';

  @override
  String get pleaseEnterCollectionNameMessage => 'يرجى إدخال اسم للمجموعة';

  @override
  String get collectionUpdatedSuccessfully => 'تم تحديث المجموعة بنجاح';

  @override
  String get errorUpdatingCollection => 'حدث خطأ أثناء تحديث المجموعة';

  @override
  String get exploreDestinations => 'استكشف الوجهات';

  @override
  String destinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وجهات',
      one: 'وجهة',
    );
    return '$count $_temp0';
  }

  @override
  String noDestinationsInCollection(String collectionName) {
    return 'لا توجد وجهات في $collectionName بعد';
  }

  @override
  String addDestinationsToCollection(String collectionName) {
    return 'قم بإضافة وجهات إلى $collectionName لتظهر هنا';
  }

  @override
  String get errorDeletingCollectionDetails => 'حدث خطأ أثناء حذف المجموعة';

  @override
  String passwordResetLinkSent(String email) {
    return 'تم إرسال رابط إعادة التعيين إلى $email';
  }

  @override
  String get accountNotFoundEmail =>
      'عذراً، لم نتمكن من العثور على حساب مرتبط بالبريد الإلكتروني.';

  @override
  String errorWithMessage(String message) {
    return 'خطأ: $message';
  }

  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordInstructions =>
      'أدخل بريدك الإلكتروني لإرسال رابط إعادة التعيين';

  @override
  String get sendResetLink => 'إرسال رابط إعادة التعيين';

  @override
  String get googleAccountAlreadyRegistered =>
      'البريد الإلكتروني لحساب جوجل مسجل بالفعل، يرجى تسجيل الدخول';

  @override
  String get fillAllFields => 'يرجى ملء جميع الحقول';

  @override
  String get usernameMinLength3 =>
      'يجب أن يحتوي اسم المستخدم على ٣ أحرف على الأقل';

  @override
  String get usernameMaxLength15 => 'يجب أن لا يتجاوز اسم المستخدم ١٥ حرف';

  @override
  String get emailTooLong =>
      'البريد الإلكتروني طويل جداً (الحد الأقصى 254 حرف)';

  @override
  String get enterValidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get emailLocalPartTooLong =>
      'الجزء المحلي من البريد الإلكتروني طويل جداً (الحد الأقصى 64 حرف)';

  @override
  String get emailDomainTooLong =>
      'مجال البريد الإلكتروني طويل جداً (الحد الأقصى 255 حرف)';

  @override
  String get passwordMinLength8 =>
      'كلمة المرور يجب أن تحتوي على ٨ أحرف على الأقل';

  @override
  String get passwordInvalidCharacters =>
      'كلمة المرور يجب أن تحتوي على أحرف إنجليزية وأرقام ورموز فقط';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get emailAlreadyInUse => 'البريد الإلكتروني مستخدم بالفعل';

  @override
  String get pleaseEnterEmail => 'يرجى إدخال البريد الإلكتروني';

  @override
  String get emailFormatInvalid => 'تنسيق البريد الإلكتروني غير صحيح';

  @override
  String passwordStrength(String strength) {
    return 'قوة كلمة المرور: $strength';
  }

  @override
  String get passwordStrengthWeak => 'ضعيفة';

  @override
  String get passwordStrengthMedium => 'متوسطة';

  @override
  String get passwordStrengthStrong => 'قوية';

  @override
  String get passwordRequirements =>
      'يجب أن تحتوي على ٨ أحرف على الأقل بأحرف إنجليزية';

  @override
  String get usernameAllowedCharacters =>
      'يُسمح فقط بالحروف الإنجليزية والأرقام والرموز - _';

  @override
  String get createAccountButton => 'إنشاء الحساب';

  @override
  String get switchingToEnglish => 'Switching to English...';

  @override
  String get switchingToArabic => 'جاري التغيير إلى العربية...';

  @override
  String get languageChangeError =>
      'Error changing language / حدث خطأ أثناء تغيير اللغة';

  @override
  String get invalidCredentials =>
      'بيانات تسجيل الدخول غير صحيحة، يرجى التحقق والمحاولة مرة أخرى';

  @override
  String get emailAlreadyRegistered =>
      'البريد الإلكتروني مسجل بالفعل، يرجى تسجيل الدخول أو استخدام بريد آخر';

  @override
  String get invalidEmailAddress =>
      'البريد الإلكتروني غير صالح، يرجى إدخال بريد صحيح';

  @override
  String get weakPassword =>
      'كلمة المرور ضعيفة، يجب أن تحتوي على ٦ أحرف على الأقل';

  @override
  String get accountDisabled => 'تم تعطيل الحساب، يرجى التواصل مع الدعم';

  @override
  String get tooManyAttempts => 'عدد محاولات كثيرة، يرجى المحاولة لاحقاً';

  @override
  String get unexpectedError => 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى';

  @override
  String get pleaseEnterAllData => 'يرجى إدخال جميع البيانات المطلوبة';

  @override
  String get invalidLoginCredentials => 'بيانات تسجيل الدخول غير صحيحة';

  @override
  String get invalidCredentialsData => 'بيانات تسجيل الدخول غير صالحة';

  @override
  String get verificationError => 'حدث خطأ أثناء التحقق من البيانات';

  @override
  String get invalidEmail => 'البريد الإلكتروني غير صالح';

  @override
  String get operationNotAllowed => 'عملية غير مسموح بها';

  @override
  String get unknownError => 'حدث خطأ غير معروف';

  @override
  String get accountCreationFailed =>
      'فشل إنشاء الحساب، يرجى المحاولة مرة أخرى';

  @override
  String get googleSignInError =>
      'حدث خطأ غير متوقع أثناء تسجيل الدخول بحساب جوجل';

  @override
  String get googleAccountNotRegistered =>
      'حساب جوجل غير مسجل في التطبيق، يرجى إنشاء حساب جديد أولاً';

  @override
  String get passwordMinLength6 =>
      'كلمة المرور يجب أن تحتوي على ٦ أحرف على الأقل';
}
