import 'package:flutter/material.dart';

/// Uygulamanın bütün renkleri tek yerde (1_design_justification.pdf, bölüm 4).
/// Ekranlarda renk kodu yazmayın; AppColors.navy gibi buradan kullanın.
class AppColors {
  AppColors._();

  static const navy = Color(0xFF12284A); // başlıklar, ana butonlar, seçili sekme, pembe üstü yazı
  static const pink = Color(0xFFD0B5BB); // karşılama ekranı ana butonu, vurgular

  // Ekran arka planı geçişi (yukarıdan aşağıya)
  static const bgPink = Color(0xFFF3DDE2);
  static const bgPinkLight = Color(0xFFF8EEF1);
  static const bgBlue = Color(0xFFE8EEF8);

  static const card = Color(0xFFFFFFFF); // kartlar, formlar, alt pencereler
  static const border = Color(0xFFD4D4D4); // kenarlıklar, ayırıcılar, pasif ikonlar
  static const textSecondary = Color(0xFF5F5F5F); // ikincil yazı (WCAG AA'yı geçer)

  // Durum rozetleri: yazı / arka plan
  static const greenText = Color(0xFF17703A);
  static const greenBg = Color(0xFFE6F4EA);
  static const yellowText = Color(0xFF8A5A00);
  static const yellowBg = Color(0xFFFFF4D6);
  static const redText = Color(0xFFC62828);
  static const redBg = Color(0xFFFDECEC);

  static const offlineBanner = Color(0xFFFBA7A7); // 06.1 internetsiz uyarı bandı
}
