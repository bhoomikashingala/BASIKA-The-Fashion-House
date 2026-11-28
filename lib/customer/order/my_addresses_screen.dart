
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../basika_luxury_background.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class MyAddressesScreen extends StatefulWidget {
  const MyAddressesScreen({super.key});

  @override
  State<MyAddressesScreen> createState() =>
      _MyAddressesScreenState();
}

class _MyAddressesScreenState extends State<MyAddressesScreen> {
  bool _errorSnackbarShown = false;

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _primaryText =>
      Theme.of(context).colorScheme.onSurface;

  Color get _secondaryText => _isDark
      ? Theme.of(context).colorScheme.onSurfaceVariant
      : AppColors.textSecondary;

  Color get _accent =>
      _isDark ? AppColors.champagneGold : AppColors.darkGold;

  Color get _gold =>
      _isDark ? AppColors.champagneGold : AppColors.gold;

  Color get _cardColor =>
      Theme.of(context).colorScheme.surface;

  Color get _borderColor => _isDark
      ? Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.45)
      : AppColors.border;

  Color get _softBackground => _isDark
      ? const Color(0xFF302C25)
      : AppColors.cream;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: BASIKALuxuryBackground(
          child: SafeArea(
            child: Center(
              child: Text(
                'Please login to view your address.',
                style: TextStyle(
                  color: _secondaryText,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final addressRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('addresses')
        .doc('default');

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BASIKALuxuryBackground(
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: addressRef.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                _showErrorSnackbar();
                return _buildErrorState(context);
              }

              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(
                    color: _gold,
                    strokeWidth: 2,
                  ),
                );
              }

              if (!snapshot.hasData || !snapshot.data!.exists) {
                return _buildEmptyState();
              }

              final data = snapshot.data!.data() ?? {};

              final address = (data['address'] ?? '').toString();
              final landmark = (data['landmark'] ?? '').toString();
              final city = (data['city'] ?? '').toString();
              final state = (data['state'] ?? '').toString();
              final pincode = (data['pincode'] ?? '').toString();

              final parts = [
                address,
                landmark,
                city,
                state,
                pincode,
              ].where((e) => e.trim().isNotEmpty).toList();

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'YOUR DELIVERY DETAILS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.8,
                      color: _accent,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Saved Address',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                      color: _primaryText,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Your preferred destination for every order.',
                    style: TextStyle(
                      fontSize: 13,
                      color: _secondaryText,
                    ),
                  ),

                  const SizedBox(height: 24),

                  _buildAddressCard(
                    data: data,
                    parts: parts,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ADDRESS CARD

  Widget _buildAddressCard({
    required Map<String, dynamic> data,
    required List<String> parts,
  }) {
    final name = (data['name'] ?? 'Customer').toString();
    final phone = (data['phone'] ?? '').toString();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryText.withValues(
              alpha: _isDark ? 0.07 : 0.035,
            ),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ADDRESS HEADER

          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: _softBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  color: _accent,
                  size: 21,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  'DEFAULT ADDRESS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: _primaryText,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 13,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Saved',
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Divider(
              color: _borderColor,
              height: 1,
            ),
          ),

          // CUSTOMER NAME

          Text(
            name,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: _primaryText,
            ),
          ),

          const SizedBox(height: 8),

          // PHONE NUMBER

          Row(
            children: [
              Icon(
                Icons.phone_outlined,
                size: 16,
                color: _accent,
              ),

              const SizedBox(width: 8),

              Text(
                phone.isEmpty ? 'Phone number not available' : phone,
                style: TextStyle(
                  fontSize: 13,
                  color: _secondaryText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // DELIVERY LOCATION

          Text(
            'DELIVERY LOCATION',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.3,
              color: _accent,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.home_outlined,
                size: 19,
                color: _accent,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  parts.isEmpty
                      ? 'Address details are incomplete.'
                      : parts.join(', '),
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: _primaryText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // EMPTY ADDRESS STATE

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 105,
              width: 105,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_off_outlined,
                size: 43,
                color: _accent,
              ),
            ),

            const SizedBox(height: 22),

            Text(
              'NO SAVED ADDRESS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.7,
                color: _accent,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Your address will appear here after you save it during checkout.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: _secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ERROR STATE

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: _accent,
            ),

            const SizedBox(height: 15),

            Text(
              'Unable to load your address.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: _secondaryText,
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: () {
                AppSnackbar.info(
                  context,
                  'Please try again in a moment.',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _isDark
                    ? const Color(0xFF171613)
                    : AppColors.black,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  // SHOW ERROR SNACKBAR ONCE

  void _showErrorSnackbar() {
    if (_errorSnackbarShown) return;

    _errorSnackbarShown = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      AppSnackbar.error(
        context,
        'Unable to load your saved address.',
      );
    });
  }
}
