
import 'package:firebase_auth/firebase_auth.dart';

class AuthErrorHandler {
  AuthErrorHandler._();

  // LOGIN ERRORS
  static String login(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'user-not-found':
        return 'No account found with this email address.';

      case 'wrong-password':
        return 'Incorrect password. Please try again.';

      case 'invalid-credential':
        return 'Invalid email or password. Please check your details.';

      case 'user-disabled':
        return 'Your account has been disabled. Please contact support.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';

      default:
        return 'Unable to login. Please try again.';
    }
  }

  // SIGNUP ERRORS
  static String signup(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'email-already-in-use':
        return 'This email is already registered. Please login instead.';

      case 'weak-password':
        return 'Your password is too weak. Please choose a stronger password.';

      case 'operation-not-allowed':
        return 'Email and password registration is currently unavailable.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';

      default:
        return 'Unable to create your account. Please try again.';
    }
  }

  // FORGOT PASSWORD ERRORS
  static String forgotPassword(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'user-not-found':
        return 'No account found with this email address.';

      case 'missing-email':
        return 'Please enter your registered email address.';

      case 'too-many-requests':
        return 'Too many requests. Please try again later.';

      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';

      default:
        return 'Unable to send password reset link. Please try again.';
    }
  }
}
