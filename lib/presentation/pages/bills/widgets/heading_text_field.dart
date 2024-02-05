import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:legacy_workshop/constants.dart';

Row headingTextField(
    {required String label,
    FocusNode? focusNode,
    required String hintText,
    required TextEditingController controller,
    Function(String)? onChanged,
    bool isReadOnly = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Function()? onEditingComplete,
    List<TextInputFormatter>? inputFormatters}) {
  return Row(
    children: [
      const SizedBox(
        width: 8.0,
      ),
      SizedBox(
        width: 72.0,
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, color: appWhite),
        ),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextFormField(
            focusNode: focusNode,
            textInputAction: TextInputAction.next,
            readOnly: isReadOnly,
            controller: controller,
            onChanged: onChanged,
            textCapitalization: textCapitalization,
            inputFormatters: inputFormatters,
            onEditingComplete: onEditingComplete,
            style: const TextStyle(color: appGreyLight),
            cursorColor: appRed,
            decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                enabled: true,
                hintStyle: const TextStyle(color: appGreyMedium),
                border: const OutlineInputBorder(),
                focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: appWhite)),
                enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: appGrey)),
                hintText: hintText),
          ),
        ),
      ),
    ],
  );
}
