
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../basika_luxury_background.dart';
import '../profile_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class PersonalInformationScreen extends StatefulWidget {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final ProfileService profileService;

  const PersonalInformationScreen({
    super.key,
    required this.auth,
    required this.firestore,
    required this.profileService,
  });

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState
    extends State<PersonalInformationScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  bool _isSaving = false;
  bool _isUploading = false;
  bool _isLoading = true;

  String? _photoUrl;

  User? get _user => widget.auth.currentUser;

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  ThemeData get _theme => Theme.of(context);

  Color get _surface => _theme.colorScheme.surface;

  Color get _primaryText => _theme.colorScheme.onSurface;

  Color get _secondaryText => _isDark
      ? _theme.colorScheme.onSurfaceVariant
      : AppColors.textSecondary;

  Color get _accent =>
      _isDark ? AppColors.champagneGold : AppColors.darkGold;

  Color get _gold =>
      _isDark ? AppColors.champagneGold : AppColors.gold;

  Color get _border => _isDark
      ? _theme.colorScheme.outlineVariant.withValues(alpha: 0.45)
      : AppColors.border;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();

    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _user;

    if (user == null) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    _nameController.text = user.displayName ?? '';
    _emailController.text = user.email ?? '';
    _photoUrl = user.photoURL;

    try {
      final doc = await widget.firestore
          .collection('users')
          .doc(user.uid)
          .get();

      final data = doc.data();

      if (data != null) {
        _nameController.text =
            data['name']?.toString() ?? _nameController.text;

        _phoneController.text =
            data['phone']?.toString() ?? '';

        _photoUrl =
            data['photoUrl']?.toString() ?? _photoUrl;
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.error(
          context,
          'Unable to load profile details.',
        );
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _changePhoto() async {
    if (_isUploading) return;

    setState(() => _isUploading = true);

    try {
      final url =
      await widget.profileService.uploadProfilePhoto();

      if (!mounted) return;

      if (url != null) {
        setState(() => _photoUrl = url);

        AppSnackbar.success(
          context,
          'Profile photo updated successfully!',
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.error(
          context,
          'Photo upload failed. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _user;

    if (user == null) {
      AppSnackbar.error(context, 'Please login first.');
      return;
    }

    if (_isSaving) return;

    final newName = _nameController.text.trim();
    final newEmail = _emailController.text.trim();
    final newPhone = _phoneController.text.trim();

    final oldEmail = user.email?.trim() ?? '';

    final emailChanged =
        newEmail.toLowerCase() != oldEmail.toLowerCase();

    setState(() => _isSaving = true);

    try {
      // Request email verification before changing the other details.
      if (emailChanged) {
        await user.verifyBeforeUpdateEmail(newEmail);
      }

      // Update Firebase Authentication display name.
      if (newName != (user.displayName ?? '')) {
        await user.updateDisplayName(newName);
      }

      // Update profile details in Firestore.
      final profileData = <String, dynamic>{
        'name': newName,
        'phone': newPhone,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (emailChanged) {
        profileData['pendingEmail'] = newEmail;
      }

      await widget.firestore
          .collection('users')
          .doc(user.uid)
          .set(profileData, SetOptions(merge: true));

      if (!mounted) return;

      if (emailChanged) {
        AppSnackbar.info(
          context,
          'Verification link sent to your new email address. Please verify it.',
        );
      } else {
        AppSnackbar.success(
          context,
          'Personal information updated successfully!',
        );
      }

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'requires-recent-login':
          message =
          'Please logout and login again before changing your email.';
          break;

        case 'email-already-in-use':
          message = 'This email address is already in use.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;

        default:
          message =
              e.message ?? 'Unable to update your profile.';
      }

      AppSnackbar.error(context, message);
    } catch (e) {
      if (mounted) {
        AppSnackbar.error(
          context,
          'Unable to save changes. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: _accent,
        size: 20,
      ),
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      labelStyle: TextStyle(
        color: _secondaryText,
        fontSize: 13,
      ),
      hintStyle: TextStyle(
        color: _secondaryText.withValues(alpha: 0.75),
        fontSize: 13,
      ),
      floatingLabelStyle: TextStyle(
        color: _accent,
        fontWeight: FontWeight.w600,
      ),
      errorStyle: const TextStyle(fontSize: 11),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: _gold,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 1.4,
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 112,
                height: 112,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _gold,
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: _photoUrl != null &&
                      _photoUrl!.isNotEmpty
                      ? Image.network(
                    _photoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _defaultAvatar(),
                  )
                      : _defaultAvatar(),
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _isDark
                      ? _theme.colorScheme.surfaceContainerHighest
                      : AppColors.black,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _surface,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  size: 16,
                  color: _gold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            'YOUR PROFILE PHOTO',
            style: TextStyle(
              color: _accent,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),

          const SizedBox(height: 12),

          OutlinedButton(
            onPressed: _isUploading ? null : _changePhoto,
            style: OutlinedButton.styleFrom(
              foregroundColor: _accent,
              side: BorderSide(
                color: _gold.withValues(alpha: 0.75),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 11,
              ),
              minimumSize: const Size(125, 40),
              tapTargetSize: MaterialTapTargetSize.padded,
              visualDensity: VisualDensity.standard,
            ),
            child: _isUploading
                ? SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 1.8,
                color: _gold,
              ),
            )
                : const Text(
              'CHANGE PHOTO',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatar() {
    return Container(
      color: _isDark
          ? _theme.colorScheme.surfaceContainerHighest
          : AppColors.cream,
      child: Icon(
        Icons.person_outline_rounded,
        size: 58,
        color: _accent,
      ),
    );
  }

  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _isDark
            ? _theme.colorScheme.surfaceContainerHighest
            : AppColors.lightGold.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _gold.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: _accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'If you change your email, Firebase will send a verification link to your new email address.',
              style: TextStyle(
                color: _secondaryText,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveChanges,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isDark
              ? AppColors.champagneGold
              : AppColors.black,
          foregroundColor: _isDark
              ? AppColors.black
              : AppColors.white,
          disabledBackgroundColor:
          _gold.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: _isSaving
            ? SizedBox(
          width: 21,
          height: 21,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _isDark
                ? AppColors.black
                : AppColors.gold,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 19,
              color: _isDark
                  ? AppColors.black
                  : AppColors.gold,
            ),
            const SizedBox(width: 10),
            const Text(
              'SAVE CHANGES',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: _accent,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.8,
      ),
    );
  }

  Widget _buildFormContent() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Premium profile heading
            Text(
              'ACCOUNT',
              style: TextStyle(
                color: _accent,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.5,
              ),
            ),

            const SizedBox(height: 9),

            Text(
              'Personal Profile',
              style: TextStyle(
                color: _primaryText,
                fontSize: 29,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.8,
                height: 1.15,
              ),
            ),

            const SizedBox(height: 9),

            Text(
              'Your details, your identity. Keep your information up to date.',
              style: TextStyle(
                color: _secondaryText,
                fontSize: 12,
                height: 1.6,
                letterSpacing: 0.15,
              ),
            ),

            const SizedBox(height: 15),

            Container(
              width: 48,
              height: 2,
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 24),

            _buildPhotoSection(),

            const SizedBox(height: 28),

            _buildSectionLabel('PERSONAL DETAILS'),

            const SizedBox(height: 15),

            TextFormField(
              controller: _nameController,
              style: TextStyle(color: _primaryText),
              cursorColor: _gold,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDecoration(
                label: 'Full Name',
                icon: Icons.person_outline_rounded,
                hint: 'Enter your full name',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your name.';
                }

                if (value.trim().length < 2) {
                  return 'Name must contain at least 2 characters.';
                }

                return null;
              },
            ),

            const SizedBox(height: 17),

            TextFormField(
              controller: _emailController,
              style: TextStyle(color: _primaryText),
              cursorColor: _gold,
              keyboardType: TextInputType.emailAddress,
              textCapitalization: TextCapitalization.none,
              decoration: _inputDecoration(
                label: 'Email Address',
                icon: Icons.email_outlined,
                hint: 'Enter your email address',
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Please enter your email address.';
                }

                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(email)) {
                  return 'Please enter a valid email address.';
                }

                return null;
              },
            ),

            const SizedBox(height: 17),

            TextFormField(
              controller: _phoneController,
              style: TextStyle(color: _primaryText),
              cursorColor: _gold,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: _inputDecoration(
                label: 'Phone Number',
                icon: Icons.phone_outlined,
                hint: 'Enter 10-digit mobile number',
              ).copyWith(counterText: ''),
              validator: (value) {
                final phone = value?.trim() ?? '';

                if (phone.isEmpty) {
                  return 'Please enter your phone number.';
                }

                if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
                  return 'Please enter a valid 10-digit mobile number.';
                }

                return null;
              },
            ),

            const SizedBox(height: 12),

            _buildInfoNote(),

            const SizedBox(height: 27),

            _buildSaveButton(),

            const SizedBox(height: 20),

            Center(
              child: Text(
                'BASIKA  •  THE FASHION HOUSE',
                style: TextStyle(
                  color: _secondaryText,
                  fontSize: 9,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: BASIKALuxuryBackground(
          child: Center(
            child: CircularProgressIndicator(color: _gold),
          ),
        ),
      );
    }

    if (_user == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: BASIKALuxuryBackground(
          child: Center(
            child: Text(
              'Please login first.',
              style: TextStyle(color: _primaryText),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BASIKALuxuryBackground(
        child: SafeArea(
          child: _buildFormContent(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
