import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double widthValue;
  final double heightValue;
  final Color? borderColor;
  final String? url;
  final Color? customBackgroundColor;
  final Color? textColor;
  const MyButton({
    super.key,
    required this.widthValue,
    required this.heightValue,
    required this.text,
    required this.onPressed,
    this.borderColor,
    this.url,
    this.customBackgroundColor,
    this.textColor,
  });
  @override
  Widget build(BuildContext context) {

    final backgroundColor = customBackgroundColor ?? Theme.of(context).scaffoldBackgroundColor;

    final buttonStyle = ButtonStyle(
      backgroundColor: WidgetStateProperty.all(backgroundColor),
      side: borderColor != null 
        ? WidgetStateProperty.all(BorderSide(color: borderColor!, width: 1)) 
        : null,
    );

    return SizedBox(
      width: widthValue,
      height: heightValue,
      child: ElevatedButton(
        style: buttonStyle,
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if(url != null)
              Image.asset(url!, width: 50, height: 50),
            if(url != null) SizedBox(width: 10),
            Text(text, style:TextStyle(
              color: textColor,
            )),
          ],
        ),
      ),
    );
  }
}
