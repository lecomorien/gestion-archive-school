import 'package:flutter/material.dart';
import 'package:gestion_archive/core/theme.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  final double? width;
  final double? height;
  final bool hasError;
  final Function(bool)? onObscureTextChanged;
  final bool? enabled;

  const CustomTextField({
    super.key,
    this.label,
    required this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.height,
    this.width,
    this.hasError = false,
    this.onObscureTextChanged,
    this.enabled,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: SizedBox(
        width: widget.width,
        height: 40,
        child: TextFormField(
          controller: widget.controller,
          obscureText: _isObscured,
          keyboardType: widget.keyboardType ?? TextInputType.text,

          validator: widget.validator,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            labelText: widget.label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            prefixIcon:
                widget.prefixIcon != null ? Icon(widget.prefixIcon) : null,
            suffixIcon:
                widget.obscureText
                    ? IconButton(
                      icon: Icon(
                        _isObscured ? Icons.visibility_off : Icons.visibility,
                        color:
                            _isObscured ? Colors.grey : AppColors.primaryColor,
                      ),
                      onPressed: () {
                        setState(() {
                          _isObscured = !_isObscured;
                          if (widget.onObscureTextChanged != null) {
                            widget.onObscureTextChanged!(_isObscured);
                          }
                        });
                      },
                      tooltip:
                          _isObscured
                              ? "Afficher le mot de passe"
                              : "Masquer le mot de passe",
                    )
                    : null,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(
                color:
                    widget.hasError ? AppColors.textRed : AppColors.textBlack,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(
                color:
                    widget.hasError ? AppColors.textRed : AppColors.textBlack,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
