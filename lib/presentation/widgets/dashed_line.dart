
import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

Row dashedLine() {
  return Row(
    children: List.generate(
        71,
        (index) => Expanded(
              child: Container(
                color: index % 2 == 0 ? Colors.transparent : appGrey,
                height: 1,
              ),
            )),
  );
}
