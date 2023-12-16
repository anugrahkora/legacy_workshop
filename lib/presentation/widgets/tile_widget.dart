import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/utils/svg_helper.dart';

class TileWidget extends StatelessWidget {
  final void Function()? onTap;
  final String assetName;
  final String label;
  const TileWidget(
      {super.key, this.onTap, required this.assetName, required this.label});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        width: 150,
        decoration: BoxDecoration(
            color: secondaryColor,
            boxShadow: [
              BoxShadow(
                color: shadowColor.withOpacity(0.6),
                offset: const Offset(16, 8),
                blurRadius: 28,
                spreadRadius: 10,
              ),
            ],
            borderRadius: const BorderRadius.all(Radius.circular(15))),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              height: 50,
              width: 50,
              child: SvgHelper.asset(
                assetName,
              ),
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}
