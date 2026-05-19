import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_interests.dart';
import 'user_service.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final UserService _userService = UserService();
  final _logger = Logger('AuthService');

  // Initialize auth service with persistence
  Future<void> initAuth() async {
    try {
      // Set persistence to LOCAL to maintain authentication between sessions
      await _auth.setPersistence(Persistence.LOCAL);
      _logger.info('Firebase Auth persistence set to LOCAL');
    } catch (e) {
      _logger.warning('Failed to set auth persistence: $e');
      // Continue execution as Firebase uses LOCAL persistence by default on mobile
    }
  }

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;
  
  // Check if user is logged in
  bool get isLoggedIn => currentUser != null;

  // Check if user has completed profile with interests
  Future<bool> hasCompletedProfile() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      // Check if user has interests instead of profileCompleted flag
      return doc.data()?.containsKey('interests') == true && doc.data()?['interests'] != null;
    } catch (e) {
      _logger.warning('Error checking profile completion', e);
      return false;
    }
  }

  String getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'بيانات تسجيل الدخول غير صحيحة، يرجى التحقق والمحاولة مرة أخرى';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مسجل بالفعل، يرجى تسجيل الدخول أو استخدام بريد آخر';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح، يرجى إدخال بريد صحيح';
      case 'weak-password':
        return 'كلمة المرور ضعيفة، يجب أن تحتوي على ٦ أحرف على الأقل';
      case 'user-disabled':
        return 'تم تعطيل الحساب، يرجى التواصل مع الدعم';
      case 'too-many-requests':
        return 'عدد محاولات كثيرة، يرجى المحاولة لاحقاً';
      default:
        _logger.warning('Unhandled error code: $errorCode');
        return 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى';
    }
  }

  Future<String?> getEmailFromUsername(String username) async {
    try {
      String lowercaseUsername = username.toLowerCase();
      
      // Query for case-insensitive match
      QuerySnapshot querySnapshot = await _firestore
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: lowercaseUsername)
          .where('username', isLessThanOrEqualTo: '$lowercaseUsername\uf8ff')
          .get();

      // Check each document for case-insensitive match
      for (var doc in querySnapshot.docs) {
        if (doc['username'].toString().toLowerCase() == lowercaseUsername) {
          return doc['email'];
        }
      }
      
      // No matching username found
      _logger.info('No user found with username: $username');
      return null;
    } catch (e) {
      _logger.warning('Error fetching email from username: $e');
      return null;
    }
  }

  Future<bool> validateCredentials({
    required String email,
    required String password,
    String? username,
  }) async {
    if (email.isEmpty || password.isEmpty) return false;
    if (username != null && username.length < 3) return false;
    
    bool isEmailValid = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
    bool isPasswordValid = password.length >= 6;
    
    return isEmailValid && isPasswordValid;
  }

  Future<(User?, String?)> signInWithEmail(
      String identifier, String password) async {
    try {
      // Remove the cache clearing code as we want to maintain persistence
      // await _userService.clearAllUserCache();
      
      if (identifier.isEmpty || password.isEmpty) {
        return (null, 'يرجى إدخال جميع البيانات المطلوبة');
      }

      String email;
      if (identifier.contains('@')) {
        // Always convert email to lowercase when checking
        email = identifier.toLowerCase();
      } else {
        // Convert username to lowercase for database lookup
        String? foundEmail = await getEmailFromUsername(identifier.toLowerCase());
        if (foundEmail == null) {
          return (null, 'بيانات تسجيل الدخول غير صحيحة');
        }
        email = foundEmail;
      }

      final isValid = await validateCredentials(email: email, password: password);
      if (!isValid) {
        return (null, 'بيانات تسجيل الدخول غير صالحة');
      }

      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Refresh user data from Firestore after successful login
      if (result.user != null) {
        await _userService.refreshUserData();
        _logger.info('User data refreshed after login: ${result.user!.uid}');
      }
      
      return (result.user, null);
    } on FirebaseAuthException catch (e) {
      _logger.warning('Sign in error: ${e.code}', e);
      return (null, getErrorMessage(e.code));
    }
  }

  // Check if username exists
  Future<bool> isUsernameExists(String username) async {
    try {
      String lowercaseUsername = username.toLowerCase();
      _logger.info('Checking if username exists: $lowercaseUsername');
      
      // Fetch users and compare lowercase names
      QuerySnapshot result = await _firestore
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: lowercaseUsername)
          .where('username', isLessThanOrEqualTo: '$lowercaseUsername\uf8ff')
          .get();

      _logger.info('Found ${result.docs.length} potential username matches');
      
      // Check each document for case-insensitive match
      for (var doc in result.docs) {
        String docUsername = doc['username'].toString().toLowerCase();
        _logger.info('Comparing with document username: $docUsername');
        
        if (docUsername == lowercaseUsername) {
          _logger.info('Username match found: $lowercaseUsername');
          return true;
        }
      }
      
      _logger.info('Username is available: $lowercaseUsername');
      return false;
    } catch (e) {
      _logger.warning('Error checking username: $e');
      return false;
    }
  }

  // Validate signup data without creating user
  Future<String?> validateSignupData(
    String email, 
    String password, 
    String username
  ) async {
    // Basic validation
    if (username.length < 3) {
      return 'يجب أن يحتوي اسم المستخدم على ٣ أحرف على الأقل';
    }
    
    // Update regex to include uppercase letters in email validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$', caseSensitive: false).hasMatch(email)) {
      return 'يرجى إدخال بريد إلكتروني صحيح';
    }
    
    if (password.length < 6) {
      return 'كلمة المرور يجب أن تحتوي على ٦ أحرف على الأقل';
    }

    try {
      // Convert username to lowercase for checking
      String lowercaseUsername = username.toLowerCase();

      // Check for case-insensitive username match
      QuerySnapshot result = await _firestore
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: lowercaseUsername)
          .where('username', isLessThanOrEqualTo: '$lowercaseUsername\uf8ff')
          .get();

      // Check each document for case-insensitive match
      for (var doc in result.docs) {
        if (doc['username'].toString().toLowerCase() == lowercaseUsername) {
          return 'اسم المستخدم موجود بالفعل';
        }
      }

      // All checks passed
      return null;
    } catch (e) {
      if (e is FirebaseAuthException) {
        return _getErrorMessage(e.code);
      }
      _logger.warning('Validation error: $e');
      return 'حدث خطأ أثناء التحقق من البيانات';
    }
  }
  
  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح';
      case 'operation-not-allowed':
        return 'عملية غير مسموح بها';
      case 'weak-password':
        return 'كلمة المرور ضعيفة';
      default:
        return 'حدث خطأ غير معروف';
    }
  }

  // Complete signup with interests
  Future<(User?, String?)> completeSignup({
    required String email,
    required String password,
    required String username,
    required UserInterests interests,
    GoogleSignInAccount? googleUser, // Change type to GoogleSignInAccount
  }) async {
    try {
      UserCredential result;
      String finalUsername = username.toLowerCase(); // Ensure lowercase storage
      String? displayName;
      
      if (googleUser != null) {
        // For Google users, generate username from email if not provided
        if (username.isEmpty) {
          finalUsername = await generateUsernameFromEmail(googleUser.email);
        }
        
        // Get display name from Google account
        displayName = googleUser.displayName;
        
        // Sign in with Google credential
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        result = await _auth.signInWithCredential(credential);
      } else {
        // Create the user in Firebase Auth - always use lowercase email
        result = await _auth.createUserWithEmailAndPassword(
          email: email.toLowerCase(),
          password: password,
        );
      }
      
      if (result.user != null) {
        // Create user document with interests - ensure lowercase for email and username
        Map<String, dynamic> userData = {
          'username': finalUsername,
          'email': email.toLowerCase(),
          'createdAt': FieldValue.serverTimestamp(),
          'interests': interests.toMap(),
        };
        
        // Add display name if available from Google account
        if (displayName != null && displayName.isNotEmpty) {
          userData['name'] = displayName;
        }
        
        await _firestore.collection('users').doc(result.user!.uid).set(userData);
        
        // Also add a separate interests document linked to user for faster queries
        await _firestore.collection('interests').doc(result.user!.uid).set({
          'userId': result.user!.uid,
          'interestData': interests.toMap(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        return (result.user, null);
      } else {
        return (null, 'فشل إنشاء الحساب، يرجى المحاولة مرة أخرى');
      }
    } on FirebaseAuthException catch (e) {
      _logger.warning('Complete signup error: ${e.code}', e);
      return (null, getErrorMessage(e.code));
    } catch (e) {
      _logger.severe('Complete signup unexpected error: $e');
      return (null, 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى');
    }
  }

  // This method is for existing users updating interests
  Future<bool> saveUserInterests(UserInterests interests) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      // Update interests in user document (removed profileCompleted field)
      await _firestore.collection('users').doc(user.uid).update({
        'interests': interests.toMap(),
        'interestsUpdatedAt': FieldValue.serverTimestamp(),
      });
      
      // Update or create separate interests document 
      await _firestore.collection('interests').doc(user.uid).set({
        'userId': user.uid,
        'interestData': interests.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      _logger.info('User interests updated successfully');
      return true;
    } catch (e) {
      _logger.warning('Error saving user interests: $e');
      return false;
    }
  }

  // Fetch user interests
  Future<UserInterests?> getUserInterests(String? userId) async {
    try {
      final uid = userId ?? _auth.currentUser?.uid;
      if (uid == null) return null;
      
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists || !doc.data()!.containsKey('interests')) {
        return null;
      }
      
      return UserInterests.fromMap(doc.data()!['interests']);
    } catch (e) {
      _logger.warning('Error fetching user interests: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      // Clear user cache before signing out
      await _userService.clearCache();
      
      // Clear address caches specifically
      await _clearLocationCaches();
      
      await _auth.signOut();
      _logger.info('User signed out and cache cleared');
    } catch (e) {
      _logger.warning('Error during sign out: $e');
      // Still attempt to sign out even if clearing cache fails
      await _auth.signOut();
    }
  }
  
  // Add a method to clear location caches
  Future<void> _clearLocationCaches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = _auth.currentUser?.uid;
      if (userId != null) {
        // Get all keys and filter those related to locations for this user
        final allKeys = prefs.getKeys();
        final keysToRemove = allKeys.where((key) => 
            key.contains(userId) && 
            (key.contains('location_cache') || 
             key.contains('restaurants_cache') || 
             key.contains('coffee_shops_cache'))
        ).toList();
        
        // Remove all matching keys
        for (final key in keysToRemove) {
          await prefs.remove(key);
        }
        
        _logger.info('Cleared location caches for user: $userId');
      }
    } catch (e) {
      _logger.warning('Error clearing location caches: $e');
    }
  }

  // Check if email exists (secure way that doesn't expose user data)
  Future<bool> isEmailExists(String email) async {
    try {
      // Query for users with this email - always use lowercase for comparison
      QuerySnapshot result = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();
      
      return result.docs.isNotEmpty;
    } catch (e) {
      _logger.warning('Error checking email existence: $e');
      // Return false on error to avoid blocking signup flow
      return false;
    }
  }

  // Google Sign In Method
  Future<(GoogleSignInAccount?, String?)> signInWithGoogle({bool isSignUp = false}) async {
    try {
      // Initialize GoogleSignIn with specific scopes
      final GoogleSignIn googleSignIn = GoogleSignIn(
        // Specify scopes if needed
        scopes: [
          'email',
          'profile',
        ],
      );
      
      // Sign out first to make sure we get the account selection dialog
      await googleSignIn.signOut();
      
      // Begin interactive sign-in process
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      // User canceled the sign-in flow
      if (googleUser == null) {
        _logger.warning('Google Sign In: User canceled the sign-in process');
        return (null, null);
      }

      _logger.info('Google Sign In successful for: ${googleUser.email}');

      // Return the Google user without creating the Firebase user document
      return (googleUser, null);
    } catch (e) {
      _logger.severe('Google sign-in unexpected error: $e');
      return (null, 'حدث خطأ غير متوقع أثناء تسجيل الدخول بحساب جوجل');
    }
  }

  // Check if Google account exists using their email
  Future<bool> isGoogleAccountExists(GoogleSignInAccount googleUser) async {
    return await isEmailExists(googleUser.email);
  }

  // Generate username from email
  Future<String> generateUsernameFromEmail(String email) async {
    // Extract the part before @ in the email
    String baseUsername = email.split('@')[0].toLowerCase();
    
    // Remove any special characters and spaces
    baseUsername = baseUsername.replaceAll(RegExp(r'[^\w]'), '');
    
    // Check if the username already exists
    bool exists = await isUsernameExists(baseUsername);
    
    // If username doesn't exist, return it
    if (!exists) {
      return baseUsername;
    }
    
    // If username exists, add timestamp to make it unique
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    String newUsername = '$baseUsername$timestamp';
    
    // Ensure the username is not too long (max 15 characters)
    if (newUsername.length > 15) {
      newUsername = newUsername.substring(0, 15);
    }
    
    return newUsername;
  }

  Future<(User?, String?)> signInWithGoogleAccount(GoogleSignInAccount googleUser) async {
    try {
      // Check if the Google account exists in Firebase
      bool exists = await isGoogleAccountExists(googleUser);
      if (!exists) {
        _logger.warning('Google account not found in Firebase: ${googleUser.email}');
        return (null, 'حساب جوجل غير مسجل في التطبيق، يرجى إنشاء حساب جديد أولاً');
      }

      _logger.info('Authenticating with Google credentials: ${googleUser.email}');
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Log authentication details (without sensitive info)
      _logger.info('Got Google auth tokens - idToken: ${googleAuth.idToken != null}, accessToken: ${googleAuth.accessToken != null}');
      
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      _logger.info('Firebase auth successful with Google credentials: ${result.user?.uid}');

      // Refresh user data from Firestore after successful login
      if (result.user != null) {
        await _userService.refreshUserData();
        _logger.info('User data refreshed after Google login: ${result.user!.uid}');
      }

      return (result.user, null);
    } on FirebaseAuthException catch (e) {
      _logger.warning('Google sign in error: ${e.code}', e);
      return (null, getErrorMessage(e.code));
    } catch (e) {
      _logger.severe('Google sign in unexpected error: $e');
      return (null, 'حدث خطأ غير متوقع أثناء تسجيل الدخول بحساب جوجل');
    }
  }
}
