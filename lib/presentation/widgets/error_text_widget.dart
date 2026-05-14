import 'package:flutter/material.dart';

class ErrorTextWidget extends StatelessWidget {
  final bool hasError;
  final String? message;

  const ErrorTextWidget({super.key, required this.hasError, required this.message});

  @override
  Widget build(BuildContext context) {
    return hasError && message != null
        ? Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              message!,
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          )
        : SizedBox.shrink();
  }
}