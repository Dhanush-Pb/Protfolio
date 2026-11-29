import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const bg = Color(0xFF05060F);
  static const card = Color(0xFF0C0F24);
  static const primary = Color(0xFF6C63FF);
  static const cyan = Color(0xFF00D4FF);
  static const pink = Color(0xFFFF6B9D);
  static const green = Color(0xFF4ADE80);
  static const text = Color(0xFFEDEFFB);
  static const muted = Color(0xFF9AA0C3);
  static const grad = LinearGradient(
    colors: [primary, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class Rx {
  final double w;
  const Rx(this.w);
  factory Rx.of(BuildContext c) => Rx(MediaQuery.sizeOf(c).width);
  bool get mobile => w < 768;
  bool get tablet => w >= 768 && w < 1100;
  bool get desktop => w >= 1100;
  double get pad => mobile ? 20 : (tablet ? 40 : 72);
}

class T {
  static TextStyle display(double size,
          {Color color = C.text, FontWeight w = FontWeight.w700, double? h}) =>
      GoogleFonts.spaceGrotesk(
          fontSize: size,
          fontWeight: w,
          color: color,
          height: h,
          letterSpacing: -0.5);

  static TextStyle body(double size,
          {Color color = C.muted, FontWeight w = FontWeight.w400, double h = 1.6}) =>
      GoogleFonts.inter(fontSize: size, color: color, fontWeight: w, height: h);

  static TextStyle mono(double size, {Color color = C.cyan}) =>
      GoogleFonts.jetBrainsMono(
          fontSize: size, color: color, fontWeight: FontWeight.w500);
}
