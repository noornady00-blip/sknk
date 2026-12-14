import 'package:flutter/material.dart';

class SknkPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SknkPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 500),
          reverseTransitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SknkPageTransitionsBuilder.buildRtlTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              child: child,
            );
          },
        );
}

class SknkPageTransitionsBuilder extends PageTransitionsBuilder {
  const SknkPageTransitionsBuilder();

  static Widget buildRtlTransition({
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
    required Widget child,
  }) {
    // Primary transition: entering page glides gracefully towards the RIGHT (starts from left -0.25 to 0)
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    final slideInAnimation = Tween<Offset>(
      begin: const Offset(-0.25, 0.0),
      end: Offset.zero,
    ).animate(curvedAnimation);

    final scaleInAnimation = Tween<double>(
      begin: 0.98,
      end: 1.0,
    ).animate(curvedAnimation);

    final fadeInAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(curvedAnimation);

    // Secondary transition: exiting page also moves towards the right (+0.10) with subtle fade
    final secondaryCurved = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    final secondarySlideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0.10, 0.0),
    ).animate(secondaryCurved);

    final secondaryFadeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.88,
    ).animate(secondaryCurved);

    return SlideTransition(
      position: secondarySlideAnimation,
      child: FadeTransition(
        opacity: secondaryFadeAnimation,
        child: SlideTransition(
          position: slideInAnimation,
          child: ScaleTransition(
            scale: scaleInAnimation,
            child: FadeTransition(
              opacity: fadeInAnimation,
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(-4, 0),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return buildRtlTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}
