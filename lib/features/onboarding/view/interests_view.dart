import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/interest_chip.dart';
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

  void _toggle(String interest) {
    setState(() {
      if (!_selected.remove(interest)) _selected.add(interest);
    });
  }

  Future<void> _continue() async {
    final ok = await ref.read(interestsViewModelProvider.notifier).save(_selected);
    if (ok && mounted) context.go(AppRoutes.schedule); // ekran 4 → ekran 5
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = ref.watch(interestsViewModelProvider);
    final loading = state.isLoading;
    final enough = _selected.length >= minInterests;

    return Scaffold(
      body: SafeArea(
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
    );
  }
}
