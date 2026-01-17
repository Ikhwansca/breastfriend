import 'package:flutter/material.dart';
import 'dart:math';

class RotationYTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;

  const RotationYTransition({Key? key, required this.child, required this.animation}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double value = animation.value * pi;
        final bool isFlipped = value >= pi / 2;

        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)  // Perspective effect
            ..rotateY(value),
          alignment: Alignment.center,
          child: isFlipped
              ? Transform(
            transform: Matrix4.rotationY(pi),
            alignment: Alignment.center,
            child: child,
          )
              : child,
        );
      },
      child: child,
    );
  }
}
