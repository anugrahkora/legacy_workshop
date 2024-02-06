import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

class AppDropdownInput<T> extends StatelessWidget {
  final String? hintText;
  final List<T> options;
  final FocusNode? focusNode;
  final T value;
  final Color? fillColor;
  final TextStyle? labelStyle;
  final String Function(T) getLabel;
  final void Function(T?)? onChanged;
  final Color? iconEnabledColor;
  final TextStyle? style;
  final Color? dropdownColor;
  const AppDropdownInput({
    super.key,
    this.hintText,
    this.focusNode,
    this.options = const [],
    this.fillColor = appGreyLight,
    this.labelStyle,
    required this.getLabel,
    this.iconEnabledColor,
    required this.value,
    required this.onChanged,
    this.style,
    this.dropdownColor,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      builder: (FormFieldState<T> state) {
        return InputDecorator(
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelText: hintText,
            labelStyle: labelStyle,

            // contentPadding: const EdgeInsets.only(left: 4),
            fillColor: fillColor,
            filled: true,
            hoverColor: appGrey,
            border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(5.0)),
          ),
          isEmpty: value == null || value == '',
          child: Theme(
            data: Theme.of(context).copyWith(disabledColor: appWhite),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                focusNode: focusNode,
                value: value,
                isExpanded: false,
                iconEnabledColor: iconEnabledColor,
                isDense: true,
                style: style,
                dropdownColor: dropdownColor,
                onChanged: onChanged,
                items: options.map((T value) {
                  return DropdownMenuItem<T>(
                    value: value,
                    child: Text(getLabel(value)),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}
