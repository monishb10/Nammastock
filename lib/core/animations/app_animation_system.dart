import 'package:flutter/material.dart';

abstract final class AppAnimationDurations {
  static const Duration micro = Duration(milliseconds: 80);
  static const Duration short = Duration(milliseconds: 90);
  static const Duration standard = Duration(milliseconds: 100);
  static const Duration page = Duration(milliseconds: 100);
  static const Duration large = Duration(milliseconds: 120);
}

abstract final class AppAnimationCurves {
  static const Curve ease = Curves.easeOutCubic;
  static const Curve out = Curves.easeOut;
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;
  static const Curve inOut = Curves.easeInOutCubic;
}

class AppFadeSlideTransition extends StatelessWidget {
  const AppFadeSlideTransition({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppAnimationDurations.standard,
    this.begin = const Offset(0, 0.05),
    this.curve = AppAnimationCurves.ease,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset begin;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: curve,
      builder: (context, value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset.lerp(begin, Offset.zero, value) ?? Offset.zero,
            child: child,
          ),
        );
      },
    );
  }
}

class AppScaleTransition extends StatelessWidget {
  const AppScaleTransition({
    super.key,
    required this.child,
    this.begin = 0.97,
    this.end = 1,
    this.duration = AppAnimationDurations.micro,
  });

  final Widget child;
  final double begin;
  final double end;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: begin, end: end),
      duration: duration,
      curve: AppAnimationCurves.ease,
      child: child,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
    );
  }
}

class AppAnimations {
  static Duration get dashboardCardDelayMilliseconds => AppAnimationDurations.micro;

  static Widget fadeSlideIn({
    required Widget child,
    Key? key,
    Duration duration = AppAnimationDurations.standard,
    Offset offset = const Offset(0, 0.05),
    Curve curve = AppAnimationCurves.ease,
  }) {
    return AppFadeSlideTransition(
      key: key,
      duration: duration,
      begin: offset,
      curve: curve,
      child: child,
    );
  }
}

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
    return child;
  }
}
