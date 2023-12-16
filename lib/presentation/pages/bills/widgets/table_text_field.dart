import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

Widget tableTextField({
  required TextEditingController controller,
  Function(String)? onChanged,
  Function()? onEditingComplete,
  bool isReadOnly = false,
}) {
  return TableCell(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: TextFormField(
        readOnly: isReadOnly,
        controller: controller,
        onChanged: onChanged,
        onEditingComplete: onEditingComplete,
        decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 8),
            border: InputBorder.none,
            fillColor: bgColor,
            filled: true),
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    ),
  );
}
