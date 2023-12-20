import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

TextFormField textFormField(
    {TextEditingController? controller,
    Function(String)? onChanged,
    String? hintText,
    Function()? onTap,
    Color? borderColor,
    Widget? suffixIcon,
    String? Function(String?)? validator}) {
  return TextFormField(
    controller: controller,
    onChanged: onChanged,
    onTap: onTap,
    decoration: InputDecoration(
      hintText: hintText,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderSide: BorderSide(
          color: borderColor ?? greyLight,
        ),
      ),
    ),
    validator: validator,
  );
}
