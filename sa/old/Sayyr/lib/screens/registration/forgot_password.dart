import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import '../../widgets/input_field.dart';
import '../../widgets/button.dart';
import '../../widgets/logo.dart';
import '../../utils/logger.dart';
import '../../widgets/secondary_app_bar.dart'; // Add this import

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isEmailValid = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateEmail);
  }

  @override
  void dispose() {
    _emailController.removeListener(_validateEmail);
    _emailController.dispose();
    super.dispose();
  }

  void _validateEmail() {
    setState(() {
      final email = _emailController.text;
      _isEmailValid =
          email.isNotEmpty && email.contains('@') && email.contains('.');
    });
  }

  void _sendResetEmail() async {
    if (!_isEmailValid) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final email = _emailController.text.trim();

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      // Check mounted after the async gap.
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.passwordResetLinkSent(email)),
          backgroundColor: Colors.green[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        ),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      // Check mounted after the async gap.
      if (!mounted) return;

      logger.e("Password reset error: ${e.code}", error: e);

      final l10n = AppLocalizations.of(context)!;
      setState(() {
        if (e.code == 'user-not-found') {
          _errorMessage = l10n.accountNotFoundEmail;
        } else {
          _errorMessage = l10n.errorWithMessage(e.message ?? '');
        }
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SecondaryAppBar(
              title: '', // Empty title
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              expandedHeight: 60.0,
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
                    child: AppLogo(size: 100.0),
                  ),
                  SizedBox(height: 32),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          l10n.forgotPasswordTitle,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        SizedBox(height: 16),
                        Text(
                          l10n.forgotPasswordInstructions,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32),
                  CustomInputField(
                    label: l10n.email,
                    controller: _emailController,
                    prefixIcon: Icons.email_outlined,
                    hasError: _errorMessage != null,
                  ),
                  SizedBox(height: 16),
                  if (_errorMessage != null)
                    Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red),
                    ),
                  SizedBox(height: 24),
                  CustomButton(
                    text: l10n.sendResetLink,
                    onPressed: (_isEmailValid && !_isLoading) ? _sendResetEmail : null,
                    isGrayedOut: !_isEmailValid,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
