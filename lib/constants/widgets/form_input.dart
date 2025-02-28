import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/constants/color_constants.dart';

class FormInput extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String label;
  final String? hintText;
  final bool? readOnly;
  final bool? dropDown;
  final bool? isNumber;
  final bool? isPassword; // New parameter for password field
  final IconData? suffixIcon; // New parameter for custom suffix icon
  final VoidCallback? onTap;
  final void Function(String)? onChanged;

  const FormInput({
    required this.controller,
    required this.label,
    this.validator,
    this.hintText,
    this.readOnly = false,
    this.dropDown = false,
    this.isNumber = false,
    this.isPassword = false, // Default to false
    this.suffixIcon, // Optional suffix icon
    this.onChanged,
    this.onTap,
  });

  @override
  State<FormInput> createState() => _FormInputState();
}

class _FormInputState extends State<FormInput> {
  bool _obscureText = true; // For password visibility toggle

  Widget? _buildSuffixIcon() {
    if (widget.isPassword!) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: Color(0xFF646464),
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    } else if (widget.dropDown!) {
      return Icon(
        Icons.arrow_drop_down,
        size: 30,
        color: baseGrey,
      );
    } else if (widget.suffixIcon != null) {
      return Icon(
        widget.suffixIcon,
        color: Color(0xFF646464),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AbsorbPointer(
          absorbing: widget.readOnly!,
          child: TextFormField(
            onChanged: widget.onChanged,
            readOnly: widget.readOnly!,
            controller: widget.controller,
            obscureText: widget.isPassword! && _obscureText, // Hide text if password field
            keyboardType: widget.isNumber!
                ? TextInputType.numberWithOptions(decimal: true)
                : (widget.isPassword! ? TextInputType.visiblePassword : TextInputType.text),
            inputFormatters: widget.isNumber!
                ? [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$')),
            ]
                : null,
            decoration: InputDecoration(
              labelText: widget.label,
              floatingLabelStyle: TextStyle(color: Color(0xFF646464)),
              fillColor: Colors.white,
              hintText: widget.hintText,
              hintStyle: GoogleFonts.instrumentSans(
                fontSize: 12,
              ),
              suffixIcon: _buildSuffixIcon(),
              filled: true,
              contentPadding:
              EdgeInsets.symmetric(horizontal: 16.0 * 1.5, vertical: 16.0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF646464), width: 0.5),
                borderRadius: BorderRadius.all(Radius.circular(5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF646464), width: 1.0),
                borderRadius: BorderRadius.all(Radius.circular(5)),
              ),
            ),
            validator: widget.validator,
          ),
        ),
      ),
    );
  }
}