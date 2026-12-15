import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../core/widgets/interest_chip.dart';
import '../../events/viewmodel/for_you_view_model.dart';
import '../viewmodel/interests_view_model.dart';

/// Ekran 04: İlgi Alanları (Elif)
/// Öğrenci en az 3 alan seçer, "Devam Et" Firestore'a kaydeder ve ekran 5'e geçer.
class InterestsView extends ConsumerStatefulWidget {
  const InterestsView({super.key});

  @override
  ConsumerState<InterestsView> createState() => _InterestsViewState();
}

class _InterestsViewState extends ConsumerState<InterestsView> {
  // Seçili alanlar sadece bu ekranda lazım, o yüzden ekranın kendi durumunda tutuluyor.
  final _selected = <String>{};
  bool _loadedOnce = false; // kayıtlı ilgi alanları sadece ilk açılışta seçili gelir

  void _toggle(String interest) {
    setState(() {
      if (!_selected.remove(interest)) _selected.add(interest);
    });
  }

  Future<void> _continue() async {
    final ok = await ref.read(interestsViewModelProvider.notifier).save(_selected);
    if (!ok || !mounted) return;
    // Profil'den açıldıysa geri dön, kayıttan geldiyse ders programına (5) geç.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.schedule);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = ref.watch(interestsViewModelProvider);
    final loading = state.isLoading;

    // Daha önce kaydedilmiş ilgi alanları varsa (Profil'den düzenleme) seçili gelsin.
    final profile = ref.watch(userProfileProvider).valueOrNull;
    if (!_loadedOnce && profile != null) {
      _loadedOnce = true;
      _selected.addAll(profile.interests);
    }
    final enough = _selected.length >= minInterests;

    return Scaffold(
      // Mockup'taki pembe → mavi arka plan
      body: GradientBackground(
        child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Adım çubuğu: 2 adımın 1.'si
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 0.5,
                  minHeight: 6,
                  color: AppColors.navy,
                  backgroundColor: AppColors.pink,
                ),
              ),
              const SizedBox(height: 8),
              Text('Adım 1 / 2',
                  style: text.labelLarge?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 40),
              Text('Neler ilgini çeker?',
                  style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Etkinlikleri sana göre sıralamak için en az $minInterests alan seç.',
                  style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              // Çipler ekrana sığmazsa kaydırılabilir (küçük telefon / yatay ekran).
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      for (final interest in allInterests)
                        InterestChip(
                          label: interest,
                          selected: _selected.contains(interest),
                          onTap: () => _toggle(interest),
                        ),
                    ],
                  ),
                ),
              ),
              Center(
                child: Text(
                  enough
                      ? '${_selected.length} alan seçildi'
                      : 'En az $minInterests alan seç (${_selected.length}/$minInterests)',
                  style: text.bodyMedium?.copyWith(color: AppColors.navy),
                ),
              ),
              if (state.hasError)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('Kaydedilemedi. İnternetini kontrol edip tekrar dene.',
                        style: text.bodySmall?.copyWith(color: AppColors.redText)),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  // 3'ten az seçiliyse ya da kaydediliyorsa buton pasif.
                  onPressed: enough && !loading ? _continue : null,
                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('Devam Et'),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
