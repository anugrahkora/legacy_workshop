import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:legacy_workshop/constants.dart';

TextFormField textFormField({
  FocusNode? focusNode,
  bool autofocus = false,
  TextEditingController? controller,
  Function(String)? onChanged,
  Function()? onEditingComplete,
  String? hintText,
  Function()? onTap,
  Color? borderColor,
  Color? fillColor,
  bool? isFilled,
  int minLines = 1,
  int maxLines = 1,
  Widget? suffixIcon,
  bool isReadOnly = false,
  AutovalidateMode? autovalidateMode,
  String? Function(String?)? validator,
  List<TextInputFormatter>? inputFormatters,
  bool obscureText = false,
  TextStyle? hintStyle,
  TextStyle? style,
}) {
  return TextFormField(
    readOnly: isReadOnly,
    autovalidateMode: autovalidateMode,
    autofocus: autofocus,
    focusNode: focusNode,
    controller: controller,
    onChanged: onChanged,
    minLines: minLines,
    maxLines: maxLines,
    onTap: onTap,
    obscureText: obscureText,
    style: style,
    textInputAction: TextInputAction.next,
    onEditingComplete: onEditingComplete,
    cursorColor: appRed,
    decoration: InputDecoration(
      hintText: hintText,
      hintStyle: hintStyle,
      suffixIcon: suffixIcon,
      fillColor: fillColor,
      filled: isFilled,
      border: const OutlineInputBorder(),
      focusedBorder:
          const OutlineInputBorder(borderSide: BorderSide(color: appWhite)),
      enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: appGrey)
          // enabledBorder: const OutlineInputBorder(borderSide: BorderSide.none),
          ),
    ),
    inputFormatters: inputFormatters,
    validator: validator,
  );
}
