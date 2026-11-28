
import 'package:flutter/material.dart';

import '../admin_dashboard.dart';
import '../admin_theme.dart';
import 'admin_auth_service.dart';
import 'admin_auth_field.dart';
import 'admin_auth_shell.dart';
import 'admin_signup_screen.dart';
import 'admin_forgot_password_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  final AdminAuthService _authService = AdminAuthService();

  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // LUXURY SNACKBAR
  void _message(String message, {bool isError = true}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: isError
                  ? const Color(0xFFB76E55)
                  : const Color(0xFFC6A15B),
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFF25221D),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFFAF8F3),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(
            color: Color(0xFFE8E0D2),
          ),
        ),
      ),
    );
  }

  // LOGIN
  Future<void> _login() async {
    final email = _email.text.trim();
    final password = _password.text;

    if (email.isEmpty) {
      _message('Please enter your email address.');
      return;
    }

    if (!RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email)) {
      _message('Please enter a valid email address.');
      return;
    }

    if (password.isEmpty) {
      _message('Please enter your password.');
      return;
    }

    setState(() => _loading = true);

    try {
      final adminName = await _authService.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      _message(
        'Login successful. Welcome to BASIKA Admin!',
        isError: false,
      );

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => AdminDashboardScreen(
            adminName: adminName,
          ),
        ),
      );
    } catch (e) {
      _message(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminAuthShell(
      title: 'Welcome Back',
      subtitle: 'Sign in to access your exclusive admin workspace.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'EMAIL ADDRESS',
            style: TextStyle(
              color: Color(0xFFC6A15B),
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          AdminAuthField(
            label: 'Enter your email',
            icon: Icons.mail_outline_rounded,
            controller: _email,
            keyboard: TextInputType.emailAddress,
          ),

          const SizedBox(height: 14),

          const Text(
            'PASSWORD',
            style: TextStyle(
              color: Color(0xFFC6A15B),
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          AdminAuthField(
            label: 'Enter your password',
            icon: Icons.lock_outline_rounded,
            controller: _password,
            password: true,
          ),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _loading
                  ? null
                  : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const AdminForgotPasswordScreen(),
                  ),
                );
              },
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: Color(0xFFC6A15B),
                  fontSize: 12,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _loading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD6B46A),
                foregroundColor: const Color(0xFF17130D),
                elevation: 5,
                shadowColor: gold.withValues(alpha: 0.25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                height: 21,
                width: 21,
                child: CircularProgressIndicator(
                  color: Colors.black,
                  strokeWidth: 2,
                ),
              )
                  : const Text(
                'SIGN IN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
            ),
          ),

          const SizedBox(height: 25),

          Row(
            children: [
              Expanded(
                child: Divider(
                  color: gold.withValues(alpha: 0.2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 13),
                child: Text(
                  'NEW TO BASIKA?',
                  style: TextStyle(
                    color: Color(0xFF99938A),
                    fontSize: 9,
                    letterSpacing: 2,
                  ),
                ),
              ),
              Expanded(
                child: Divider(
                  color: gold.withValues(alpha: 0.2),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          OutlinedButton(
            onPressed: _loading
                ? null
                : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminSignupScreen(),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFC6A15B),
              side: BorderSide(
                color: gold.withValues(alpha: 0.55),
              ),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: const Text(
              'CREATE ADMIN ACCOUNT',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
