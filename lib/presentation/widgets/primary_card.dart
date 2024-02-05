import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

class PrimaryCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double? height;
  final double? width;
  const PrimaryCard(
      {super.key, required this.child, this.color, this.height, this.width});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: height ?? MediaQuery.of(context).size.width * 0.1,
        width: width ?? MediaQuery.of(context).size.width * 0.1,
        margin: const EdgeInsets.symmetric(horizontal: 8.0),
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
            color: color ?? primaryColor,
            // boxShadow: [
            //   BoxShadow(
            //     color: shadowColor.withOpacity(0.6),
            //     offset: const Offset(16, 8),
            //     blurRadius: 28,
            //     spreadRadius: 10,
            //   ),
            // ],
            borderRadius: const BorderRadius.all(Radius.circular(15))),
        child: Center(
          child: child,
        ));
  }
}
