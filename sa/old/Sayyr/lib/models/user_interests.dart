class UserInterests {
  final String cuisine;
  final String outdoorActivity;
  final String favoriteTeam;
  final String culturalAttraction;
  // Additional fields can be added here as needed

  UserInterests({
    required this.cuisine,
    required this.outdoorActivity,
    required this.favoriteTeam,
    required this.culturalAttraction,
  });

  Map<String, dynamic> toMap() {
    return {
      'cuisine': cuisine,
      'outdoorActivity': outdoorActivity,
      'favoriteTeam': favoriteTeam,
      'culturalAttraction': culturalAttraction,
    };
  }

  // Creates a copy of UserInterests with specified fields updated
  UserInterests copyWith({
    String? cuisine,
    String? outdoorActivity,
    String? favoriteTeam,
    String? culturalAttraction,
  }) {
    return UserInterests(
      cuisine: cuisine ?? this.cuisine,
      outdoorActivity: outdoorActivity ?? this.outdoorActivity,
      favoriteTeam: favoriteTeam ?? this.favoriteTeam,
      culturalAttraction: culturalAttraction ?? this.culturalAttraction,
    );
  }

  factory UserInterests.fromMap(Map<String, dynamic> map) {
    return UserInterests(
      cuisine: map['cuisine'] ?? '',
      outdoorActivity: map['outdoorActivity'] ?? '',
      favoriteTeam: map['favoriteTeam'] ?? '',
      culturalAttraction: map['culturalAttraction'] ?? '',
    );
  }
  
  // Create an empty interests object
  factory UserInterests.empty() {
    return UserInterests(
      cuisine: '',
      outdoorActivity: '',
      favoriteTeam: '',
      culturalAttraction: '',
    );
  }
  
  // Check if all required interests are selected
  bool get isComplete {
    return cuisine.isNotEmpty && 
           outdoorActivity.isNotEmpty && 
           favoriteTeam.isNotEmpty && 
           culturalAttraction.isNotEmpty;
  }
}
