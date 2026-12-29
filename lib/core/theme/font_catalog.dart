import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FontOption {
  final String key;
  final String label;
  const FontOption(this.key, this.label);
}

const List<FontOption> kFontOptions = [
  FontOption('vazirmatn', 'وزیرمتن'),
  FontOption('notoNaskh', 'نسخ عربی'),
  FontOption('amiri', 'امیری'),
  FontOption('markazi', 'مرکزی'),
  FontOption('lalezar', 'لاله‌زار'),
  FontOption('system', 'پیش‌فرض سیستم'),
];

TextTheme applyFontToTextTheme(TextTheme base, String key) {
  try {
    switch (key) {
      case 'vazirmatn':
        return GoogleFonts.vazirmatnTextTheme(base);
      case 'notoNaskh':
        return GoogleFonts.notoNaskhArabicTextTheme(base);
      case 'amiri':
        return GoogleFonts.amiriTextTheme(base);
      case 'markazi':
        return GoogleFonts.markaziTextTextTheme(base);
      case 'lalezar':
        return GoogleFonts.lalezarTextTheme(base);
      default:
        return base;
    }
  } catch (_) {
    return base;
  }
}

TextStyle readerTextStyle(
  String key, {
  required double fontSize,
  required double height,
  required Color color,
  FontWeight weight = FontWeight.w400,
}) {
  try {
    switch (key) {
      case 'vazirmatn':
        return GoogleFonts.vazirmatn(
            fontSize: fontSize, height: height, color: color, fontWeight: weight);
      case 'notoNaskh':
        return GoogleFonts.notoNaskhArabic(
            fontSize: fontSize, height: height, color: color, fontWeight: weight);
      case 'amiri':
        return GoogleFonts.amiri(
            fontSize: fontSize, height: height, color: color, fontWeight: weight);
      case 'markazi':
        return GoogleFonts.markaziText(
            fontSize: fontSize, height: height, color: color, fontWeight: weight);
      case 'lalezar':
        return GoogleFonts.lalezar(
            fontSize: fontSize, height: height, color: color, fontWeight: weight);
      default:
        return TextStyle(
            fontSize: fontSize, height: height, color: color, fontWeight: weight);
    }
  } catch (_) {
    return TextStyle(
        fontSize: fontSize, height: height, color: color, fontWeight: weight);
  }
}
