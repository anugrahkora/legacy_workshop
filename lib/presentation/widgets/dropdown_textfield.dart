import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

class AppDropdownInput<T> extends StatelessWidget {
  final String? hintText;
  final List<T> options;
  final FocusNode? focusNode;
  final T value;
  final String Function(T) getLabel;
  final void Function(T?)? onChanged;

  const AppDropdownInput({
    super.key,
    this.hintText,
    this.focusNode,
    this.options = const [],
    required this.getLabel,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      builder: (FormFieldState<T> state) {
        return InputDecorator(
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelText: hintText,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            fillColor: bgColor,
            filled: true,
            hoverColor: Colors.blue,
            border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(5.0)),
          ),
          isEmpty: value == null || value == '',
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              focusNode: focusNode,
              value: value,
              isExpanded: false,
              isDense: true,
              onChanged: onChanged,
              items: options.map((T value) {
                return DropdownMenuItem<T>(
                  value: value,
                  child: Text(getLabel(value)),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
