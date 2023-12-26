import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:legacy_workshop/constants.dart';

TextFormField textFormField(
    {FocusNode? focusNode,
    bool autofocus = false,
    TextEditingController? controller,
    Function(String)? onChanged,
    Function()? onEditingComplete,
    String? hintText,
    Function()? onTap,
    Color? borderColor,
    int? minLines,
    int? maxLines,
    Widget? suffixIcon,
    AutovalidateMode? autovalidateMode,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters}) {
  return TextFormField(
    autovalidateMode: autovalidateMode,
    autofocus: autofocus,
    focusNode: focusNode,
    controller: controller,
    onChanged: onChanged,
    minLines: minLines,
    maxLines: maxLines,
    onTap: onTap,
    onEditingComplete: onEditingComplete,
    decoration: InputDecoration(
      hintText: hintText,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderSide: BorderSide(
          color: borderColor ?? greyLight,
        ),
      ),
    ),
    inputFormatters: inputFormatters,
    validator: validator,
  );
}
