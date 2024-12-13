import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

final BoxDecoration shadowBox = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(10),
  boxShadow: [
    BoxShadow(
      color: Color(0x12000000), // #00000012 in ARGB format (alpha = 0x12)
      offset: Offset(0, 14), // x = 0, y = 14
      blurRadius: 39.4, // Matches the "blur radius" in CSS
      spreadRadius: 0, // Matches the "spread radius" in CSS
    )
  ],
);
