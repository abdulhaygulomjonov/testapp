import 'package:flutter/material.dart';
import 'native_channel.dart';

/// Eski `A_.bar(...)` / `winBg` — status va navigatsiya paneli ranglari.
class SystemBars {
  static String _hex(Color c) {
    String h(int v) => v.toRadixString(16).padLeft(2, '0');
    // ignore: deprecated_member_use
    final r = c.red, g = c.green, b = c.blue;
    return '#${h(r)}${h(g)}${h(b)}'.toUpperCase();
  }

  static bool _isLight(Color c) {
    // ignore: deprecated_member_use
    final r = c.red, g = c.green, b = c.blue;
    return (0.299 * r + 0.587 * g + 0.114 * b) > 150;
  }

  static int? _last;

  static Future<void> apply(NativeChannel native, Color bg) async {
    // ignore: deprecated_member_use
    final key = bg.value;
    if (_last == key) return; // bir xil rang uchun native'ni qayta chaqirmaymiz
    _last = key;
    final light = _isLight(bg);
    // ignore: deprecated_member_use
    final r = bg.red, g = bg.green, b = bg.blue;
    await native.bar(top: _hex(bg), topLight: light, bot: _hex(bg), botLight: light);
    await native.winBg('rgb($r,$g,$b)');
  }
}
