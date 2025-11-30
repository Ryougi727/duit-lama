// lib/common/animations/page_transition.dart
import 'package:flutter/material.dart';

class PageTransition {
  /// Fade + Slide Up (Revolut style)
  static Route to(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final fade = Tween<double>(begin: 0.0, end: 1.0)
            .animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        ));

        final slide = Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ));

        return FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: slide,
            child: child,
          ),
        );
      },
    );
  }
}