
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';
import '../utils/auth_error_handler.dart';
import 'signup_screen.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _isResetLoading = false;
  bool _obscurePassword = true;

  // THEME HELPERS
  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

  Color get _gold => AppColors.champagneGold;
  Color get _textColor => _scheme.onSurface;
  Color get _secondaryText =>
      _scheme.onSurface.withValues(alpha: 0.65);
  Color get _borderColor => _theme.dividerColor;
  Color get _cardColor => _theme.cardColor;

  // MESSAGE
  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    if (isError) {
      AppSnackbar.error(context, message);
    } else {
      AppSnackbar.info(context, message);
    }
  }

  // LOGIN
  Future<void> _login() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      AppSnackbar.success(
        context,
        'Login successful! Welcome to BASIKA.',
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'user-not-found') {
        _showCreateAccountDialog();
      } else {
        _showMessage(
          AuthErrorHandler.login(e),
          isError: true,
        );
      }
    } catch (e) {
      _showMessage(
        'Something went wrong. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // CREATE ACCOUNT DIALOG
  void _showCreateAccountDialog() {
    final isDark = _theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) {
        final dialogTheme = Theme.of(dialogContext);
        final dialogScheme = dialogTheme.colorScheme;

        return AlertDialog(
          backgroundColor: dialogTheme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: dialogTheme.dividerColor,
            ),
          ),
          title: Text(
            'Account Not Found',
            style: TextStyle(
              color: dialogScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'No account found with this email. Would you like to create an account?',
            style: TextStyle(
              color: dialogScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: dialogScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.champagneGold,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SignupScreen(),
                  ),
                );
              },
              child: const Text('Create Account'),
            ),
          ],
        );
      },
    );
  }

  // FORGOT PASSWORD
  Future<void> _forgotPassword() async {
    if (_isResetLoading) return;

    final email = _emailController.text.trim();

    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showMessage(
        'Please enter your registered email first.',
      );
      return;
    }

    setState(() => _isResetLoading = true);

    try {
      await _authService.forgotPassword(email);

      if (!mounted) return;

      AppSnackbar.success(
        context,
        'Password reset link sent to your email.',
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(
        AuthErrorHandler.forgotPassword(e),
        isError: true,
      );
    } catch (e) {
      _showMessage(
        'Something went wrong. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isResetLoading = false);
      }
    }
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: _secondaryText,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: _gold,
        size: 20,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: _scheme.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 19,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: _borderColor,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: _gold,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: _scheme.error,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: _scheme.error,
          width: 1.2,
        ),
      ),
    );
  }

  // FIELD LABEL
  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          color: _gold,
          fontSize: 10,
          letterSpacing: 2,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: _theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // SUBTLE GOLD BACKGROUND GLOW
            Positioned(
              top: -130,
              right: -110,
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _gold.withValues(alpha: 0.055),
                ),
              ),
            ),

            Positioned(
              bottom: -130,
              left: -110,
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _gold.withValues(alpha: 0.045),
                ),
              ),
            ),

            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 23,
                  vertical: 25,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 430,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      // BRAND NAME
                      Text(
                        'BASIKA',
                        style: TextStyle(
                          color: _gold,
                          fontSize: 39,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 10,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // BRAND SUBTITLE
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 1,
                            width: 30,
                            color: _gold,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            child: Text(
                              'THE FASHION HOUSE',
                              style: TextStyle(
                                color: _gold,
                                fontSize: 9,
                                letterSpacing: 3,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            height: 1,
                            width: 30,
                            color: _gold,
                          ),
                        ],
                      ),

                      const SizedBox(height: 38),

                      // LUXURY LOGIN CARD
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          25,
                          30,
                          25,
                          27,
                        ),
                        decoration: BoxDecoration(
                          color: _cardColor,
                          borderRadius: BorderRadius.circular(23),
                          border: Border.all(
                            color: _borderColor,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _gold.withValues(alpha: 0.07),
                              blurRadius: 40,
                              spreadRadius: 2,
                              offset: const Offset(0, 15),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.5 : 0.06,
                              ),
                              blurRadius: 25,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.stretch,
                            children: [
                              // ICON
                              Icon(
                                Icons.auto_awesome,
                                color: _gold,
                                size: 27,
                              ),

                              const SizedBox(height: 16),

                              Text(
                                'WELCOME BACK',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _gold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 3,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                'Sign in to your account',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              const SizedBox(height: 9),

                              Text(
                                'Your style journey continues here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _secondaryText,
                                  fontSize: 12,
                                ),
                              ),

                              const SizedBox(height: 32),

                              // EMAIL
                              _fieldLabel('EMAIL ADDRESS'),

                              TextFormField(
                                controller: _emailController,
                                keyboardType:
                                TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                                decoration: _inputDecoration(
                                  hint: 'Enter your email address',
                                  icon: Icons.email_outlined,
                                ),
                                validator: (value) {
                                  if (value == null ||
                                      value.trim().isEmpty) {
                                    return 'Please enter your email';
                                  }

                                  if (!RegExp(
                                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                  ).hasMatch(value.trim())) {
                                    return 'Please enter a valid email';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 23),

                              // PASSWORD
                              _fieldLabel('PASSWORD'),

                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _login(),
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                                decoration: _inputDecoration(
                                  hint: 'Enter your password',
                                  icon: Icons.lock_outline,
                                  suffix: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword =
                                        !_obscurePassword;
                                      });
                                    },
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: _secondaryText,
                                      size: 19,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your password';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 5),

                              // FORGOT PASSWORD
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _isResetLoading
                                      ? null
                                      : _forgotPassword,
                                  child: _isResetLoading
                                      ? SizedBox(
                                    height: 17,
                                    width: 17,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _gold,
                                    ),
                                  )
                                      : Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      color: _gold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // SIGN IN BUTTON
                              SizedBox(
                                height: 54,
                                child: ElevatedButton(
                                  onPressed:
                                  _isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _gold,
                                    disabledBackgroundColor:
                                    _borderColor,
                                    foregroundColor: Colors.black,
                                    elevation: 4,
                                    shadowColor:
                                    _gold.withValues(alpha: 0.25),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(13),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                    height: 21,
                                    width: 21,
                                    child:
                                    CircularProgressIndicator(
                                      color: Colors.black,
                                      strokeWidth: 2,
                                    ),
                                  )
                                      : const Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'SIGN IN',
                                        style: TextStyle(
                                          fontSize: 13,
                                          letterSpacing: 2.5,
                                          fontWeight:
                                          FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 19,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 28),

                              // DIVIDER
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: _borderColor,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                    ),
                                    child: Text(
                                      'NEW TO BASIKA?',
                                      style: TextStyle(
                                        color: _secondaryText,
                                        fontSize: 9,
                                        letterSpacing: 1.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: _borderColor,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 21),

                              // CREATE ACCOUNT
                              SizedBox(
                                height: 51,
                                child: OutlinedButton(
                                  onPressed: _isLoading
                                      ? null
                                      : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                        const SignupScreen(),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _gold,
                                    side: BorderSide(
                                      color: _gold,
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(13),
                                    ),
                                  ),
                                  child: const Text(
                                    'CREATE AN ACCOUNT',
                                    style: TextStyle(
                                      fontSize: 11,
                                      letterSpacing: 1.8,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 35),

                      // FOOTER
                      Text(
                        'ELEGANCE  •  QUALITY  •  STYLE',
                        style: TextStyle(
                          color: _secondaryText,
                          fontSize: 9,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
