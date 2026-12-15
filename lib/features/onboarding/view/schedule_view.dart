import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_background.dart';
import '../repository/schedule_providers.dart';
import '../viewmodel/schedule_view_model.dart';

/// Ekran 05: Ders Programım (Elif)
/// Öğrenci ders saatlerine dokunur; "Kaydet ve Başla" Hive + Firestore'a kaydeder
/// ve Sana Uygun'a (6) geçer. Ders yoksa hiç seçmeden de devam edilebilir.
class ScheduleView extends ConsumerStatefulWidget {
  const ScheduleView({super.key});

  @override
  ConsumerState<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends ConsumerState<ScheduleView> {
  // Boş hücre: mockup'taki açık gri (arka plan geçişinin üstünde de görünsün diye yarı saydam)
  static final _emptyCell = AppColors.border.withValues(alpha: 0.5);

  final _selected = <Cell>{};
  bool _loadedOnce = false; // kayıtlı program sadece ilk açılışta ızgaraya konur

  void _toggle(Cell cell) {
    setState(() {
      if (!_selected.remove(cell)) _selected.add(cell);
    });
  }

  Future<void> _save() async {
    final ok = await ref.read(scheduleViewModelProvider.notifier).save(_selected);
    if (!ok || !mounted) return;
    // Profil'den açıldıysa geri dön, kayıttan geldiyse Sana Uygun'a (6) geç.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.forYou);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = ref.watch(scheduleViewModelProvider);
    final loading = state.isLoading;

    // Daha önce kaydedilmiş program varsa ızgarada seçili gelsin.
    final saved = ref.watch(savedScheduleProvider);
    if (!_loadedOnce && saved.hasValue) {
      _loadedOnce = true;
      _selected.addAll(slotsToCells(saved.value!));
    }

    return Scaffold(
      // Mockup'taki pembe → mavi arka plan
      body: GradientBackground(
        child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Adım çubuğu: 2 adımın 2.'si (dolu)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 1,
                  minHeight: 6,
                  color: AppColors.navy,
                  backgroundColor: AppColors.pink,
                ),
              ),
              const SizedBox(height: 8),
              Text('Adım 2 / 2',
                  style: text.labelLarge?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              Text('Ders Programım',
                  style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Ders saatlerine dokun. Boş saatler sana etkinlik önermek için kullanılır.',
                  style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              // Izgara ekrana sığmazsa kaydırılabilir (küçük telefon / yatay ekran).
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _headerRow(text),
                      for (final hour in scheduleHours) _hourRow(text, hour),
                      const SizedBox(height: 12),
                      _legend(text),
                    ],
                  ),
                ),
              ),
              if (state.hasError)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('Kaydedilemedi. İnternetini kontrol edip tekrar dene.',
                        style: text.bodySmall?.copyWith(color: AppColors.redText)),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: loading ? null : _save,
                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('Kaydet ve Başla'),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// Üstteki gün adları.
  Widget _headerRow(TextTheme text) {
    return Row(
      children: [
        const SizedBox(width: 52),
        for (final day in scheduleDays)
          Expanded(
            child: Center(
              child: Text(day,
                  style: text.labelLarge?.copyWith(color: AppColors.textSecondary)),
            ),
          ),
      ],
    );
  }

  /// Bir saat satırı: solda saat, yanında 5 günün hücresi.
  Widget _hourRow(TextTheme text, int hour) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text('${hour.toString().padLeft(2, '0')}:00',
                style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
          ),
          for (var day = 1; day <= scheduleDays.length; day++)
            Expanded(child: _cell((day, hour))),
        ],
      ),
    );
  }

  Widget _cell(Cell cell) {
    final selected = _selected.contains(cell);
    final (day, hour) = cell;
    // Semantics: ekran okuyucu "Pzt 09:00, ders var" gibi okur (renk görmeden de anlaşılsın).
    return Semantics(
      button: true,
      selected: selected,
      label: '${scheduleDays[day - 1]} ${hour.toString().padLeft(2, '0')}:00, '
          '${selected ? 'ders var' : 'boş'}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Material(
          color: selected ? AppColors.navy : _emptyCell,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _toggle(cell),
            child: const SizedBox(height: 44), // ~48 px dokunma alanı
          ),
        ),
      ),
    );
  }

  /// Ders / Boş açıklaması.
  Widget _legend(TextTheme text) {
    Widget item(Color color, String label) => Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: 8),
            Text(label, style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          ]),
        );
    return Row(children: [item(AppColors.navy, 'Ders'), item(_emptyCell, 'Boş')]);
  }
}
