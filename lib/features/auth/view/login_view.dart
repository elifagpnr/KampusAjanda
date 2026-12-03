import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../viewmodel/auth_validators.dart';
import '../viewmodel/auth_view_model.dart';
import 'auth_widgets.dart';

/// Ekran 02: Giriş (Elif)
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return; // form hatalıysa Firebase'e gitme
    await ref.read(loginViewModelProvider.notifier).login(_email.text, _password.text);
    // Başarılıysa yönlendirmeyi router kendisi yapar (Sana Uygun'a).
  }

  Future<void> _forgotPassword() async {
    final emailError = AuthValidators.email(_email.text);
    final messenger = ScaffoldMessenger.of(context);
    if (emailError != null) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Önce okul e-postanı yaz, sonra "Şifremi unuttum"a bas.')));
      return;
    }
    final ok = await ref.read(loginViewModelProvider.notifier).sendPasswordReset(_email.text);
    if (ok) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Şifre sıfırlama bağlantısı e-postana gönderildi.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = ref.watch(loginViewModelProvider);
    final loading = state.isLoading;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(foregroundColor: Colors.white),
      body: AuthBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              const Center(child: AppLogo(size: 64)),
              const SizedBox(height: 12),
              Text('Giriş Yap',
                  textAlign: TextAlign.center,
                  style: text.headlineSmall?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Okul e-postan ve şifrenle giriş yap',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: Colors.white)),
              const SizedBox(height: 22),
              AuthCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const FieldLabel('Okul e-postası'),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                            hintText: 'ad.soyad@std.yildiz.edu.tr'),
                        validator: AuthValidators.email,
                      ),
                      const SizedBox(height: 14),
                      const FieldLabel('Şifre'),
                      PasswordField(
                        controller: _password,
                        validator: (v) =>
                            (v ?? '').isEmpty ? 'Şifreni gir.' : null,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: loading ? null : _forgotPassword,
                          child: const Text('Şifremi unuttum'),
                        ),
                      ),
                      if (state.hasError) ErrorText(state.error.toString()),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: loading ? null : _submit,
                        child: loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5))
                            : const Text('Giriş Yap'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Hesabın yok mu?',
                      style: text.bodyMedium?.copyWith(color: Colors.white)),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => context.pushReplacement(AppRoutes.register),
                    child: const Text('Kayıt ol'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
