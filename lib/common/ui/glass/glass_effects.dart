import 'package:flutter/material.dart';

class GlassEffects {
  static BoxDecoration glassDecoration({
    double blur = 20,
    double opacity = 0.15,
    bool border = true,
  }) {
    return BoxDecoration(
      color: Colors.white.withOpacity(opacity),
      borderRadius: BorderRadius.circular(20),
      border: border
          ? Border.all(
              color: Colors.white.withOpacity(0.25),
              width: 1.2,
            )
          : null,
      boxShadow: [
        BoxShadow(
          color: Colors.white.withOpacity(0.05),
          blurRadius: 30,
          spreadRadius: -5,
          offset: const Offset(-5, -5),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 30,
          spreadRadius: -5,
          offset: const Offset(5, 5),
        ),
      ],
    );
  }
}
