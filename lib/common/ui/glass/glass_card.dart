import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'glass_container.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double opacity;
  final double blur;
  final double borderRadius;
  final Color borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.opacity = 0.12,
    this.blur = 18,
    required this.borderRadius,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: padding,
      opacity: opacity,
      blur: blur,
      borderRadius: borderRadius,
      borderColor: borderColor,
      child: child,
    );
  }
}