import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Ekran 1-3'te ortak kullanılan parçalar (Elif).

/// Ekran 1-3'ün arka planı: kampüs fotoğrafı + üstünde lacivert katman
/// (yazılar fotoğrafın üstünde de okunabilsin diye, WCAG AA).
/// Fotoğraf: assets/images/kampus.jpg (500 KB'tan küçük).
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1) Fotoğraf: ekranı kaplar, taşan kısmı kesilir.
        Image.asset(
          'assets/images/kampus.jpg',
          fit: BoxFit.cover,
          // Fotoğraf bulunamazsa uygulama çökmesin, düz lacivert görünsün.
          errorBuilder: (context, error, stack) => const ColoredBox(color: AppColors.navy),
        ),
        // 2) Soluk mavi katman: üstte fotoğraf görünür, altta butonlar için koyulaşır.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // Figma'daki 01 ekranıyla aynı: üstte çok soluk, altta tam lacivert.
              colors: [
                AppColors.navy.withValues(alpha: 0.15),
                AppColors.navy.withValues(alpha: 0.55),
                AppColors.navy.withValues(alpha: 0.85),
                AppColors.navy,
              ],
              stops: const [0.0, 0.59, 0.83, 1.0],
            ),
          ),
        ),
        // 3) Ekranın içeriği
        child,
      ],
    );
  }
}

/// Uygulama logosu (Figma'daki ajanda logosu, assets/images/logo.png).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bgPink,
        borderRadius: BorderRadius.circular(size * 0.25),
        // Figma'daki gibi hafif gölge
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.cover,
        // Resim bulunamazsa eski simge görünsün.
        errorBuilder: (context, error, stack) =>
            Icon(Icons.menu_book_rounded, color: AppColors.navy, size: size * 0.55),
      ),
    );
  }
}

/// Formların durduğu beyaz kart.
class AuthCard extends StatelessWidget {
  const AuthCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }
}

/// Alanın üstündeki kalın etiket ("Okul e-postası").
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

/// Şifre alanı: göz simgesiyle göster/gizle.
class PasswordField extends StatefulWidget {
  const PasswordField({super.key, required this.controller, this.hint, this.validator});
  final TextEditingController controller;
  final String? hint;
  final String? Function(String?)? validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      validator: widget.validator,
      decoration: InputDecoration(
        hintText: widget.hint ?? '••••••••',
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Şifreyi göster' : 'Şifreyi gizle',
          icon: Icon(_hidden ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}

/// Firebase'den gelen hata mesajı (şifre alanının altında, kırmızı).
class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.redText),
      ),
    );
  }
}
