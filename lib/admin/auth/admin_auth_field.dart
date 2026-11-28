
import 'package:flutter/material.dart';

import '../admin_theme.dart';

class AdminAuthField extends StatefulWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool password;
  final TextInputType keyboard;

  const AdminAuthField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.password = false,
    this.keyboard = TextInputType.text,
  });

  @override
  State<AdminAuthField> createState() => _AdminAuthFieldState();
}

class _AdminAuthFieldState extends State<AdminAuthField> {
  bool _visible = false;

  static const Color gold = Color(0xFFC6A15B);
  static const Color ink = Color(0xFF25221D);
  static const Color muted = Color(0xFF99938A);
  static const Color fieldBg = Color(0xFFFAF8F3);
  static const Color fieldBorder = Color(0xFFE8E0D2);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: TextField(
        controller: widget.controller,
        keyboardType: widget.keyboard,
        obscureText: widget.password && !_visible,
        cursorColor: gold,
        style: const TextStyle(
          color: ink,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
        decoration: InputDecoration(
          labelText: widget.label,

          labelStyle: const TextStyle(
            color: muted,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),

          floatingLabelStyle: const TextStyle(
            color: gold,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),

          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 5, right: 5),
            child: Icon(
              widget.icon,
              color: gold,
              size: 20,
            ),
          ),

          suffixIcon: widget.password
              ? IconButton(
            onPressed: () {
              setState(() {
                _visible = !_visible;
              });
            },
            icon: Icon(
              _visible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: muted,
              size: 19,
            ),
          )
              : null,

          filled: true,
          fillColor: fieldBg,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 20,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: fieldBorder,
            ),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: fieldBorder,
              width: 1,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: gold,
              width: 1.5,
            ),
          ),

          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Colors.redAccent,
            ),
          ),

          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Colors.redAccent,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
