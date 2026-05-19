import 'package:flutter/material.dart';
import 'package:sayyr/utils/theme_utils.dart';
import '../theme/app_colors.dart';

class CustomInputField extends StatefulWidget {
  final String label;
  final bool isPassword;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;
  final String? hintText;
  final bool hasError;
  final dynamic suffixIcon; // Can be IconData or Widget
  final Color? suffixIconColor;
  final Function(String)? onChanged;
  final Widget? suffixWidget;  // Add support for custom suffix widget
  final String? helperText;    // Add support for helper text
  final Color? helperTextColor; // Add support for helper text color

  const CustomInputField({
    super.key,
    required this.label,
    this.isPassword = false,
    required this.controller,
    this.validator,
    this.prefixIcon,
    this.hintText,
    this.hasError = false,
    this.suffixIcon,
    this.suffixIconColor,
    this.onChanged,
    this.suffixWidget,  // New property
    this.helperText,    // New property
    this.helperTextColor, // New property
  });

  @override
  State<CustomInputField> createState() => _CustomInputFieldState();
}

class _CustomInputFieldState extends State<CustomInputField> {
  bool _obscureText = true;
  
  static InputBorder _buildBorder(double radius, {Color? color, double width = 1.0}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: color != null ? BorderSide(color: color, width: width) : BorderSide.none,
    );
  }

  TextDirection _getTextDirection(String text) {
    if (text.isEmpty) return TextDirection.ltr;
    
    // Check if the first character is Arabic
    final firstChar = text.codeUnitAt(0);
    // Arabic Unicode range: 0x0600 to 0x06FF
    if (firstChar >= 0x0600 && firstChar <= 0x06FF) {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }

  @override
  Widget build(BuildContext context) {
    final InputDecoration decoration = InputDecoration(
      labelText: widget.label,
      hintText: widget.hintText,
      prefixIcon: widget.prefixIcon != null
          ? Icon(widget.prefixIcon, color: Theme.of(context).iconTheme.color)
          : null,
      suffixIcon: _buildSuffixIcon(),
      fillColor: ThemeUtils.getCardColor(context),
      filled: true,
      border: _buildBorder(12),
      enabledBorder: _buildBorder(
        12,
        color: widget.hasError ? Colors.red : ThemeUtils.getBorderColor(context),
        width: widget.hasError ? 2.0 : 1.0,
      ),
      focusedBorder: _buildBorder(
        12,
        color: widget.hasError ? Colors.red : AppColors.primaryColor,
        width: 2.0,
      ),
      errorBorder: _buildBorder(12, color: Colors.red),
      focusedErrorBorder: _buildBorder(12, color: Colors.red, width: 2),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: TextStyle(
        color: widget.hasError ? Colors.red : ThemeUtils.getSecondaryTextColor(context),
        fontSize: 16,
      ),
      hintStyle: TextStyle(
        color: ThemeUtils.getSecondaryTextColor(context).withAlpha(128),
        fontSize: 14,
      ),
      helperText: widget.helperText,
      helperStyle: TextStyle(
        color: widget.helperTextColor ?? Theme.of(context).textTheme.bodySmall?.color,
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: widget.controller,
        obscureText: widget.isPassword ? _obscureText : false,
        validator: widget.validator,
        onChanged: (value) {
          setState(() {}); // Rebuild to update text direction
          widget.onChanged?.call(value);
        },
        decoration: decoration,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodyLarge?.color,
          fontSize: 16,
        ),
        textDirection: _getTextDirection(widget.controller.text),
      ),
    );
  }

  Widget? _buildSuffixIcon() {
    // If it's a password field, show the toggle button
    if (widget.isPassword) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: ThemeUtils.getSecondaryTextColor(context),
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    }
    
    // If there's a custom suffix icon
    if (widget.suffixIcon != null) {
      // If the suffix is a widget (like CircularProgressIndicator)
      if (widget.suffixIcon is Widget) {
        return widget.suffixIcon as Widget;
      }
      // If the suffix is an IconData
      else if (widget.suffixIcon is IconData) {
        return Icon(
          widget.suffixIcon as IconData,
          color: widget.suffixIconColor ?? ThemeUtils.getSecondaryTextColor(context),
        );
      }
    }
    
    // If there's a custom suffix widget
    if (widget.suffixWidget != null) {
      return widget.suffixWidget;
    }
    
    return null;
  }
}
