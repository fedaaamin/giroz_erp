import 'package:flutter/material.dart';

/// Theme-level page transition: fade + horizontal slide.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (route.settings.name == '/') {
      return child;
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(isRtl ? -0.22 : 0.22, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
