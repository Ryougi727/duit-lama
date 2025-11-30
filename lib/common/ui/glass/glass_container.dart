import 'dart:ui';
import 'package:flutter/material.dart';
import 'glass_effects.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double blur;
  final double opacity;
  final bool border;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.blur = 20,
    this.opacity = 0.12,
    this.border = true, required double borderRadius, required Color borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: GlassEffects.glassDecoration(
            blur: blur,
            opacity: opacity,
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}
