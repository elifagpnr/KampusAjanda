import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../viewmodel/auth_validators.dart';
import '../viewmodel/auth_view_model.dart';
import 'auth_widgets.dart';

/// Ekran 03: Kayıt Ol (Elif)
class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key});

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _accepted = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formOk = _formKey.currentState!.validate();
    setState(() => _showTermsError = !_accepted);
    if (!formOk || !_accepted) return;
    // Router'ı kayıttan ÖNCE alıyoruz: hesap açılınca ekran kapanabiliyor,
    // ama router hâlâ çalıştığı için yine ekran 4'e geçebiliyoruz.
    final router = GoRouter.of(context);
    final ok = await ref
        .read(registerViewModelProvider.notifier)
        .register(_name.text, _email.text, _password.text);
    if (ok) router.go(AppRoutes.interests); // kayıt → ekran 4
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = ref.watch(registerViewModelProvider);
    final loading = state.isLoading;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        foregroundColor: Colors.white,
        // Ekrana "go" ile gelindiği için geri oku kendimiz ekliyoruz.
        leading: BackButton(onPressed: () => context.go(AppRoutes.welcome)),
),
      body: AuthBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              Text('Hesap Oluştur',
                  style: text.headlineSmall?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              AuthCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const FieldLabel('Ad Soyad'),
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(hintText: 'Ayşe Yılmaz'),
                        validator: AuthValidators.name,
                      ),
                      const SizedBox(height: 14),
                      const FieldLabel('Okul e-postası'),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                            hintText: 'ad.soyad@std.yildiz.edu.tr'),
                        validator: AuthValidators.email,
                      ),
                      const SizedBox(height: 14),
                      const FieldLabel('Şifre'),
                      PasswordField(
                        controller: _password,
                        hint: 'En az 8 karakter',
                        validator: AuthValidators.password,
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        value: _accepted,
                        onChanged: (v) => setState(() {
                          _accepted = v ?? false;
                          if (_accepted) _showTermsError = false;
                        }),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: Text('Kullanım koşullarını kabul ediyorum',
                            style: text.bodySmall),
                      ),
                      if (_showTermsError)
                        const ErrorText('Devam etmek için koşulları kabul etmelisin.'),
                      if (state.hasError) ErrorText(state.error.toString()),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: loading ? null : _submit,
                        child: loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5))
                            : const Text('Kayıt Ol'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Kulüp yetkilisi misin? Kayıt olduktan sonra Profil\'den kulübünü etkinleştir.',
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
