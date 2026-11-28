
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';
import '../utils/auth_error_handler.dart';
import '../widgets/auth_error_section.dart';
import '../home/home_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  final _authService = AuthService();

  bool _loading = false;
  bool _hidePassword = true;
  bool _hideConfirm = true;

  String? _authError;

  // THEME HELPERS
  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

  Color get _gold => AppColors.gold;
  Color get _textColor => _scheme.onSurface;
  Color get _secondaryText =>
      _scheme.onSurface.withValues(alpha: 0.65);
  Color get _borderColor => _theme.dividerColor;
  Color get _cardColor => _theme.cardColor;

  // CLEAR AUTH ERROR
  void _clearAuthError() {
    if (_authError != null) {
      setState(() => _authError = null);
    }
  }

  // SIGNUP FUNCTION
  Future<void> _signup() async {
    _clearAuthError();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _authService.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phone: _phoneController.text.trim(),
      );

      if (!mounted) return;

      AppSnackbar.success(
        context,
        'Account created successfully!',
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _authError = AuthErrorHandler.signup(e);
      });
    } catch (e) {
      debugPrint('Signup error: $e');

      if (!mounted) return;

      setState(() {
        _authError = 'Account creation failed. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
    String? prefixText,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,

      prefixText: prefixText,
      prefixStyle: TextStyle(
        color: _gold,
        fontWeight: FontWeight.w600,
      ),

      labelStyle: TextStyle(
        color: _secondaryText,
        fontSize: 13,
      ),

      floatingLabelStyle: TextStyle(
        color: _gold,
        fontWeight: FontWeight.w600,
      ),

      hintStyle: TextStyle(
        color: _secondaryText.withValues(alpha: 0.8),
        fontSize: 12,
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
        vertical: 18,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: _borderColor,
        ),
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
      padding: const EdgeInsets.only(bottom: 9),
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

  // PASSWORD VISIBILITY
  Widget _visibilityButton({
    required bool isHidden,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        isHidden
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
        color: _secondaryText,
        size: 19,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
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
            // BACKGROUND DECORATION
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                height: 260,
                width: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _gold.withValues(alpha: 0.08),
                ),
              ),
            ),

            Positioned(
              bottom: -100,
              left: -100,
              child: Container(
                height: 250,
                width: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _gold.withValues(alpha: 0.07),
                ),
              ),
            ),

            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 23,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 430,
                  ),
                  child: Column(
                    children: [
                      // BRAND NAME
                      Text(
                        'BASIKA',
                        style: TextStyle(
                          color: _gold,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 9,
                        ),
                      ),

                      const SizedBox(height: 9),

                      // BRAND SUBTITLE
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 1,
                            width: 27,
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
                            width: 27,
                            color: _gold,
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // LUXURY SIGNUP CARD
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          24,
                          27,
                          24,
                          25,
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
                              color: _gold.withValues(
                                alpha: isDark ? 0.07 : 0.10,
                              ),
                              blurRadius: 45,
                              spreadRadius: 3,
                              offset: const Offset(0, 22),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.35 : 0.055,
                              ),
                              blurRadius: 25,
                              offset: const Offset(0, 12),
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
                                Icons.person_add_alt_1_rounded,
                                color: _gold,
                                size: 27,
                              ),

                              const SizedBox(height: 14),

                              // HEADING
                              Text(
                                'CREATE ACCOUNT',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _gold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 3,
                                ),
                              ),

                              const SizedBox(height: 9),

                              Text(
                                'Join BASIKA',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                'Create your account and discover your style.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _secondaryText,
                                  fontSize: 12,
                                ),
                              ),

                              // AUTH ERROR SECTION
                              if (_authError != null) ...[
                                const SizedBox(height: 20),

                                AuthErrorSection(
                                  message: _authError!,
                                  onClose: _clearAuthError,
                                ),
                              ],

                              const SizedBox(height: 29),

                              // FULL NAME
                              _fieldLabel('FULL NAME'),

                              TextFormField(
                                controller: _nameController,
                                textCapitalization:
                                TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) => _clearAuthError(),
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Full Name',
                                  hint: 'Enter your full name',
                                  icon: Icons.person_outline_rounded,
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Enter your name';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 19),

                              // EMAIL
                              _fieldLabel('EMAIL ADDRESS'),

                              TextFormField(
                                controller: _emailController,
                                keyboardType:
                                TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                onChanged: (_) => _clearAuthError(),
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Email Address',
                                  hint: 'Enter your email',
                                  icon: Icons.email_outlined,
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Enter your email';
                                  }

                                  if (!RegExp(
                                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                  ).hasMatch(v.trim())) {
                                    return 'Enter a valid email';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 19),

                              // PHONE NUMBER
                              _fieldLabel('PHONE NUMBER'),

                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                maxLength: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (_) => _clearAuthError(),
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Phone Number',
                                  hint: 'Enter 10 digit mobile number',
                                  icon: Icons.phone_outlined,
                                  prefixText: '+91 ',
                                ).copyWith(
                                  counterText: '',
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Enter your phone number';
                                  }

                                  if (!RegExp(r'^[6-9]\d{9}$')
                                      .hasMatch(v.trim())) {
                                    return 'Enter a valid 10 digit mobile number';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 19),

                              // PASSWORD
                              _fieldLabel('PASSWORD'),

                              TextFormField(
                                controller: _passwordController,
                                obscureText: _hidePassword,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) {
                                  _clearAuthError();
                                  _formKey.currentState?.validate();
                                },
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Password',
                                  hint: 'Create a password',
                                  icon: Icons.lock_outline_rounded,
                                  suffix: _visibilityButton(
                                    isHidden: _hidePassword,
                                    onPressed: () {
                                      setState(() {
                                        _hidePassword = !_hidePassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Please create a password';
                                  }

                                  if (v.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 19),

                              // CONFIRM PASSWORD
                              _fieldLabel('CONFIRM PASSWORD'),

                              TextFormField(
                                controller: _confirmController,
                                obscureText: _hideConfirm,
                                textInputAction: TextInputAction.done,
                                onChanged: (_) => _clearAuthError(),
                                onFieldSubmitted: (_) => _signup(),
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Confirm Password',
                                  hint: 'Re-enter your password',
                                  icon: Icons.lock_outline_rounded,
                                  suffix: _visibilityButton(
                                    isHidden: _hideConfirm,
                                    onPressed: () {
                                      setState(() {
                                        _hideConfirm = !_hideConfirm;
                                      });
                                    },
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Please confirm your password';
                                  }

                                  if (v != _passwordController.text) {
                                    return 'Passwords do not match';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 27),

                              // CREATE ACCOUNT BUTTON
                              SizedBox(
                                height: 54,
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _signup,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _gold,
                                    disabledBackgroundColor: _borderColor,
                                    foregroundColor: Colors.black,
                                    elevation: 4,
                                    shadowColor: _gold.withValues(
                                      alpha: 0.25,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(13),
                                    ),
                                  ),
                                  child: _loading
                                      ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.black,
                                      strokeWidth: 2,
                                    ),
                                  )
                                      : const Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'CREATE ACCOUNT',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 19,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 22),

                              // LOGIN NAVIGATION
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Already have an account?',
                                      style: TextStyle(
                                        color: _secondaryText,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),

                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () => Navigator.pop(context),
                                    child: Text(
                                      'Login',
                                      style: TextStyle(
                                        color: _gold,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 27),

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
