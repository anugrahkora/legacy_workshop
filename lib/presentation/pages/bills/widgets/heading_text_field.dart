import 'package:flutter/material.dart';

Row headingTextField(
    {required String label,
    required String hintText,
    required TextEditingController controller,
    Function(String)? onChanged,
    bool isReadOnly=false,
    Function()? onEditingComplete}) {
  return Row(
    children: [
      const SizedBox(
        width: 8.0,
      ),
      SizedBox(
        width: 72.0,
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextFormField(
            readOnly: isReadOnly,
            controller: controller,
            onChanged: onChanged,
            onEditingComplete: onEditingComplete,
            decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                border: const OutlineInputBorder(),
                hintText: hintText),
          ),
        ),
      ),
    ],
  );
}
