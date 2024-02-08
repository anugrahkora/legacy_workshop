import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';


class AppLoader extends StatelessWidget {
  final double? strokeWidth;
  final double? size;
  final bool useCenter;
  const AppLoader({
    super.key,
    this.strokeWidth,
    this.size,
    this.useCenter = true,
  });

  Widget _loader() {
    return SizedBox(
      width: size ?? 24,
      height: size ?? 24,
      child:const Center(
        child: CircularProgressIndicator(
          color: appRed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return useCenter ? Center(child: _loader()) : _loader();
  }
}
