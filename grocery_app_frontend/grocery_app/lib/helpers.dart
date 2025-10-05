import 'package:flutter/material.dart';

// Custom Page Route for a slide-in animation
class SlideRightRoute extends PageRouteBuilder {
  final Widget page;
  SlideRightRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0), // Slide from the right
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
      );
}
