
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../basika_luxury_background.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final double total;

  const OrderSuccessScreen({
    super.key,
    required this.orderId,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final primaryText = Theme.of(context).colorScheme.onSurface;

    final secondaryText = isDark
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : AppColors.textSecondary;

    final accent = isDark
        ? AppColors.champagneGold
        : AppColors.darkGold;

    final gold = isDark
        ? AppColors.champagneGold
        : AppColors.gold;

    final cardColor = Theme.of(context).colorScheme.surface;

    final borderColor = isDark
        ? Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.45)
        : AppColors.border;

    final softBackground = isDark
        ? const Color(0xFF302C25)
        : AppColors.cream;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BASIKALuxuryBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 30,
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),

                // SUCCESS ICON

                Container(
                  height: 116,
                  width: 116,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: gold.withValues(alpha: 0.12),
                    border: Border.all(
                      color: gold.withValues(alpha: 0.45),
                      width: 1,
                    ),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: gold,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 55,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                Text(
                  'THANK YOU FOR CHOOSING BASIKA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: accent,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Your Order is\nConfirmed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: primaryText,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Your order has been placed successfully.\n'
                      'We can’t wait for you to experience BASIKA.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.7,
                    color: secondaryText,
                  ),
                ),

                const SizedBox(height: 32),

                // ORDER DETAILS CARD

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: borderColor,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryText.withValues(
                          alpha: isDark ? 0.07 : 0.04,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ORDER SUMMARY',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                          color: accent,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ORDER ID

                      Text(
                        'ORDER ID',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                          color: secondaryText,
                        ),
                      ),

                      const SizedBox(height: 9),

                      Row(
                        children: [
                          Expanded(
                            child: SelectableText(
                              orderId,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: primaryText,
                              ),
                            ),
                          ),

                          IconButton(
                            tooltip: 'Copy Order ID',
                            onPressed: () async {
                              try {
                                await Clipboard.setData(
                                  ClipboardData(text: orderId),
                                );

                                if (!context.mounted) return;

                                AppSnackbar.success(
                                  context,
                                  'Order ID copied successfully!',
                                );
                              } catch (e) {
                                if (!context.mounted) return;

                                AppSnackbar.error(
                                  context,
                                  'Unable to copy Order ID. Please try again.',
                                );
                              }
                            },
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 18,
                              color: accent,
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(
                          height: 1,
                          color: borderColor,
                        ),
                      ),

                      // PAYMENT METHOD

                      Row(
                        children: [
                          Container(
                            height: 38,
                            width: 38,
                            decoration: BoxDecoration(
                              color: softBackground,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              Icons.payments_outlined,
                              color: accent,
                              size: 20,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Payment Method',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondaryText,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  'Cash on Delivery',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: gold.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: gold.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Text(
                              'COD',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Divider(
                          height: 1,
                          color: borderColor,
                        ),
                      ),

                      // TOTAL AMOUNT

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Amount to Pay',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                            ),
                          ),

                          Text(
                            '₹${total.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Please keep the amount ready at the time of delivery.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // CONTINUE SHOPPING BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).popUntil(
                            (route) => route.isFirst,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark
                          ? AppColors.champagneGold
                          : AppColors.primaryButton,
                      foregroundColor: isDark
                          ? const Color(0xFF171613)
                          : AppColors.primaryButtonText,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'CONTINUE SHOPPING',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.3,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 15,
                      color: accent,
                    ),

                    const SizedBox(width: 7),

                    Flexible(
                      child: Text(
                        'THANK YOU FOR SHOPPING WITH BASIKA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                          color: secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
