import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:legacy_workshop/constants.dart';

Widget tableTextField({
  required TextEditingController controller,
  Function(String)? onChanged,
  Function()? onEditingComplete,
  bool isReadOnly = false,
  TextAlign textAlign = TextAlign.start,
  List<TextInputFormatter>? inputFormatters,
}) {
  return TableCell(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: TextFormField(
        readOnly: isReadOnly,
        controller: controller,
        onChanged: onChanged,
        textAlign: textAlign,
        inputFormatters: inputFormatters,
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
