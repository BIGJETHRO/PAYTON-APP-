import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payment_app/constants/color_constants.dart';

class FormInput extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String label;
  final String? hintText;
  final bool? readOnly;
  final bool? dropDown;
  final VoidCallback? onTap;
  final void Function(String)? onChanged;

  const FormInput({
    required this.controller,
    required this.label,
    this.validator,
    this.hintText,
    this.readOnly = false,
    this.dropDown = false,
    this.onChanged,
    this.onTap,
  });

  @override
  State<FormInput> createState() => _FormInputState();
}

class _FormInputState extends State<FormInput> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AbsorbPointer(
          absorbing: widget
              .readOnly!, // This ensures the TextFormField doesn't handle taps
          child: TextFormField(
            onChanged: widget.onChanged,
            readOnly: widget.readOnly!,
            controller: widget.controller,
            decoration: InputDecoration(
              labelText: widget.label,
              floatingLabelStyle: TextStyle(color: Color(0xFF646464)),
              fillColor: Colors.white,
              hintText: widget.hintText,
              hintStyle: GoogleFonts.instrumentSans(
                fontSize: 12,
              ),
              suffixIcon: widget.dropDown!
                  ? Icon(
                      Icons.arrow_drop_down,
                      size: 30,
                      color: baseGrey,
                    )
                  : null,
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
