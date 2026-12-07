import 'package:flutter/material.dart';
import 'app_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData build({
    required Brightness brightness,
    Color? accentOverride,
  }) {
    final baseTokens = brightness == Brightness.dark ? AppTokens.dark : AppTokens.light;
    final tokens = accentOverride != null
        ? baseTokens.copyWith(ac: accentOverride)
        : baseTokens;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.ac,
      onPrimary: tokens.onAc,
      secondary: tokens.gold,
      onSecondary: tokens.onAc,
      error: tokens.rd,
      onError: Colors.white,
      surface: tokens.card,
      onSurface: tokens.tx,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.bg,
      cardColor: tokens.card,
      dividerColor: tokens.bd,
      fontFamily: 'BricolageGrotesque',
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: tokens.tx, fontSize: 15),
        bodyMedium: TextStyle(color: tokens.tx, fontSize: 14),
        bodySmall: TextStyle(color: tokens.mu, fontSize: 12),
        titleLarge: TextStyle(
          color: tokens.tx,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(
          color: tokens.tx,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.bg,
        foregroundColor: tokens.tx,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      extensions: [tokens],
    );
  }

  /// Resolves `auto` theme mode using `dk` (default 19:00) and `lt` (default 06:00)
  /// matching `autoDark()` in `block-01.js` verbatim.
  static bool isAutoDark(String dk, String lt, [DateTime? now]) {
    final n = now ?? DateTime.now();
    final cur = n.hour * 60 + n.minute;
    final a = _parseMinutes(dk);
    final b = _parseMinutes(lt);
    if (a == b) return false;
    return a < b ? (cur >= a && cur < b) : (cur >= a || cur < b);
  }

  static int _parseMinutes(String hhmm) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(hhmm);
    if (m == null) return 0;
    return int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!);
  }
}
