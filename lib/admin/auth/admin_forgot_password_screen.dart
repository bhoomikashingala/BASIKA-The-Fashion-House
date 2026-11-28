
import 'package:flutter/material.dart';

import 'admin_auth_service.dart';
import 'admin_auth_field.dart';
import 'admin_auth_shell.dart';

class AdminForgotPasswordScreen extends StatefulWidget {
  const AdminForgotPasswordScreen({super.key});

  @override
  State<AdminForgotPasswordScreen> createState() =>
      _AdminForgotPasswordScreenState();
}

class _AdminForgotPasswordScreenState
    extends State<AdminForgotPasswordScreen> {
  final _email = TextEditingController();
  final AdminAuthService _authService = AdminAuthService();

  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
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

  Future<void> _sendResetLink() async {
    final email = _email.text.trim();

    if (email.isEmpty) {
      _message('Please enter your email address.');
      return;
    }

    setState(() => _loading = true);

    try {
      await _authService.sendPasswordReset(email);

      if (!mounted) return;

      _message('Password reset link sent to your email.');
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
      title: 'Recover Access',
      subtitle:
      'Enter your registered email address and we will send you a secure password reset link.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              height: 72,
              width: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF302719),
                border: Border.all(
                  color: const Color(0x99C6A15B),
                ),
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
                size: 34,
                color: Color(0xFFE0C17D),
              ),
            ),
          ),

          const SizedBox(height: 26),

          const Text(
            'REGISTERED EMAIL',
            style: TextStyle(
              color: Color(0xFFC6A15B),
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          AdminAuthField(
            label: 'Enter your email address',
            icon: Icons.mail_outline_rounded,
            controller: _email,
            keyboard: TextInputType.emailAddress,
          ),

          const SizedBox(height: 15),

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _loading ? null : _sendResetLink,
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
                'SEND RESET LINK',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          TextButton(
            onPressed: _loading ? null : () => Navigator.pop(context),
            child: const Text(
              '←  Back to Sign In',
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
