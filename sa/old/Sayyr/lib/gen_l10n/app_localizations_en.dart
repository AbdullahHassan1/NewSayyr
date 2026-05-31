// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sayyr';

  @override
  String get settings => 'Settings';

  @override
  String get account => 'Account';

  @override
  String get personalInfo => 'Personal Information';

  @override
  String get personalInfoSubtitle => 'Email and date of birth';

  @override
  String get language => 'Language';

  @override
  String get languageSubtitle => 'Choose app language';

  @override
  String get support => 'Support';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get signOut => 'Sign Out';

  @override
  String get languageSelection => 'Language Selection';

  @override
  String get selectLanguage => 'Choose the app language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get currentLanguage => 'Current Language';

  @override
  String get languageChanged => 'Language changed successfully';

  @override
  String get restartApp => 'You may need to restart the app to see all changes';

  @override
  String get themeSelection => 'Theme Selection';

  @override
  String get selectTheme => 'Choose the app theme';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get systemTheme => 'System Theme';

  @override
  String get lightThemeDescription => 'Bright theme comfortable for daytime';

  @override
  String get darkThemeDescription =>
      'Dark theme that\'s easy on the eyes at night';

  @override
  String get systemThemeDescription => 'Follows your device\'s theme settings';

  @override
  String get currentTheme => 'Current Theme';

  @override
  String get themeChanged => 'Theme changed to';

  @override
  String get themeSelectionInfo =>
      'The theme will be applied to all app screens immediately';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSubtitle => 'Choose app theme';

  @override
  String get welcomeTitle => 'Welcome to Sayyr';

  @override
  String get welcomeSubtitle =>
      'Discover new places and share your experiences';

  @override
  String get login => 'Log In';

  @override
  String get createAccount => 'Create New Account';

  @override
  String get username => 'Username';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signup => 'Sign Up';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get agreeToTerms => 'By signing up, you agree to our';

  @override
  String get termsAndConditions => 'Terms and Conditions';

  @override
  String get and => 'and';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get verifying => 'Verifying...';

  @override
  String get usernameAlreadyExists => 'Username already exists';

  @override
  String get usernameTooLong => 'Username is too long';

  @override
  String get usernameAvailable => 'Username available';

  @override
  String get usernameMinLength => 'Username must be at least 3 characters';

  @override
  String get name => 'Name';

  @override
  String get nameTooLong => 'Name is too long';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get saveProfile => 'Save Profile';

  @override
  String get profileSavedSuccessfully => 'Profile saved successfully';

  @override
  String get photoGallery => 'Photo Gallery';

  @override
  String get camera => 'Camera';

  @override
  String get removePhoto => 'Remove Photo';

  @override
  String imageTooLarge(String size, String maxSize) {
    return 'Image is too large ($size). Maximum is $maxSize.';
  }

  @override
  String get ok => 'OK';

  @override
  String permissionDenied(String source) {
    return 'Permission to $source was not granted';
  }

  @override
  String get settingsAction => 'Settings';

  @override
  String errorOccurred(String message) {
    return 'An error occurred: $message';
  }

  @override
  String get profilePhotoRemoved => 'Profile photo removed';

  @override
  String get undo => 'Undo';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get preferNotToSay => 'Prefer not to say';

  @override
  String get selectGender => 'Select Gender';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get explore => 'Explore';

  @override
  String get search => 'Search';

  @override
  String get plans => 'Plans';

  @override
  String get collections => 'Collections';

  @override
  String get yourPlans => 'Your Plans';

  @override
  String get yourCollections => 'Your Collections';

  @override
  String get interests => 'Interests';

  @override
  String get selectInterests => 'Select Your Interests';

  @override
  String get selectInterestsSubtitle =>
      'Choose at least 3 interests to help us personalize your experience';

  @override
  String get continueButton => 'Continue';

  @override
  String get skip => 'Skip';

  @override
  String get creatingAccount => 'Creating account...';

  @override
  String get whatIsFavoriteSport => 'What is your favorite sport?';

  @override
  String get whatIsFavoriteCuisine => 'What is your favorite cuisine?';

  @override
  String get whatAreFavoriteTeams => 'What are your favorite teams?';

  @override
  String get whatAreCulturalInterests => 'What are your cultural interests?';

  @override
  String get loadingError => 'An error occurred while loading data';

  @override
  String get dateOfBirthUpdated => 'Date of birth updated successfully';

  @override
  String get updateDateOfBirthError =>
      'An error occurred while updating date of birth';

  @override
  String get createNewPlan => 'Create New Plan';

  @override
  String get planName => 'Plan Name';

  @override
  String get enterPlanName => 'Enter plan name';

  @override
  String get pleaseEnterPlanName => 'Please enter a plan name';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get addDestination => 'Add Destination';

  @override
  String get noDestinations => 'No destinations added yet';

  @override
  String get noCurrentPlans => 'No current plans';

  @override
  String get createNewCollection => 'Create New Collection';

  @override
  String get collectionName => 'Collection Name';

  @override
  String get enterCollectionName => 'Enter collection name';

  @override
  String get selectIcon => 'Select Icon';

  @override
  String get addToCollection => 'Add to Collection';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get share => 'Share';

  @override
  String get favorites => 'Favorites';

  @override
  String get addToFavorites => 'Add to Favorites';

  @override
  String get removeFromFavorites => 'Remove from Favorites';

  @override
  String get searchDestinations => 'Search destinations';

  @override
  String get nearbyPlaces => 'Nearby Places';

  @override
  String get topRated => 'Top Rated';

  @override
  String get recommended => 'Recommended';

  @override
  String get categories => 'Categories';

  @override
  String get viewAll => 'View All';

  @override
  String get loading => 'Loading...';

  @override
  String get noResults => 'No results found';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get getDirections => 'Get Directions';

  @override
  String get openingHours => 'Opening Hours';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get website => 'Website';

  @override
  String get address => 'Address';

  @override
  String get rating => 'Rating';

  @override
  String get reviews => 'Reviews';

  @override
  String get photos => 'Photos';

  @override
  String get description => 'Description';

  @override
  String get overview => 'Overview';

  @override
  String get details => 'Details';

  @override
  String get location => 'Location';

  @override
  String get selectLocation => 'Select Location';

  @override
  String get currentLocation => 'Current Location';

  @override
  String get searchLocation => 'Search for a location';

  @override
  String get confirm => 'Confirm';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get deleteConfirmation => 'Are you sure you want to delete this?';

  @override
  String get distance => 'Distance';

  @override
  String get duration => 'Duration';

  @override
  String get route => 'Route';

  @override
  String get start => 'Start';

  @override
  String get end => 'End';

  @override
  String get stops => 'Stops';

  @override
  String get noPlans => 'No plans yet';

  @override
  String get noCollections => 'No collections yet';

  @override
  String get createYourFirstPlan => 'Create your first plan';

  @override
  String get createYourFirstCollection => 'Create your first collection';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirmation => 'Are you sure you want to logout?';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String get closingSoon => 'Closing soon';

  @override
  String get openingSoon => 'Opening soon';

  @override
  String get allDay => 'All day';

  @override
  String get notAvailable => 'Not available';

  @override
  String get filters => 'Filters';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortByDistance => 'Distance';

  @override
  String get sortByRating => 'Rating';

  @override
  String get sortByNewest => 'Newest';

  @override
  String get all => 'All';

  @override
  String get unitKilometer => 'km';

  @override
  String get unitMeter => 'm';

  @override
  String get unitMinute => 'minute';

  @override
  String get unitMinutes => 'minutes';

  @override
  String get unitHour => 'hour';

  @override
  String get unitHours => 'hours';

  @override
  String get apply => 'Apply';

  @override
  String get reset => 'Reset';

  @override
  String get selectAll => 'Select All';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get selectYourLocation => 'Select location';

  @override
  String get categoryRestaurants => 'Restaurants';

  @override
  String get categoryCafes => 'Cafes';

  @override
  String get categoryParks => 'Parks';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryTouristAttractions => 'Tourist Attractions';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryHealthBeauty => 'Health & Beauty';

  @override
  String get categoryServices => 'Services';

  @override
  String get filterArabic => 'Arabic';

  @override
  String get filterItalian => 'Italian';

  @override
  String get filterAsian => 'Asian';

  @override
  String get filterAmerican => 'American';

  @override
  String get filterDesserts => 'Desserts';

  @override
  String get filterSpecialtyCoffee => 'Specialty Coffee';

  @override
  String get filterPopularCafes => 'Popular Cafes';

  @override
  String get filterQuietCafes => 'Quiet Cafes';

  @override
  String get filterWorkCafes => 'Work Cafes';

  @override
  String get filterPublicGardens => 'Public Gardens';

  @override
  String get filterPlaygrounds => 'Playgrounds';

  @override
  String get filterPicnicAreas => 'Picnic Areas';

  @override
  String get filterNaturalGardens => 'Natural Gardens';

  @override
  String get filterMalls => 'Malls';

  @override
  String get filterTraditionalMarkets => 'Traditional Markets';

  @override
  String get filterSpecialtyStores => 'Specialty Stores';

  @override
  String get filterOutlets => 'Outlets';

  @override
  String get filterHistorical => 'Historical';

  @override
  String get filterCultural => 'Cultural';

  @override
  String get filterNatural => 'Natural';

  @override
  String get filterRecreational => 'Recreational';

  @override
  String get filterGames => 'Games';

  @override
  String get filterCinema => 'Cinema';

  @override
  String get filterBowling => 'Bowling';

  @override
  String get filterKarting => 'Karting';

  @override
  String get filterTrampoline => 'Trampoline';

  @override
  String get filterSalons => 'Salons';

  @override
  String get filterBeautyCenters => 'Beauty Centers';

  @override
  String get filterMassage => 'Massage';

  @override
  String get filterGyms => 'Gyms';

  @override
  String get filterBanks => 'Banks';

  @override
  String get filterATMs => 'ATMs';

  @override
  String get filterHospitals => 'Hospitals';

  @override
  String get filterPharmacies => 'Pharmacies';

  @override
  String get filterPostOffices => 'Post Offices';

  @override
  String get categoryRestaurantsSubtitle => 'Discover the best restaurants';

  @override
  String get categoryCafesSubtitle => 'Unique atmosphere and drinks';

  @override
  String get categoryParksSubtitle => 'Enjoy nature';

  @override
  String get categoryShoppingSubtitle => 'Shopping centers and malls';

  @override
  String get categoryTouristAttractionsSubtitle => 'Discover city history';

  @override
  String get categoryEntertainmentSubtitle => 'Fun and exciting activities';

  @override
  String get categoryHealthBeautySubtitle => 'Health and wellness';

  @override
  String get categoryServicesSubtitle => 'Banks and financial services';

  @override
  String get browseCategories => 'Browse Categories';

  @override
  String get sortAndFilter => 'Sort & Filter:';

  @override
  String get filterOptions => 'Filter & Sort Options';

  @override
  String get sortByLabel => 'Sort by:';

  @override
  String get filterByType => 'Filter by type:';

  @override
  String placesFound(int count) {
    return '$count place(s) found';
  }

  @override
  String get nearYou => 'Near you';

  @override
  String noResultsFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get filterOptionsTooltip => 'Filter options';

  @override
  String get noPlacesInCategory => 'No places in this category';

  @override
  String get tryOtherKeywords => 'Try searching with other keywords';

  @override
  String get tryOtherArea => 'Try searching in another area';

  @override
  String searchInCategory(String category) {
    return 'Search in $category...';
  }

  @override
  String get searchHint => 'Search for destinations, restaurants, cafes...';

  @override
  String get tryOtherKeywordsOrSuggestions =>
      'Try searching with other keywords or choose from suggestions';

  @override
  String get newSearch => 'New Search';

  @override
  String get searchHistory => 'Search History';

  @override
  String get clearAll => 'Clear All';

  @override
  String get noPreviousSearches => 'No previous searches';

  @override
  String get yourCurrentLocation => 'Your Current Location';

  @override
  String get startingPoint => 'Starting Point';

  @override
  String get placeTypeCafe => 'Cafe';

  @override
  String get placeTypeRestaurant => 'Restaurant';

  @override
  String get placeTypeBakery => 'Bakery';

  @override
  String get placeTypeBar => 'Bar';

  @override
  String get placeTypeTouristAttraction => 'Tourist Attraction';

  @override
  String get placeTypeLandmark => 'Landmark';

  @override
  String get placeTypePointOfInterest => 'Point of Interest';

  @override
  String get placeTypeStore => 'Store';

  @override
  String get placeTypeShoppingMall => 'Shopping Mall';

  @override
  String get placeTypeClothing => 'Clothing';

  @override
  String get placeTypeHotel => 'Hotel';

  @override
  String get placeTypeResort => 'Resort';

  @override
  String get placeTypeMuseum => 'Museum';

  @override
  String get placeTypeArtGallery => 'Art Gallery';

  @override
  String get placeTypePark => 'Park';

  @override
  String get placeTypeMosque => 'Mosque';

  @override
  String get placeTypeStadium => 'Stadium';

  @override
  String get placeTypeGym => 'Gym';

  @override
  String get placeTypeSalon => 'Salon';

  @override
  String get placeTypeBarber => 'Barber';

  @override
  String get placeTypeSupermarket => 'Supermarket';

  @override
  String get placeTypeLibrary => 'Library';

  @override
  String get placeTypeCinema => 'Cinema';

  @override
  String get placeTypeSchool => 'School';

  @override
  String get placeTypeUniversity => 'University';

  @override
  String get placeTypePharmacy => 'Pharmacy';

  @override
  String get placeTypeHospital => 'Hospital';

  @override
  String get placeTypeSpa => 'Spa';

  @override
  String get placeTypeEntertainment => 'Entertainment';

  @override
  String get placeTypeElectronics => 'Electronics';

  @override
  String get placeTypeDestination => 'Destination';

  @override
  String get savingChanges => 'Saving...';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get onlyEnglishLetters =>
      'Only English letters and numbers are allowed';

  @override
  String get publicProfile => 'This will not be part of your public profile';

  @override
  String get selectDateOfBirth => 'Select Date of Birth';

  @override
  String get genderSelected => 'Gender selected';

  @override
  String get nameMaxLength => 'Name must not exceed 30 characters';

  @override
  String get usernameMaxLength => 'Username must not exceed 15 characters';

  @override
  String get usernameMinLengthValidation =>
      'Username must be at least 3 characters';

  @override
  String get yourStats => 'Your Stats';

  @override
  String get goodMorning => 'Good Morning';

  @override
  String get goodAfternoon => 'Good Afternoon';

  @override
  String get goodEvening => 'Good Evening';

  @override
  String get whereDoYouWantToExplore => 'Where do you want to visit today?';

  @override
  String get sayyrSelections => 'Sayyr\'s Selections';

  @override
  String get gamesAndActivities => 'Explore Games and Activities';

  @override
  String get noGamesAndActivities => 'No nearby games and activities';

  @override
  String get hotelBooking => 'Hotel Booking';

  @override
  String get ticketBooking => 'Ticket Booking';

  @override
  String get alqiddiyaNews => 'AlQiddiya News';

  @override
  String get noNews => 'No news available';

  @override
  String get nearbyRestaurants => 'Nearby Restaurants';

  @override
  String get nearbyCoffeeShops => 'Nearby Coffee Shops';

  @override
  String get noSelectionsAvailable => 'No selections available';

  @override
  String get noNearbyRestaurants => 'No nearby restaurants';

  @override
  String get noNearbyCoffeeShops => 'No nearby coffee shops';

  @override
  String get retry => 'Retry';

  @override
  String get call => 'Call';

  @override
  String get enterYourLocation => 'Enter Your Location';

  @override
  String get lookingForYou => 'Looking for you...';

  @override
  String get confirmLocation => 'Confirm Location';

  @override
  String get saving => 'Saving...';

  @override
  String get selectLocationInSaudi =>
      'Please select a location within Saudi Arabia';

  @override
  String get pleaseSelectLocation => '❗ Please select a location';

  @override
  String get enterAddressManually => 'Enter address manually';

  @override
  String get locationNotFound =>
      '⚠️ Unable to find this address, please try again';

  @override
  String get locationPermissionDenied =>
      'Location permission denied. Please enable it from device settings for a better experience.';

  @override
  String get unknownLocation => 'Unknown location';

  @override
  String get directions => 'Directions';

  @override
  String get destinationNotAvailable => 'Destination location not available';

  @override
  String get failedToCall => 'Failed to call destination';

  @override
  String get phoneNotAvailable => 'Phone number not available';

  @override
  String get failedToOpenWebsite => 'Failed to open website';

  @override
  String get websiteNotAvailable => 'Website not available';

  @override
  String get openNow => 'Open now';

  @override
  String get closedNow => 'Closed now';

  @override
  String get unavailable => 'Not available';

  @override
  String notAvailableWith(String item) {
    return '$item not available';
  }

  @override
  String ratingsCount(int count) {
    return '$count ratings';
  }

  @override
  String get reviewsSingular => 'review';

  @override
  String get noReviewsAvailable => 'No reviews available';

  @override
  String get anonymousUser => 'Anonymous user';

  @override
  String get arrivalTime => 'Arrival time';

  @override
  String get withTraffic => 'with traffic';

  @override
  String arrivalTimeWithTraffic(String time) {
    return 'Arrival time: $time (with traffic)';
  }

  @override
  String arrivalTimeNormal(String time) {
    return 'Arrival time: $time';
  }

  @override
  String get changeTransportMode => 'Change transport mode';

  @override
  String get cannotCalculateTravelTime =>
      'Cannot calculate travel time, location information not available';

  @override
  String get selectTransportMode => 'Select transport mode';

  @override
  String get from => 'From';

  @override
  String fromLocation(String location) {
    return 'From: $location';
  }

  @override
  String get car => 'Car';

  @override
  String get walking => 'Walking';

  @override
  String get transit => 'Transit';

  @override
  String get bicycle => 'Bicycle';

  @override
  String get locationNotAvailable => 'Location not available';

  @override
  String get travelInfoNotAvailable => 'Travel info not available';

  @override
  String distanceLabel(String distance) {
    return 'Distance: $distance';
  }

  @override
  String get unknownDestination => 'Unknown destination';

  @override
  String get failedToShareDestination => 'Failed to share destination';

  @override
  String get addedToCollections => 'Added to collections';

  @override
  String get saveToCollections => 'Save to collections';

  @override
  String get additionalInformation => 'Additional Information';

  @override
  String get locationOnMap => 'Location on Map';

  @override
  String get ratingsSection => 'Ratings';

  @override
  String get arrivalTimeSection => 'Arrival Time';

  @override
  String get dineIn => 'Dine-in';

  @override
  String get takeout => 'Takeout';

  @override
  String get delivery => 'Delivery';

  @override
  String get curbsidePickup => 'Curbside pickup';

  @override
  String get reservable => 'Reservable';

  @override
  String get servesBreakfast => 'Serves breakfast';

  @override
  String get servesLunch => 'Serves lunch';

  @override
  String get servesDinner => 'Serves dinner';

  @override
  String get servesBeer => 'Serves beer';

  @override
  String get servesWine => 'Serves wine';

  @override
  String get servesBrunch => 'Serves brunch';

  @override
  String get servesVegetarianFood => 'Serves vegetarian food';

  @override
  String get outdoorSeating => 'Outdoor seating';

  @override
  String get liveMusic => 'Live music';

  @override
  String get menuForChildren => 'Menu for children';

  @override
  String get servesCocktails => 'Serves cocktails';

  @override
  String get servesDessert => 'Serves dessert';

  @override
  String get servesCoffee => 'Serves coffee';

  @override
  String get goodForChildren => 'Good for children';

  @override
  String get allowsDogs => 'Allows dogs';

  @override
  String get restroom => 'Restroom';

  @override
  String get goodForGroups => 'Good for groups';

  @override
  String get goodForWatchingSports => 'Good for watching sports';

  @override
  String get paymentOptions => 'Payment options';

  @override
  String get parkingOptions => 'Parking options';

  @override
  String get accessibilityOptions => 'Accessibility options';

  @override
  String get destinationOrderSaved => 'Destination order saved successfully';

  @override
  String get changesCancelled => 'Changes cancelled';

  @override
  String get notEnoughDestinationsForDirections =>
      'Not enough destinations for directions';

  @override
  String get reorderDestinations => 'Reorder Destinations';

  @override
  String get more => 'More';

  @override
  String get dragToReorder => 'Drag destinations to reorder them';

  @override
  String get byUser => 'By User';

  @override
  String get destination => 'Destination';

  @override
  String get destinations => 'Destinations';

  @override
  String get calculatingTime => 'Calculating time...';

  @override
  String get calculatingDistance => 'Calculating distance...';

  @override
  String get destinationChangedSuccessfully =>
      'Destination changed successfully';

  @override
  String get failedToChangeDestination => 'Failed to change destination';

  @override
  String get deleteDestination => 'Delete Destination';

  @override
  String deleteDestinationConfirmation(String name) {
    return 'Are you sure you want to delete $name?\nThis action cannot be undone.';
  }

  @override
  String get thisDestination => 'this destination';

  @override
  String destinationDeleted(String name) {
    return '$name deleted successfully';
  }

  @override
  String get theDestination => 'the destination';

  @override
  String get failedToDeleteDestination => 'Failed to delete destination';

  @override
  String get failedToAddDestination => 'Failed to add destination';

  @override
  String destinationAdded(String name) {
    return '$name added successfully';
  }

  @override
  String get planUpdatedSuccessfully => 'Plan updated successfully';

  @override
  String get planDeletedSuccessfully => 'Plan deleted successfully';

  @override
  String maxDestinationsReached(int max) {
    return 'You have reached the maximum number of destinations ($max)';
  }

  @override
  String get editPlan => 'Edit Plan';

  @override
  String get deletePlan => 'Delete Plan';

  @override
  String get deletePlanConfirmation =>
      'Are you sure you want to delete this plan?';

  @override
  String get planCreatedSuccessfully => 'Plan created successfully';

  @override
  String get errorCreatingPlan => 'An error occurred while creating the plan';

  @override
  String get viewDetails => 'View Details';

  @override
  String get searchInPlans => 'Search in plans';

  @override
  String get noSearchResultsFound => 'No search results found';

  @override
  String get tryDifferentKeywords => 'Try different keywords';

  @override
  String get addNewPlanPrompt => 'Add a new plan by clicking the add button';

  @override
  String get searchForDestinations =>
      'Search for destinations, restaurants, cafes...';

  @override
  String get nearbyCafes => 'Nearby Cafes';

  @override
  String get parks => 'Parks';

  @override
  String get shoppingMall => 'Shopping Mall';

  @override
  String get touristAttractions => 'Tourist Attractions';

  @override
  String get smartSearch => 'Smart Search';

  @override
  String get smartSearchDescription =>
      'Describe what you\'re looking for and Sayyr will find it for you';

  @override
  String get loadingPlanDetails => 'Loading plan details...';

  @override
  String cannotAddMoreDestinations(int max) {
    return 'Cannot add more than $max destinations';
  }

  @override
  String get error => 'Error';

  @override
  String get mapServiceTakingTooLong =>
      'Map service is taking too long. Please try again.';

  @override
  String get connectionTimeout =>
      'Connection timeout. Please check your internet connection and try again.';

  @override
  String get errorLoadingMap =>
      'An error occurred while loading the map. Please try again.';

  @override
  String get noDestinationsSpecified => 'No destinations specified';

  @override
  String get calculatingRoute => 'Calculating route...';

  @override
  String get cannotFindRoute =>
      'Cannot find a route between the specified destinations. Please try again.';

  @override
  String get needTwoDestinations =>
      'Please specify at least two destinations to view the route';

  @override
  String destinationNumber(int number) {
    return 'Destination $number';
  }

  @override
  String get planOnMap => 'Plan on Map';

  @override
  String get loadingMap => 'Loading map...';

  @override
  String maxDestinationsReachedInfo(int max) {
    return 'Maximum reached ($max destinations)';
  }

  @override
  String get changeDestination => 'Change Destination';

  @override
  String get deleteDestinationMenu => 'Delete Destination';

  @override
  String get unknown => 'Unknown';

  @override
  String get addressNotAvailable => 'Address not available';

  @override
  String get searchInCollections => 'Search in collections';

  @override
  String get noSearchResults => 'No search results found';

  @override
  String get tryDifferentSearchTerms => 'Try different search terms';

  @override
  String get noDestinationsYet => 'No destinations yet';

  @override
  String get singleDestination => 'One destination';

  @override
  String destinationsCount(int count) {
    return '$count destinations';
  }

  @override
  String get errorRemovingDestination =>
      'An error occurred while removing the destination';

  @override
  String get cannotDeleteDefaultCollection =>
      'Cannot delete the default collection';

  @override
  String collectionDeletedSuccessfully(String name) {
    return '\"$name\" deleted successfully';
  }

  @override
  String get errorDeletingCollection =>
      'An error occurred while deleting the collection';

  @override
  String get collectionWillBeDeletedPermanently =>
      'The collection will be permanently deleted from your collections list.';

  @override
  String get destinationsOrderSavedSuccessfully =>
      'Destinations order saved successfully';

  @override
  String get errorSavingDestinationsOrder =>
      'An error occurred while saving destinations order';

  @override
  String get cannotReorderEmptyList => 'Cannot reorder an empty list';

  @override
  String get dragItemsToReorder =>
      'Drag items to reorder them, then press save';

  @override
  String get cannotEditDefaultCollection =>
      'Cannot edit the default collection';

  @override
  String get newCollection => 'New Collection';

  @override
  String get enterCollectionNameHint => 'Enter a name for the collection';

  @override
  String get chooseIcon => 'Choose Icon';

  @override
  String get chooseColor => 'Choose Color';

  @override
  String get pleaseEnterCollectionName => 'Please enter a collection name';

  @override
  String get collectionCreatedSuccessfully => 'Collection created successfully';

  @override
  String get errorCreatingCollection =>
      'An error occurred while creating the collection';

  @override
  String removedFromCollection(String destinationName, String collectionName) {
    return 'Removed \"$destinationName\" from $collectionName';
  }

  @override
  String get errorRemovingDestinationMessage =>
      'An error occurred while removing the destination';

  @override
  String get cannotDeleteDefaultCollectionMessage =>
      'Cannot delete the default collection';

  @override
  String collectionDeletedMessage(String collectionName) {
    return 'Successfully deleted \"$collectionName\"';
  }

  @override
  String get confirmDelete => 'Confirm Deletion';

  @override
  String confirmDeleteCollection(String collectionName) {
    return 'Are you sure you want to delete the collection \"$collectionName\"?';
  }

  @override
  String get destinationsOrderSavedMessage =>
      'Destinations order saved successfully';

  @override
  String get errorSavingDestinationsOrderMessage =>
      'An error occurred while saving destinations order';

  @override
  String get cannotReorderEmptyListMessage => 'Cannot reorder an empty list';

  @override
  String get dragItemsToReorderMessage =>
      'Drag items to reorder them, then press save';

  @override
  String get errorSavingDestination =>
      'An error occurred while saving the destination';

  @override
  String addedToCollectionSuccess(
      String destinationName, String collectionName) {
    return 'Added \"$destinationName\" to $collectionName';
  }

  @override
  String removedFromCollectionSuccess(
      String destinationName, String collectionName) {
    return 'Removed \"$destinationName\" from $collectionName';
  }

  @override
  String get savedToCollections => 'Saved to collections';

  @override
  String get editCollection => 'Edit Collection';

  @override
  String get cannotEditDefaultCollectionMessage =>
      'Cannot edit the default collection';

  @override
  String get reorder => 'Reorder';

  @override
  String get deleteCollection => 'Delete Collection';

  @override
  String get cannotDeleteDefaultCollectionMenuItem =>
      'Cannot delete the default collection';

  @override
  String get pleaseEnterCollectionNameMessage =>
      'Please enter a collection name';

  @override
  String get collectionUpdatedSuccessfully => 'Collection updated successfully';

  @override
  String get errorUpdatingCollection =>
      'An error occurred while updating the collection';

  @override
  String get exploreDestinations => 'Explore Destinations';

  @override
  String destinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'destinations',
      one: 'destination',
    );
    return '$count $_temp0';
  }

  @override
  String noDestinationsInCollection(String collectionName) {
    return 'No destinations in $collectionName yet';
  }

  @override
  String addDestinationsToCollection(String collectionName) {
    return 'Add destinations to $collectionName to see them here';
  }

  @override
  String get errorDeletingCollectionDetails =>
      'An error occurred while deleting the collection';

  @override
  String passwordResetLinkSent(String email) {
    return 'Password reset link sent to $email';
  }

  @override
  String get accountNotFoundEmail =>
      'Sorry, we couldn\'t find an account associated with this email.';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get forgotPasswordTitle => 'Forgot Password?';

  @override
  String get forgotPasswordInstructions =>
      'Enter your email to receive a password reset link';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get googleAccountAlreadyRegistered =>
      'This Google account email is already registered, please login';

  @override
  String get fillAllFields => 'Please fill in all fields';

  @override
  String get usernameMinLength3 => 'Username must be at least 3 characters';

  @override
  String get usernameMaxLength15 => 'Username must not exceed 15 characters';

  @override
  String get emailTooLong => 'Email is too long (maximum 254 characters)';

  @override
  String get enterValidEmail => 'Please enter a valid email';

  @override
  String get emailLocalPartTooLong =>
      'Email local part is too long (maximum 64 characters)';

  @override
  String get emailDomainTooLong =>
      'Email domain is too long (maximum 255 characters)';

  @override
  String get passwordMinLength8 => 'Password must be at least 8 characters';

  @override
  String get passwordInvalidCharacters =>
      'Password must contain only English letters, numbers, and symbols';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get emailAlreadyInUse => 'Email is already in use';

  @override
  String get pleaseEnterEmail => 'Please enter email';

  @override
  String get emailFormatInvalid => 'Email format is invalid';

  @override
  String passwordStrength(String strength) {
    return 'Password strength: $strength';
  }

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthMedium => 'Medium';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String get passwordRequirements =>
      'Must contain at least 8 characters with English letters';

  @override
  String get usernameAllowedCharacters =>
      'Only English letters, numbers, and symbols - _ are allowed';

  @override
  String get createAccountButton => 'Create Account';

  @override
  String get switchingToEnglish => 'Switching to English...';

  @override
  String get switchingToArabic => 'Switching to Arabic...';

  @override
  String get languageChangeError => 'Error changing language';

  @override
  String get invalidCredentials =>
      'Invalid login credentials, please check and try again';

  @override
  String get emailAlreadyRegistered =>
      'Email is already registered, please login or use another email';

  @override
  String get invalidEmailAddress =>
      'Invalid email address, please enter a valid email';

  @override
  String get weakPassword =>
      'Password is too weak, it must be at least 6 characters';

  @override
  String get accountDisabled =>
      'Account has been disabled, please contact support';

  @override
  String get tooManyAttempts => 'Too many attempts, please try again later';

  @override
  String get unexpectedError =>
      'An unexpected error occurred, please try again';

  @override
  String get pleaseEnterAllData => 'Please enter all required data';

  @override
  String get invalidLoginCredentials => 'Invalid login credentials';

  @override
  String get invalidCredentialsData => 'Invalid credentials data';

  @override
  String get verificationError => 'An error occurred during data verification';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get operationNotAllowed => 'Operation not allowed';

  @override
  String get unknownError => 'Unknown error occurred';

  @override
  String get accountCreationFailed =>
      'Account creation failed, please try again';

  @override
  String get googleSignInError =>
      'An unexpected error occurred while signing in with Google';

  @override
  String get googleAccountNotRegistered =>
      'Google account is not registered in the app, please create a new account first';

  @override
  String get passwordMinLength6 => 'Password must be at least 6 characters';
}
