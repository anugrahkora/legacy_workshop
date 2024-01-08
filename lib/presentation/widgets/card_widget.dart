import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

class CardWidget extends StatelessWidget {
  final Widget child;
  final Color? color;
  const CardWidget({super.key, required this.child, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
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
