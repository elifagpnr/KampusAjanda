import 'package:flutter/material.dart';

/// Uygulamanın teması (renkler, yazı tipleri, buton stilleri).
/// Şimdilik geçici bir tema. Zeynep mockup renkleriyle dolduracak;
/// main.dart bu dosyayı kullandığı için orada bir şey değişmesi gerekmez.
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      );
}
