import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Ekran 1-3'te ortak kullanılan parçalar (Elif).

/// Lacivert zemin. Mockup'taki kampüs fotoğrafı eklenince buraya
/// DecorationImage + lacivert katman olarak konacak.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A5274), AppColors.navy],
        ),
      ),
      child: SizedBox.expand(child: child),
    );
  }
}

/// Uygulama simgesi: pembe kare içinde ajanda.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.bgPink,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Icon(Icons.menu_book_rounded, color: AppColors.navy, size: size * 0.55),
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
