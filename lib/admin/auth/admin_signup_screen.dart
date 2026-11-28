
import 'package:flutter/material.dart';

import 'admin_auth_service.dart';
import 'admin_auth_field.dart';
import 'admin_auth_shell.dart';

class AdminSignupScreen extends StatefulWidget {
  const AdminSignupScreen({super.key});

  @override
  State<AdminSignupScreen> createState() => _AdminSignupScreenState();
}

class _AdminSignupScreenState extends State<AdminSignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  final AdminAuthService _authService = AdminAuthService();

  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF29251D),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _signup() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;
    final confirm = _confirmPassword.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirm.isEmpty) {
      _message('Please fill all fields.');
      return;
    }

    if (password != confirm) {
      _message('Passwords do not match.');
      return;
    }

    if (password.length < 6) {
      _message('Password must contain at least 6 characters.');
      return;
    }

    setState(() => _loading = true);

    try {
      await _authService.createAccount(
        name: name,
        email: email,
        password: password,
      );

      if (!mounted) return;

      _message(
        'Account created. Verify your email and wait for admin approval.',
      );

      Navigator.pop(context);
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminAuthShell(
      title: 'Join BASIKA',
      subtitle: 'Create your administrator account to get started.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'FULL NAME',
            style: TextStyle(
              color: Color(0xFFC6A15B),
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),

          AdminAuthField(
            label: 'Your full name',
            icon: Icons.person_outline_rounded,
            controller: _name,
          ),

          const SizedBox(height: 3),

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
            label: 'Your email address',
            icon: Icons.mail_outline_rounded,
            controller: _email,
            keyboard: TextInputType.emailAddress,
          ),

          const SizedBox(height: 3),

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
            label: 'Create password',
            icon: Icons.lock_outline_rounded,
            controller: _password,
            password: true,
          ),

          const SizedBox(height: 3),

          const Text(
            'CONFIRM PASSWORD',
            style: TextStyle(
              color: Color(0xFFC6A15B),
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),

          AdminAuthField(
            label: 'Re-enter password',
            icon: Icons.verified_user_outlined,
            controller: _confirmPassword,
            password: true,
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF8F3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFE8E0D2),
                width: 1,
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: Color(0xFFC6A15B),
                  size: 19,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your account will remain pending until an administrator approves it.',
                    style: TextStyle(
                      color: Color(0xFF777168),
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _loading ? null : _signup,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD6B46A),
                foregroundColor: const Color(0xFF17130D),
                elevation: 5,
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
                'CREATE ACCOUNT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.5,
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          TextButton(
            onPressed: _loading ? null : () => Navigator.pop(context),
            child: const Text(
              'Already have an account?  Sign In',
              style: TextStyle(
                color: Color(0xFFE0C17D),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
