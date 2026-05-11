import 'package:flutter/material.dart';

class C {
  // backgrounds
  static const bg      = Color(0xFF080808);
  static const surface = Color(0xFF111111);
  static const card    = Color(0xFF161616);
  static const border  = Color(0xFF252525);
  static const borderLit = Color(0xFF333333);

  // brand
  static const green   = Color(0xFF00FF87);
  static const greenBg = Color(0x1A00FF87);
  static const greenDim= Color(0xFF00C853);

  // timer states
  static const timerGreen  = Color(0xFF1DB954);
  static const timerYellow = Color(0xFFFFD60A);
  static const timerOrange = Color(0xFFFF6B00);
  static const timerRed    = Color(0xFFFF2D2D);

  // text
  static const white  = Color(0xFFFFFFFF);
  static const g1     = Color(0xFFAAAAAA);
  static const g2     = Color(0xFF666666);
  static const g3     = Color(0xFF2E2E2E);

  static const black  = Color(0xFF000000);
}

class AppTheme {
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: C.bg,
    fontFamily: 'Helvetica',
    colorScheme: const ColorScheme.dark(primary: C.green, surface: C.surface),
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(color: C.white, fontSize: 17, fontWeight: FontWeight.w800),
      iconTheme: IconThemeData(color: C.white, size: 22),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.green, width: 1.5)),
      hintStyle: const TextStyle(color: C.g2, fontSize: 15),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: C.surface,
      selectedItemColor: C.green,
      unselectedItemColor: C.g2,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontSize: 10),
    ),
  );
}