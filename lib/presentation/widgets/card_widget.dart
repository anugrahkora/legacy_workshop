import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

class CardWidget extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  const CardWidget(
      {super.key,
      required this.child,
      this.color,
      this.padding,
      this.margin,
      this.height,
      this.width});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      width: width,
      height: height,
      duration: const Duration(milliseconds: 300),
      padding: padding ?? const EdgeInsets.all(16.0),
      margin: margin?? const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: color ?? secondaryColor,
        boxShadow: color != null
            ? null
            : [
                BoxShadow(
                  color: shadowColor.withOpacity(0.6),
                  offset: const Offset(16, 8),
                  blurRadius: 28,
                  spreadRadius: 10,
                ),
              ],
        borderRadius: const BorderRadius.all(
          Radius.circular(15),
        ),
      ),
      child: child,
    );
  }
}
