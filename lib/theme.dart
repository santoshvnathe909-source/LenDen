import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ── Colors ────────────────────────────────────────────────────────────────────
const kInk = Color(0xFF1A1209);
const kAmber = Color(0xFFD4870A);
const kAmberDark = Color(0xFFA85C00);
const kAmberLight = Color(0xFFFFB94A);
const kGreen = Color(0xFF2D7A4F);
const kGreenLight = Color(0xFFE6F4ED);
const kRed = Color(0xFFC0392B);
const kRedLight = Color(0xFFFDECEA);
const kCream = Color(0xFFFDF6EC);
const kWarm = Color(0xFFF5E6C8);
const kBorder = Color(0xFFE8D5B0);
const kInkSoft = Color(0xFF5C4A2A);
const kWhite = Colors.white;

// ── Theme ─────────────────────────────────────────────────────────────────────
ThemeData buildTheme() {
  return ThemeData(
    scaffoldBackgroundColor: kCream,
    colorScheme: const ColorScheme.light(
      primary: kAmber,
      secondary: kGreen,
      surface: kWhite,
      error: kRed,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kInk,
      foregroundColor: kWhite,
      elevation: 2,
      titleTextStyle: TextStyle(
        fontFamily: 'Syne',
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: kWhite,
      ),
      iconTheme: IconThemeData(color: kAmberLight),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kWhite,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kBorder, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kBorder, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kAmber, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kAmber,
        foregroundColor: kInk,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kAmber,
      foregroundColor: kInk,
    ),
    fontFamily: 'DMSans',
  );
}

// ── Helpers ───────────────────────────────────────────────────────────────────
String fmtCurrency(double n) {
  final f = NumberFormat('#,##,###', 'en_IN');
  return '₹${f.format(n)}';
}

String fmtDate(String iso) {
  try {
    final d = DateTime.parse(iso);
    return DateFormat('dd MMM yyyy').format(d);
  } catch (_) {
    return iso;
  }
}

String todayIso() => DateTime.now().toIso8601String().substring(0, 10);

String generateId() =>
    DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase();

Map<String, String> productEmojis = {
  'Buffalo Milk': '🐃',
  'Cow Milk': '🐄',
  'Paneer': '🧀',
  'Curd': '🥛',
  'Buttermilk': '🥤',
  'Cheese': '🧀',
};

String emojiFor(String name) => productEmojis[name] ?? '📦';
