import 'package:flutter/material.dart';
import 'dart:async';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/widgets/button.dart';
import 'package:sayyr/widgets/input_field.dart'; // Changed from input_field.dart
import 'package:sayyr/utils/logger.dart';
import '../../services/auth_service.dart';
import '../../widgets/loading_overlay.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sayyr/screens/registration/interests_selection.dart'; // Add this import
import '../../widgets/secondary_app_bar.dart'; // Add this import

class SignUpPage extends StatefulWidget {
  final String? initialEmail;
  final String? initialPassword;
  final String? initialName;

  const SignUpPage({
    super.key, 
    this.initialEmail,
    this.initialPassword,
    this.initialName,
  });

  @override
  SignUpPageState createState() => SignUpPageState();
}

class SignUpPageState extends State<SignUpPage> {
  final AuthService _authService = AuthService();
  
  // Initialize controllers immediately rather than using late
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  String? _errorMessage;
  bool _nameError = false;
  bool _emailError = false;
  bool _passwordError = false;
  bool _confirmPasswordError = false;
  bool _allFieldsHaveInput = false; // Track if all fields have input

  // Add debounce timers for API calls
  Timer? _usernameDebounce;
  
  // Add validation state variables
  bool _isCheckingUsername = false;
  bool _usernameExists = false;

  // Add password strength indicator
  String _passwordStrength = '';
  Color _passwordStrengthColor = Colors.grey;

  // Check if all fields have at least one character
  void _checkAllFieldsHaveInput() {
    final hasAllInputs = 
        _nameController.text.isNotEmpty && 
        _emailController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty && 
        confirmPasswordController.text.isNotEmpty;
        
    // Force UI update by always calling setState to ensure the button state is refreshed
    setState(() {
      _allFieldsHaveInput = hasAllInputs;
      logger.d("Fields have input: $hasAllInputs"); // Replaced print with logger.d
      logger.d("Name: ${_nameController.text}, Email: ${_emailController.text}, Pass: ${_passwordController.text.isNotEmpty}, Confirm: ${confirmPasswordController.text.isNotEmpty}");
    });
  }

  @override
  void initState() {
    super.initState();
    // Set the values from widget properties if they exist
    if (widget.initialName != null) _nameController.text = widget.initialName!;
    if (widget.initialEmail != null) _emailController.text = widget.initialEmail!;
    if (widget.initialPassword != null) _passwordController.text = widget.initialPassword!;
    
    // Replace lowercase conversion with sanitization only
    _nameController.addListener(_sanitizeUsername);
    _nameController.addListener(_onUsernameChanged); // ADDED: Make sure username validation is attached
    _emailController.addListener(_sanitizeEmail);
    
    // Add listeners for checking if all fields have input
    _nameController.addListener(_checkAllFieldsHaveInput);
    _emailController.addListener(_checkAllFieldsHaveInput);
    _passwordController.addListener(_checkAllFieldsHaveInput);
    confirmPasswordController.addListener(_checkAllFieldsHaveInput);
    
    // Add password strength checker
    _passwordController.addListener(_checkPasswordStrength);

    // Add password sanitization
    _passwordController.addListener(_sanitizePasswordInput);
    confirmPasswordController.addListener(_sanitizeConfirmPasswordInput);

    // Check initial values
    _checkAllFieldsHaveInput();
    
    // Ensure the field check runs after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAllFieldsHaveInput();
      
      // If username has initial value, check availability
      if (widget.initialName != null && widget.initialName!.isNotEmpty) {
        _onUsernameChanged();
      }
    });
    
    // If we have initial values, make sure validators pass
    if (widget.initialEmail != null || widget.initialPassword != null || widget.initialName != null) {
      // Trigger validation if needed
      setState(() {
        // Your validation logic may be different
      });
    }
  }

  // Handle username changes - sanitize without lowercase conversion
  void _onUsernameChanged() {
    _sanitizeUsername(); // First sanitize the username
    
    final username = _nameController.text;
    
    // Clear previous timer if exists
    if (_usernameDebounce?.isActive ?? false) {
      _usernameDebounce!.cancel();
    }
    
    // Skip validation if empty
    if (username.isEmpty) {
      setState(() {
        _isCheckingUsername = false;
        _usernameExists = false;
        _nameError = false;
      });
      return;
    }
    
    // Skip validation if too short but show format error
    if (username.length < 3) {
      setState(() {
        _isCheckingUsername = false;
        _usernameExists = false;
        _nameError = true;
      });
      return;
    }
    
    // Check if username is too long
    if (username.length > 15) {
      setState(() {
        _isCheckingUsername = false;
        _usernameExists = false;
        _nameError = true;
      });
      return;
    }
    
    // Set checking state
    setState(() {
      _isCheckingUsername = true;
      _nameError = false;
      // Clear any previous validation message while checking
      if (_errorMessage?.contains('اسم المستخدم') ?? false) {
        _errorMessage = null;
      }
    });
    
    // Set a new timer for debounce with slightly longer timeout for better UX
    _usernameDebounce = Timer(Duration(milliseconds: 800), () async {
      // Check username existence - convert to lowercase for the check
      logger.d("Checking username availability for: $username");
      bool exists = await _authService.isUsernameExists(username.toLowerCase());
      logger.d("Username '$username' exists: $exists");
      
      if (mounted) {
        setState(() {
          _isCheckingUsername = false;
          _usernameExists = exists;
          _nameError = exists;
          
          // Don't set the global error message anymore - it will be shown under the field
          // Only clear it if it was previously set
          if (_errorMessage == 'اسم المستخدم موجود بالفعل') {
            _errorMessage = null;
          }
        });
      }
    });
  }

  // Sanitize username without lowercase conversion
  void _sanitizeUsername() {
    final text = _nameController.text;
    // Only allow letters, numbers, hyphens, and underscores - remove other characters
    final sanitizedText = text.replaceAll(RegExp(r'[^\w-]'), '');
    
    // If the text was changed, update while preserving cursor
    if (text != sanitizedText) {
      final selection = _nameController.selection;
      final offset = selection.baseOffset;
      
      // Count removed characters before cursor to adjust position
      int removedBefore = 0;
      for (int i = 0; i < offset && i < text.length; i++) {
        if (!RegExp(r'[\w-]').hasMatch(text[i])) removedBefore++;
      }
      
      _nameController.text = sanitizedText;
      
      // Restore cursor position, adjusted for removed characters
      if (offset - removedBefore <= sanitizedText.length) {
        _nameController.selection = TextSelection.fromPosition(
          TextPosition(offset: offset - removedBefore)
        );
      }
    }
  }

  // Sanitize email without lowercase conversion
  void _sanitizeEmail() {
    final text = _emailController.text;
    // Only allow letters, numbers, hyphens, @ and . (for email), remove spaces
    final sanitizedText = text.replaceAll(RegExp(r'[^\w@\.-]'), '');
    
    // If the text was changed, update while preserving cursor
    if (text != sanitizedText) {
      final selection = _emailController.selection;
      final offset = selection.baseOffset;
      
      // Count removed characters before cursor to adjust position
      int removedBefore = 0;
      for (int i = 0; i < offset && i < text.length; i++) {
        if (!RegExp(r'[\w@\.-]').hasMatch(text[i])) removedBefore++;
      }
      
      _emailController.text = sanitizedText;
      
      // Restore cursor position, adjusted for removed characters
      if (offset - removedBefore <= sanitizedText.length) {
        _emailController.selection = TextSelection.fromPosition(
          TextPosition(offset: offset - removedBefore)
        );
      }
    }
  }

  // Add method to check password strength
  void _checkPasswordStrength() {
    final password = _passwordController.text;
    final l10n = AppLocalizations.of(context)!;
    
    if (password.isEmpty) {
      setState(() {
        _passwordStrength = '';
        _passwordStrengthColor = Colors.grey;
      });
      return;
    }
    
    // Check password strength
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasDigits = password.contains(RegExp(r'[0-9]'));
    bool hasSpecialCharacters = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    bool hasMinLength = password.length >= 8;
    
    int strength = 0;
    if (hasUppercase) strength++;
    if (hasLowercase) strength++;
    if (hasDigits) strength++;
    if (hasSpecialCharacters) strength++;
    if (hasMinLength) strength++;
    
    setState(() {
      if (strength <= 2) {
        _passwordStrength = l10n.passwordStrengthWeak;
        _passwordStrengthColor = Colors.red;
      } else if (strength <= 4) {
        _passwordStrength = l10n.passwordStrengthMedium;
        _passwordStrengthColor = Colors.orange;
      } else {
        _passwordStrength = l10n.passwordStrengthStrong;
        _passwordStrengthColor = Colors.green;
      }
    });
  }

  // Add this method to sanitize password input
  void _sanitizePasswordInput() {
    final text = _passwordController.text;
    final sanitizedText = text.replaceAll(RegExp(r'[^a-zA-Z0-9!@#$%^&*(),.?":{}|<>_-]'), '');
    
    if (text != sanitizedText) {
      final selection = _passwordController.selection;
      final offset = selection.baseOffset;
      
      int removedBefore = 0;
      for (int i = 0; i < offset && i < text.length; i++) {
        if (!RegExp(r'[a-zA-Z0-9!@#$%^&*(),.?":{}|<>_-]').hasMatch(text[i])) removedBefore++;
      }
      
      _passwordController.text = sanitizedText;
      
      if (offset - removedBefore <= sanitizedText.length) {
        _passwordController.selection = TextSelection.fromPosition(
          TextPosition(offset: offset - removedBefore)
        );
      }
    }
  }

  void _sanitizeConfirmPasswordInput() {
    final text = confirmPasswordController.text;
    final sanitizedText = text.replaceAll(RegExp(r'[^a-zA-Z0-9!@#$%^&*(),.?":{}|<>_-]'), '');
    
    if (text != sanitizedText) {
      final selection = confirmPasswordController.selection;
      final offset = selection.baseOffset;
      
      int removedBefore = 0;
      for (int i = 0; i < offset && i < text.length; i++) {
        if (!RegExp(r'[a-zA-Z0-9!@#$%^&*(),.?":{}|<>_-]').hasMatch(text[i])) removedBefore++;
      }
      
      confirmPasswordController.text = sanitizedText;
      
      if (offset - removedBefore <= sanitizedText.length) {
        confirmPasswordController.selection = TextSelection.fromPosition(
          TextPosition(offset: offset - removedBefore)
        );
      }
    }
  }

  @override
  void dispose() {
    // Cancel debounce timers
    _usernameDebounce?.cancel();
    
    // Remove listeners when disposing
    _nameController.removeListener(_onUsernameChanged);
    _emailController.removeListener(_sanitizeEmail);
    _nameController.removeListener(_checkAllFieldsHaveInput);
    _emailController.removeListener(_checkAllFieldsHaveInput);
    _passwordController.removeListener(_checkAllFieldsHaveInput);
    confirmPasswordController.removeListener(_checkAllFieldsHaveInput);
    _passwordController.removeListener(_checkPasswordStrength);
    _passwordController.removeListener(_sanitizePasswordInput);
    confirmPasswordController.removeListener(_sanitizeConfirmPasswordInput);
    
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Method to handle Google Sign Up
  Future<void> _handleGoogleSignUp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final (googleUser, error) = await _authService.signInWithGoogle(isSignUp: true);

    // Check if widget is still mounted before updating state
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });

    if (googleUser != null) {
      // Check if this Google account already exists
      bool exists = await _authService.isGoogleAccountExists(googleUser);
      
      if (!mounted) return;

      if (exists) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _errorMessage = l10n.googleAccountAlreadyRegistered;
        });
        logger.d('Google account exists, setting error message: $_errorMessage');
        return;
      }
      
      // Navigate to InterestsSelectionPage on successful sign-up
      // Pass empty username - it will be generated from email in the auth service
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => InterestsSelectionPage(
            email: googleUser.email,
            password: '', // Password is not needed for Google Sign-Up
            username: '', // Let auth service generate from email
            googleUser: googleUser, // Pass the Google user object
          )),
        );
      }
    }
  }

  void _validateInputs() {
    final l10n = AppLocalizations.of(context)!;
    
    setState(() {
      // Clear previous error states
      _nameError = false;
      _emailError = false;
      _passwordError = false;
      _confirmPasswordError = false;
      _errorMessage = null;

      // Check for empty fields first
      if (_nameController.text.isEmpty ||
          _emailController.text.isEmpty ||
          _passwordController.text.isEmpty ||
          confirmPasswordController.text.isEmpty) {
        _nameError = _nameController.text.isEmpty;
        _emailError = _emailController.text.isEmpty;
        _passwordError = _passwordController.text.isEmpty;
        _confirmPasswordError = confirmPasswordController.text.isEmpty;
        _errorMessage = l10n.fillAllFields;
        return;
      }

      // Check if username has invalid characters
      if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(_nameController.text)) {
        _nameError = true;
        // Don't set global error message - we'll show it under the field
        return;
      }

      // Check if username exists
      if (_usernameExists) {
        _nameError = true;
        // Don't set global error message - we'll show it under the field
        return;
      }

      // Then check for validation rules
      if (_nameController.text.length < 3) {
        _nameError = true;
        _errorMessage = l10n.usernameMinLength3;
        return;
      }
      
      // Check if username is too long (max 15 characters)
      if (_nameController.text.length > 15) {
        _nameError = true;
        _errorMessage = l10n.usernameMaxLength15;
        return;
      }

      // Email validation - check formats and lengths
      final email = _emailController.text;
      
      // Check total email length (max 254)
      if (email.length > 254) {
        _emailError = true;
        _errorMessage = l10n.emailTooLong;
        return;
      }

      // Check if contains @ for proper email format
      if (!email.contains('@')) {
        _emailError = true;
        _errorMessage = l10n.enterValidEmail;
        return;
      }
      
      // Split email into local and domain parts
      final localPart = email.split('@')[0];
      final domainPart = email.split('@')[1];
      
      // Check local part length (max 64)
      if (localPart.length > 64) {
        _emailError = true;
        _errorMessage = l10n.emailLocalPartTooLong;
        return;
      }
      
      // Check domain part length (max 255)
      if (domainPart.length > 255) {
        _emailError = true;
        _errorMessage = l10n.emailDomainTooLong;
        return;
      }

      // Continue with existing email format validation
      // Update the regex to include uppercase letters [A-Z]
      if (!RegExp(r'^[a-zA-Z0-9_\.-]+@([a-zA-Z0-9-]+\.)+[a-zA-Z0-9-]{2,4}$')
          .hasMatch(_emailController.text)) {
        _emailError = true;
        _errorMessage = l10n.enterValidEmail;
        return;
      }

      // Simplified password validation - less stringent requirements
      final password = _passwordController.text;
      
      // Check minimum length
      if (password.length < 8) {
        _passwordError = true;
        _errorMessage = l10n.passwordMinLength8;
        return;
      }
      
      // Check for Latin characters (previously existing check)
      if (!RegExp(r'^[a-zA-Z0-9!@#$%^&*(),.?":{}|<>_-]+$').hasMatch(password)) {
        _passwordError = true;
        _errorMessage = l10n.passwordInvalidCharacters;
        return;
      }
      
      // Removed strict requirements for numbers, special characters, uppercase, and lowercase
      // These are now only used for the strength indicator

      if (confirmPasswordController.text != _passwordController.text) {
        _confirmPasswordError = true;
        _errorMessage = l10n.passwordsDoNotMatch;
        return;
      }
    });
  }

  void _handleSignUp() async {
    if (_isLoading) return;
    
    final l10n = AppLocalizations.of(context)!;
    
    // IMPROVED: Force username check before validation
    if (_usernameDebounce?.isActive ?? false) {
      _usernameDebounce!.cancel();
      // Check immediately
      bool exists = await _authService.isUsernameExists(_nameController.text.toLowerCase());
      setState(() {
        _usernameExists = exists;
        _nameError = exists;
        if (exists) {
          _errorMessage = l10n.usernameAlreadyExists;
        }
      });
    }
    
    _validateInputs();
    if (_errorMessage != null) return;

    setState(() {
      _isLoading = true;
    });

    // First check if the email already exists - convert to lowercase for the check
    String lowercaseEmail = _emailController.text.toLowerCase();
    bool emailExists = await _authService.isEmailExists(lowercaseEmail);
    
    if (!mounted) return;

    if (emailExists) {
      setState(() {
        _isLoading = false;
        _emailError = true;
        _errorMessage = l10n.emailAlreadyInUse;
      });
      return;
    }

    // If email doesn't exist, proceed with validating username and password only
    // Pass the lowercase email for validation
    final error = await _authService.validateSignupData(
      lowercaseEmail,
      _passwordController.text,
      _nameController.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (error != null) {
        _errorMessage = error;
        // Set appropriate error indicators based on the error
        if (error.contains('البريد الإلكتروني')) {
          _emailError = true;
        } else if (error.contains('كلمة المرور')) {
          _passwordError = true;
        } else if (error.contains('اسم المستخدم')) {
          _nameError = true;
        }
      }
    });

    if (error == null && mounted) {
      // Go to interests selection page with user data - use lowercase email
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => InterestsSelectionPage(
          email: lowercaseEmail, // Now using the lowercase version
          password: _passwordController.text,
          username: _nameController.text,
        )),
      );
    }
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      logger.e('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Debug using logger instead of print
    logger.d("Building with _allFieldsHaveInput: $_allFieldsHaveInput");
    if (_errorMessage != null) {
      logger.d("Current error message: $_errorMessage");
    }
    
    final l10n = AppLocalizations.of(context)!;
    
    return LoadingOverlay(
      isLoading: _isLoading,
      message: l10n.verifying,  // Changed message to reflect validation only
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
                padding: EdgeInsets.only(left: 24.0, right: 24.0, bottom: 24.0, top: 0), // Changed from EdgeInsets.all(24.0)
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 0),
                    Text(
                      l10n.createAccount,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    SizedBox(height: 8),
                    Text(
                      l10n.welcomeSubtitle,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(179),
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 32),
                    CustomInputField(
                      label: l10n.username,
                      controller: _nameController,
                      prefixIcon: Icons.alternate_email,
                      hasError: _nameError || _usernameExists,
                      // Replace the basic suffix icon with AnimatedSwitcher for smooth transitions
                      suffixWidget: AnimatedSwitcher(
                        duration: Duration(milliseconds: 300),
                        child: _isCheckingUsername 
                          ? Container(
                              key: ValueKey('loading'),
                              padding: EdgeInsets.all(8),
                              height: 36,
                              width: 36,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                              )
                            )
                          : _usernameExists 
                            ? Tooltip(
                                message: l10n.usernameAlreadyExists,
                                child: Icon(
                                  Icons.error_outline, 
                                  color: Colors.red,
                                  size: 26,
                                  key: ValueKey('error'),
                                ),
                              )
                            : _nameController.text.length > 15
                              ? Tooltip(
                                  message: l10n.usernameTooLong,
                                  child: Icon(
                                    Icons.error_outline, 
                                    color: Colors.red,
                                    size: 26,
                                    key: ValueKey('too_long'),
                                  ),
                                )
                            : _nameController.text.length >= 3 && !_isCheckingUsername && !_usernameExists
                              ? Tooltip(
                                  message: l10n.usernameAvailable,
                                  child: Icon(
                                    Icons.check_circle_outline, 
                                    color: Colors.green,
                                    size: 26,
                                    key: ValueKey('success'),
                                  ),
                                )
                              : _nameController.text.isNotEmpty && _nameController.text.length < 3
                                ? Tooltip(
                                    message: l10n.usernameMinLength,
                                    child: Icon(
                                      Icons.info_outline, 
                                      color: Colors.orange,
                                      key: ValueKey('warning'),
                                    ),
                                  )
                                : SizedBox(key: ValueKey('empty')),
                      ),
                      helperText: _usernameExists
                        ? l10n.usernameAlreadyExists
                        : _nameController.text.isNotEmpty && !RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(_nameController.text) 
                          ? l10n.usernameAllowedCharacters
                          : _nameController.text.length > 15
                            ? l10n.usernameMaxLength15
                          : _nameController.text.isNotEmpty && _nameController.text.length >= 3 && !_nameError && !_isCheckingUsername && !_usernameExists
                            ? l10n.usernameAvailable
                            : _nameController.text.isNotEmpty && _nameController.text.length < 3
                              ? l10n.usernameMinLength
                              : null,
                      helperTextColor: _usernameExists
                        ? Colors.red
                        : !RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(_nameController.text) && _nameController.text.isNotEmpty
                          ? Colors.red
                          : _nameController.text.length > 15
                            ? Colors.red
                          : _nameController.text.length >= 3 && !_nameError && !_isCheckingUsername 
                            ? Colors.green
                            : Colors.orange,
                      onChanged: (value) {
                        // Clear error state when user starts typing again
                        if (_nameError || _errorMessage != null) {
                          setState(() {
                            _nameError = false;
                            if (_errorMessage?.contains('اسم المستخدم') ?? false) {
                              _errorMessage = null;
                            }
                          });
                        }
                      },
                    ),
                    CustomInputField(
                      label: l10n.email,
                      controller: _emailController,
                      prefixIcon: Icons.email_outlined,
                      hasError: _emailError,
                      helperText: _emailError
                        ? (_emailController.text.isEmpty ? l10n.pleaseEnterEmail : 
                           _emailController.text.length > 254 ? l10n.emailTooLong :
                           !_emailController.text.contains('@') ? l10n.enterValidEmail :
                           _errorMessage != null && _errorMessage!.contains('مستخدم بالفعل') ? l10n.emailAlreadyInUse :
                           l10n.emailFormatInvalid)
                        : null,
                      helperTextColor: _emailError ? Colors.red : null,
                      onChanged: (value) {
                        // Clear error state when user starts typing again
                        if (_emailError) {
                          setState(() {
                            _emailError = false;
                            if (_errorMessage?.contains('البريد الإلكتروني') ?? false) {
                              _errorMessage = null;
                            }
                          });
                        }
                      },
                    ),
                    CustomInputField(
                      label: l10n.password,
                      controller: _passwordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      hasError: _passwordError,
                      helperText: _passwordController.text.isNotEmpty ? l10n.passwordStrength(_passwordStrength) : null,
                      helperTextColor: _passwordStrengthColor,
                      onChanged: (value) {
                        if (_passwordError) {
                          setState(() {
                            _passwordError = false;
                            if (_errorMessage?.contains('كلمة المرور') ?? false) {
                              _errorMessage = null;
                            }
                          });
                        }
                      },
                    ),
                    
                    // Show password requirements as a hint
                    if (_passwordController.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0, right: 12.0, left: 12.0),
                        child: Text(
                          l10n.passwordRequirements,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(179),
                          ),
                        ),
                      ),
                    
                    CustomInputField(
                      label: l10n.confirmPassword,
                      controller: confirmPasswordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      hasError: _confirmPasswordError,
                      onChanged: (value) {
                        if (_confirmPasswordError) {
                          setState(() {
                            _confirmPasswordError = false;
                            if (_errorMessage == l10n.passwordsDoNotMatch) {
                              _errorMessage = null;
                            }
                          });
                        }
                      },
                    ),
                    SizedBox(height: 24),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(153),
                          fontSize: 14,
                          fontFamily: 'Tajawal',
                        ),
                        children: [
                          TextSpan(text: '${l10n.agreeToTerms} '),
                          TextSpan(
                            text: l10n.termsAndConditions,
                            style: TextStyle(
                              color: Colors.amber[600],
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                _launchURL('https://about.sayyr.net/terms');
                              },
                          ),
                          TextSpan(text: ' ${l10n.and} '),
                          TextSpan(
                            text: l10n.privacyPolicy,
                            style: TextStyle(
                              color: Colors.amber[600],
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                _launchURL('https://about.sayyr.net/privacy');
                              },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),
                    if (_errorMessage != null && 
                        ((!_errorMessage!.contains('اسم المستخدم') && 
                          !_errorMessage!.contains('البريد الإلكتروني') && 
                          !_errorMessage!.contains('كلمة المرور')) ||
                         _errorMessage!.contains('جوجل'))) ...[
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red),
                      ),
                      SizedBox(height: 8),
                    ],
                    SizedBox(height: 8),
                    // Updated button to be grayed out when fields are empty
                    CustomButton(
                      text: l10n.next,
                      onPressed: (_allFieldsHaveInput && !_isLoading) ? _handleSignUp : null,
                      isGrayedOut: !_allFieldsHaveInput, // Gray out when not all fields have input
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
                    // Standard Google Sign-Up Button with rounded design
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _handleGoogleSignUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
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
                                    errorBuilder: (context, error, stackTrace) => Icon(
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
