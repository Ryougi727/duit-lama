// lib/common/animations/stagger_list.dart
import 'package:flutter/material.dart';

class StaggerListAnimator extends StatelessWidget {
  final Widget child;
  final int index;

  const StaggerListAnimator({
    super.key,
    required this.child,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final double start = (index * 0.06).clamp(0.0, 0.6);
    final AnimationController controller = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: Navigator.of(context),
    );

    final fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: controller, curve: Interval(start, 1, curve: Curves.easeOut)),
    );

    final slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: Interval(start, 1, curve: Curves.easeOutCubic)),
    );

    controller.forward();

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }
}