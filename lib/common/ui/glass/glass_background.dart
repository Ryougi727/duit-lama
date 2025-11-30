// lib/common/ui/glass/glass_background.dart
import 'package:flutter/material.dart';

class GlassBackground extends StatelessWidget {
  final Widget child;

  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient dasar
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF1B1F3B),
                Color(0xFF0F1322),
                Color(0xFF2A003E),
                Color(0xFF000000),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        // Glow / light spot 1 (menggunakan boxShadow — bukan blurRadius secara langsung)
        Positioned(
          top: -120,
          left: -60,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.purpleAccent.withOpacity(0.12),
              boxShadow: [
                BoxShadow(
                  color: Colors.purpleAccent.withOpacity(0.28),
                  blurRadius: 100,
                  spreadRadius: 40,
                  offset: Offset(0, 0),
                ),
              ],
            ),
          ),
        ),

        // Glow / light spot 2 (secondary)
        Positioned(
          bottom: -100,
          right: -50,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blueAccent.withOpacity(0.08),
              boxShadow: [
                BoxShadow(
                  color: Colors.blueAccent.withOpacity(0.18),
                  blurRadius: 80,
                  spreadRadius: 30,
                  offset: Offset(0, 0),
                ),
              ],
            ),
          ),
        ),

        // Child content di atas background/glow
        child,
      ],
    );
  }
}