import 'package:flutter/material.dart';

Widget octetField(
  ThemeData theme,
  TextEditingController controller,
  int index, {
  FocusNode? focusNode,
  FocusNode? nextFocusNode,
}) {
  final ValueNotifier<bool> isError = ValueNotifier(false);
  return SizedBox(
    width: 40,
    child: ValueListenableBuilder<bool>(
      valueListenable: isError,
      builder: (context, error, _) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: const TextInputType.numberWithOptions(
              signed: false, decimal: false),
          maxLength: 3,
          textAlign: TextAlign.center,
          onChanged: (val) {
            final number = int.tryParse(val);
            isError.value = number == null || number < 0 || number > 255;

            // Auto-advance when 3 digits are entered
            if (val.length == 3 && nextFocusNode != null) {
              nextFocusNode.requestFocus();
            }
          },
          style: TextStyle(
            color: error ? Colors.red : theme.textTheme.bodyMedium?.color,
          ),
          decoration: InputDecoration(
            counterText: '',
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: error ? Colors.red : theme.dividerColor,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: error ? Colors.red : theme.primaryColor,
                width: 2,
              ),
            ),
          ),
        );
      },
    ),
  );
}