
import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

Row dashedLine({Color? color}) {
  return Row(
    children: List.generate(
        71,
        (index) => Expanded(
              child: Container(
                color: index % 2 == 0 ? Colors.transparent : color?? appGrey,
                height: 1,
              ),
            )),
  );
}
