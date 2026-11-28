
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Convert Firebase errors into user-friendly messages.
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'user-not-found':
        return 'No account found with this email address.';

      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';

      case 'email-already-in-use':
        return 'An account with this email already exists.';

      case 'weak-password':
        return 'Your password is too weak. Please choose a stronger password.';

      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';

      case 'operation-not-allowed':
        return 'This authentication method is currently unavailable.';

      case 'requires-recent-login':
        return 'Please sign in again before performing this action.';

      case 'email-already-exists':
        return 'This email address is already registered.';

      default:
        return 'Something went wrong. Please try again.';
    }
  }

  // CREATE ADMIN ACCOUNT
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    User? createdUser;

    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      createdUser = result.user;

      if (createdUser == null) {
        throw Exception('Unable to create your account. Please try again.');
      }

      await _db.collection('admin_users').doc(createdUser.uid).set({
        'uid': createdUser.uid,
        'name': name.trim(),
        'email': email.trim(),
        'role': 'admin',
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await createdUser.sendEmailVerification();

      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      if (_auth.currentUser != null) {
        await _auth.signOut();
      }

      throw Exception(_getErrorMessage(e));
    } catch (e) {
      if (_auth.currentUser != null) {
        await _auth.signOut();
      }

      rethrow;
    }
  }

  // ADMIN LOGIN
  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = result.user;

      if (user == null) {
        throw Exception('Login failed. Please try again.');
      }

      // Check email verification.
      if (!user.emailVerified) {
        await _auth.signOut();

        throw Exception(
          'Please verify your email before signing in.',
        );
      }

      // Check admin custom claim.
      final token = await user.getIdTokenResult(true);

      final adminClaim = token.claims?['admin'] == true;

      // Check Firestore admin profile.
      final profileDoc = await _db
          .collection('admin_users')
          .doc(user.uid)
          .get();

      final profile = profileDoc.data();

      final approved = profile?['status'] == 'active';

      if (!adminClaim || !approved) {
        await _auth.signOut();

        throw Exception(
          'Your admin account is awaiting approval.',
        );
      }

      return profile?['name'] ?? 'Administrator';
    } on FirebaseAuthException catch (e) {
      if (_auth.currentUser != null) {
        await _auth.signOut();
      }

      throw Exception(_getErrorMessage(e));
    } catch (e) {
      if (_auth.currentUser != null) {
        await _auth.signOut();
      }

      rethrow;
    }
  }

  // FORGOT PASSWORD
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_getErrorMessage(e));
    } catch (_) {
      throw Exception(
        'Unable to send password reset email. Please try again.',
      );
    }
  }

  // LOGOUT
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (_) {
      throw Exception('Unable to sign out. Please try again.');
    }
  }
}
