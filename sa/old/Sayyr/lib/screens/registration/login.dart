import 'package:flutter/material.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'forgot_password.dart';
import '../../app/router.dart';
import '../../widgets/input_field.dart';
import '../../widgets/button.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/loading_overlay.dart';
import '../../utils/logger.dart';
import '../../widgets/logo.dart'; // Import the logo widget
import '../../widgets/secondary_app_bar.dart'; // Add this import

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  LoginPageState createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final TextEditingController identifierController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  bool _identifierError = false;
  bool _passwordError = false;
  bool _allFieldsHaveInput = false; // Track if all fields have input

  // Check if all fields have at least one character
  void _checkAllFieldsHaveInput() {
    final hasAllInputs = identifierController.text.isNotEmpty &&
        passwordController.text.isNotEmpty;

    // Force UI update to ensure the button state is refreshed
    setState(() {
      _allFieldsHaveInput = hasAllInputs;
      logger.d(
          "Login fields have input: $hasAllInputs"); // Replaced print with logger.d
    });
  }

  @override
  void initState() {
    super.initState();
    // Remove lowercase conversion but keep sanitization
    identifierController.addListener(_sanitizeIdentifierInput);

    // Add listeners for checking if all fields have input
    identifierController.addListener(_checkAllFieldsHaveInput);
    passwordController.addListener(_checkAllFieldsHaveInput);
    passwordController.addListener(_sanitizePasswordInput);

    // Check initial values
    _checkAllFieldsHaveInput();

    // Ensure the field check runs after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAllFieldsHaveInput();
    });
  }

  @override
  void dispose() {
    // Remove listeners when disposing
    identifierController.removeListener(_sanitizeIdentifierInput);
    identifierController.removeListener(_checkAllFieldsHaveInput);
    passwordController.removeListener(_checkAllFieldsHaveInput);
    passwordController.removeListener(_sanitizePasswordInput);

    identifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Replace _convertIdentifierToLowercase with this function that only sanitizes without lowercase conversion
  void _sanitizeIdentifierInput() {
    final text = identifierController.text;
    // Only allow letters, numbers, hyphens, @ and . (for email), remove spaces
    final sanitizedText =
        text.replaceAll(RegExp(r'[^\w@\.-]'), '').replaceAll(' ', '');

    // If the text was changed, update while preserving cursor
    if (text != sanitizedText) {
      final selection = identifierController.selection;
      final offset = selection.baseOffset;

      // Count removed characters before cursor to adjust position
      int removedBefore = 0;
      for (int i = 0; i < offset && i < text.length; i++) {
        if (!RegExp(r'[\w@\.-]').hasMatch(text[i])) removedBefore++;
      }

      identifierController.text = sanitizedText;

      // Restore cursor position, adjusted for removed characters
      if (offset - removedBefore <= sanitizedText.length) {
        identifierController.selection = TextSelection.fromPosition(
            TextPosition(offset: offset - removedBefore));
      }
    }
  }

  // Add this method to sanitize password input
  void _sanitizePasswordInput() {
    final text = passwordController.text;
    final sanitizedText =
        text.replaceAll(RegExp(r'[^a-zA-Z0-9!@#$%^&*(),.?":{}|<>_-]'), '');

    if (text != sanitizedText) {
      final selection = passwordController.selection;
      final offset = selection.baseOffset;

      int removedBefore = 0;
      for (int i = 0; i < offset && i < text.length; i++) {
        if (!RegExp(r'[a-zA-Z0-9!@#$%^&*(),.?":{}|<>_-]').hasMatch(text[i])) {
          removedBefore++;
        }
      }

      passwordController.text = sanitizedText;

      if (offset - removedBefore <= sanitizedText.length) {
        passwordController.selection = TextSelection.fromPosition(
            TextPosition(offset: offset - removedBefore));
      }
    }
  }

  // Remove BuildContext parameter as we'll use the one from state
  void _handleSignIn() async {
    if (_isLoading) return;

    final l10n = AppLocalizations.of(context)!;
    
    setState(() {
      _identifierError = identifierController.text.isEmpty;
      _passwordError = passwordController.text.isEmpty;
      _errorMessage = null;

      if (_identifierError || _passwordError) {
        _errorMessage = l10n.pleaseEnterAllData;
        return;
      }

      _isLoading = true;
    });

    // Convert to lowercase only when submitting to the database
    final (user, error) = await _authService.signInWithEmail(
      identifierController.text.toLowerCase(),
      passwordController.text,
    );

    // Check if widget is still mounted before updating state
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });

    if (user != null) {
      // Ensure the user data is refreshed before navigating to AppRouter
      await _userService.refreshUserData();

      // Check again if still mounted after second async operation
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => AppRouter()),
      );
    }
  }

  // Method to handle Google Sign In
  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final (googleUser, error) =
        await _authService.signInWithGoogle(isSignUp: false);

    // Check if widget is still mounted before updating state
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });

    if (googleUser != null) {
      // Check if the Google account exists in Firebase
      final (user, signInError) =
          await _authService.signInWithGoogleAccount(googleUser);

      if (!mounted) return;

      setState(() {
        _errorMessage = signInError;
      });

      if (user != null) {
        // Navigate to AppRouter on successful sign-in
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => AppRouter()),
        );
      } else {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _errorMessage = signInError ?? l10n.googleAccountNotRegistered;
        });
        logger.d('Google account does not exist, setting error message: $_errorMessage');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Debug using logger instead of print
    logger.d("Login building with _allFieldsHaveInput: $_allFieldsHaveInput");
    
    final l10n = AppLocalizations.of(context)!;

    return LoadingOverlay(
      isLoading: _isLoading,
      message: l10n.verifying,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              SecondaryAppBar(
              ),
            ];
          },
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Remove IconButton back arrow since it's now in the app bar
                    // SizedBox instead to maintain spacing
                    SizedBox(height: 16),
                    Center(
                      child: AppLogo(size: 100.0), // Adjust the logo size
                    ),
                    SizedBox(height: 32),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            l10n.login,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32),
                    CustomInputField(
                      label: l10n.username,
                      controller: identifierController,
                      prefixIcon: Icons.person_outline,
                      hasError: _identifierError,
                    ),
                    CustomInputField(
                      label: l10n.password,
                      controller: passwordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      hasError: _passwordError,
                    ),
                    SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ForgotPasswordScreen()),
                          );
                        },
                        child: Text(l10n.forgotPassword),
                      ),
                    ),
                    if (_errorMessage != null)
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red),
                      ),
                    SizedBox(height: 8),
                    CustomButton(
                      text: l10n.login,
                      onPressed: (_allFieldsHaveInput && !_isLoading)
                          ? _handleSignIn
                          : null,
                      isGrayedOut:
                          !_allFieldsHaveInput, // Gray out when not all fields have input
                    ),

                    // Divider with "or" text
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Theme.of(context).dividerColor,
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              l10n.orContinueWith,
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(179),
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: Theme.of(context).dividerColor,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Standard Google Sign-In Button with rounded design
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _handleGoogleSignIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                24), // Increased radius for rounded appearance
                            side: BorderSide(color: Theme.of(context).dividerColor),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        child: Stack(
                          children: [
                            Align(
                              alignment: Alignment.center,
                              child: Text(
                                l10n.continueWithGoogle,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Directionality.of(context) == TextDirection.rtl
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: Padding(
                                padding: Directionality.of(context) == TextDirection.rtl
                                    ? const EdgeInsets.only(left: 16.0)
                                    : const EdgeInsets.only(right: 16.0),
                                child: SizedBox(
                                  height: 24.0,
                                  width: 24.0,
                                  child: Image.asset(
                                    'assets/g-logo.png',
                                    errorBuilder: (context, error, stackTrace) =>
                                        Icon(
                                      Icons.login,
                                      size: 18.0,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ),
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
        ),
      ),
    );
  }
}
