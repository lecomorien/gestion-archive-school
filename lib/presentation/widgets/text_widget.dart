import 'package:flutter/material.dart';

class MyText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final Color color;

  const MyText({super.key, 
    required this.text,
    this.style,
    this.textAlign = TextAlign.center,
    this.color = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style:
          style ??
          Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
      textAlign: textAlign,
    );
  }
}
