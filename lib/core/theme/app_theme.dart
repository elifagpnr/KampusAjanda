import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Uygulamanın teması (Zeynep). main.dart bunu kullanır: theme: AppTheme.light
/// Buradaki ayarlar sayesinde ekranlarda FilledButton, Card, AppBar gibi
/// hazır bileşenler kendiliğinden mockup'taki görünümü alır.
class AppTheme {
  AppTheme._();

  static const _radius = 12.0; // butonlar, giriş kutuları
  static const cardRadius = 16.0; // kartlar

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.navy).copyWith(
      primary: AppColors.navy,
      onPrimary: Colors.white,
      secondary: AppColors.pink,
      onSecondary: AppColors.navy,
      surface: AppColors.card,
      onSurface: AppColors.navy,
      outline: AppColors.border,
      error: AppColors.redText,
    );

    // Inter: başlıklar kalın (w700), ara başlıklar yarı kalın (w600), metin normal (w400)
    final base = GoogleFonts.interTextTheme().apply(
      bodyColor: AppColors.navy,
      displayColor: AppColors.navy,
    );
    final textTheme = base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      bodySmall: base.bodySmall?.copyWith(color: AppColors.textSecondary),
      labelSmall: base.labelSmall?.copyWith(color: AppColors.textSecondary),
    );

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.bgPinkLight,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48), // en az 48 px dokunma alanı
          shape: roundedShape,
          textStyle: textTheme.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: AppColors.navy),
          shape: roundedShape,
          textStyle: textTheme.titleMedium,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        // Uzun hata mesajları ("Sadece @std.yildiz.edu.tr adresleri kabul edilir.")
        // dar ekranlarda "..." ile kesilmesin, gerekirse 2. satıra insin.
        errorMaxLines: 2,
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.bgPink,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelSmall),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border),
    );
  }
}
