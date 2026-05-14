import 'package:flutter/material.dart';

class CustomDropdownWidget<T> extends StatelessWidget {
  final T? value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String Function(T?)? displayValue;
  final String? labelText;
  final bool isLoading;
  final String? errorMessage;
  final Color borderColor;
  final Color errorBorderColor;
  final double borderRadius;

  const CustomDropdownWidget({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.displayValue,
    this.labelText,
    this.isLoading = false,
    this.errorMessage,
    this.borderColor = Colors.grey,
    this.errorBorderColor = Colors.red,
    this.borderRadius = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          errorMessage!,
          style: TextStyle(color: errorBorderColor, fontSize: 12),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Text(
              labelText!,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: DropdownButton<T>(
            value: value,
            underline: const SizedBox(),
            isExpanded: true,
            hint: Text(labelText ?? 'Sélectionner une option'),
            items: items.map((T item) {
              return DropdownMenuItem<T>(
                value: item,
                child: Text(
                  displayValue != null ? displayValue!(item) : item.toString(),
                  style: const TextStyle(fontSize: 14),
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}