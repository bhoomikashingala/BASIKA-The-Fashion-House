
import 'package:flutter/material.dart';

class AdminAuthShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const AdminAuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  static const Color ink = Color(0xFF171717);
  static const Color gold = Color(0xFFC6A15B);
  static const Color paper = Color(0xFFF7F4ED);
  static const Color muted = Color(0xFF888888);
  static const Color borderColor = Color(0xFFECE5D8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 35 : 18,
                  vertical: 28,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1200,
                  ),
                  child: isDesktop
                      ? _desktopLayout()
                      : _mobileLayout(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // DESKTOP LAYOUT

  Widget _desktopLayout() {
    return Container(
      height: 680,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: ink.withOpacity(0.40),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            flex: 10,
            child: _brandPanel(),
          ),
          Expanded(
            flex: 9,
            child: _formPanel(),
          ),
        ],
      ),
    );
  }

  // LEFT BRAND PANEL

  Widget _brandPanel() {
    return Container(
      padding: const EdgeInsets.all(55),
      decoration: const BoxDecoration(
        color: paper,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brandHeader(),

          const SizedBox(height: 75),

          Container(
            height: 3,
            width: 55,
            decoration: BoxDecoration(
              color: gold,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'ELEVATE YOUR\nSTYLE.',
            style: TextStyle(
              color: ink,
              fontSize: 48,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              fontFamily: 'Georgia',
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Welcome to BASIKA.\n'
                'Manage your fashion store with elegance\n'
                'and complete control.',
            style: TextStyle(
              color: muted,
              fontSize: 14,
              height: 1.9,
            ),
          ),

          const SizedBox(height: 45),

          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: gold,
                size: 20,
              ),
              const SizedBox(width: 12),
              const Text(
                'EXCLUSIVE ADMIN ACCESS',
                style: TextStyle(
                  color: ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),

          const SizedBox(height: 65),

          const Text(
            '© BASIKA  •  THE FASHION HOUSE',
            style: TextStyle(
              color: muted,
              fontSize: 10,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // RIGHT FORM PANEL

  Widget _formPanel() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 55,
        vertical: 45,
      ),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 410,
            ),
            child: _formContent(),
          ),
        ),
      ),
    );
  }

  // FORM CONTENT

  Widget _formContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'BASIKA ADMIN PORTAL',
            style: TextStyle(
              color: gold,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
        ),

        const SizedBox(height: 22),

        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 34,
            fontWeight: FontWeight.w700,
            fontFamily: 'Georgia',
          ),
        ),

        const SizedBox(height: 12),

        Text(
          subtitle,
          style: const TextStyle(
            color: muted,
            fontSize: 13,
            height: 1.7,
          ),
        ),

        const SizedBox(height: 35),

        child,
      ],
    );
  }

  // BRAND HEADER

  Widget _brandHeader() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: gold,
              width: 1.3,
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Center(
            child: Text(
              'B',
              style: TextStyle(
                color: gold,
                fontSize: 32,
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        const SizedBox(width: 14),

        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BASIKA',
              style: TextStyle(
                color: ink,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
              ),
            ),

            SizedBox(height: 3),

            Text(
              'THE FASHION HOUSE',
              style: TextStyle(
                color: gold,
                fontSize: 8,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // MOBILE LAYOUT

  Widget _mobileLayout() {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 520,
      ),
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: ink.withOpacity(0.06),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _brandHeader(),

          const SizedBox(height: 42),

          _formContent(),
        ],
      ),
    );
  }
}
