import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/adaptive_nav.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/event_card.dart';
import '../../../core/widgets/fit_badge.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../models/course_slot.dart';
import '../../../services/matching_service.dart';
import '../viewmodel/for_you_view_model.dart';
import 'event_detail_view.dart';
import 'widgets/events_loading_view.dart';

/// Ekran 06: Sana Uygun (Zeynep)
/// 13: geniş ekranda (tablet / yatay telefon) solda liste, sağda seçili etkinliğin detayı.
class ForYouView extends ConsumerStatefulWidget {
  const ForYouView({super.key});

  @override
  ConsumerState<ForYouView> createState() => _ForYouViewState();
}

class _ForYouViewState extends ConsumerState<ForYouView> {
  String? _selectedId; // geniş ekranda sağda açık olan etkinlik

  @override
  Widget build(BuildContext context) {
    final wide = isWideLayout(context);
    final list = _list(context, wide);
    if (!wide) return list;

    // İlk açılışta listenin ilk etkinliği seçili gelsin, sağ taraf boş kalmasın.
    final results = ref.watch(forYouProvider).valueOrNull ?? const [];
    final ids = results.map((r) => r.event.id).toList();
    final selected = ids.contains(_selectedId) ? _selectedId : (ids.isEmpty ? null : ids.first);

    return Row(
      children: [
        SizedBox(width: 420, child: list),
        const VerticalDivider(width: 1),
        Expanded(
          child: selected == null
              ? const GradientBackground(
                  child: Center(child: Text('Bir etkinlik seç, ayrıntıları burada görünsün.')),
                )
              // key: seçim değişince sayfa baştan kurulsun (hatırlatma anahtarı vb. sıfırlansın).
              : EventDetailView(key: ValueKey(selected), eventId: selected, embedded: true),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, bool wide) {
    final text = Theme.of(context).textTheme;
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final courses = ref.watch(myCoursesProvider).valueOrNull ?? const [];
    final filter = ref.watch(forYouFilterProvider);
    final results = ref.watch(forYouProvider);
    final firstName = (profile?.name ?? '').split(' ').first;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(firstName.isEmpty ? 'Merhaba' : 'Merhaba, $firstName',
                  style: text.headlineMedium),
              Text('${_trDate(DateTime.now())} | Boş saatlerine göre sıralandı',
                  style: text.bodySmall),
              const SizedBox(height: 14),
              Text('Bugünkü programın', style: text.labelSmall),
              const SizedBox(height: 6),
              _DayStrip(courses: courses, day: DateTime.now().weekday),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [
                  for (final (f, label) in const [
                    (ForYouFilter.today, 'Bugün'),
                    (ForYouFilter.thisWeek, 'Bu hafta'),
                    (ForYouFilter.all, 'Tümü'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: filter == f,
                      showCheckmark: false,
                      selectedColor: AppColors.navy,
                      labelStyle: TextStyle(
                          color: filter == f ? Colors.white : AppColors.navy),
                      onSelected: (_) =>
                          ref.read(forYouFilterProvider.notifier).state = f,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Text('Sana en uygun etkinlikler', style: text.titleMedium)),
                  TextButton(
                    onPressed: () =>
                        ref.read(forYouFilterProvider.notifier).state = ForYouFilter.all,
                    child: const Text('Tümünü gör'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...results.when(
                loading: () => const [EventsLoadingView()], // 06.3 (Nisa)
                // 06.2: Elif'in hata görünümü gelince buraya konacak.
                error: (e, _) => [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Etkinlikler yüklenemedi.\n$e', textAlign: TextAlign.center),
                  ),
                ],
                data: (list) => list.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text('Bu aralıkta etkinlik yok.',
                              textAlign: TextAlign.center, style: text.bodyMedium),
                        ),
                      ]
                    : [
                        for (final r in list)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: EventCard(
                              event: r.event,
                              score: r.score,
                              fitStatus: _toFitStatus(r.timeFit),
                              // Geniş ekranda sağ panelde aç, telefonda yeni sayfada.
                              onTap: () => wide
                                  ? setState(() => _selectedId = r.event.id)
                                  : context.push(AppRoutes.event(r.event.id)),
                            ),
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

/// Algoritmanın sonucu (TimeFit) → kart rozeti (FitStatus).
FitStatus _toFitStatus(TimeFit fit) => switch (fit) {
      TimeFit.fits => FitStatus.fits,
      TimeFit.partly => FitStatus.partly,
      TimeFit.conflicts => FitStatus.conflicts,
    };

/// "Perşembe 3 Aralık" (intl'in Türkçe ayarına gerek kalmadan).
String _trDate(DateTime d) {
  const days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
  const months = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz',
    'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
  return '${days[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';
}

/// Bugünün 09:00-18:00 arası şeridi: "Ders | BOŞ 12-14 | Ders | BOŞ 16+".
class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.courses, required this.day});

  final List<CourseSlot> courses;
  final int day; // 1 = Pazartesi

  @override
  Widget build(BuildContext context) {
    final today = courses.where((c) => c.day == day).toList()
      ..sort((a, b) => a.startHour.compareTo(b.startHour));

    // (etiket, ders mi, saat sayısı)
    final parts = <(String, bool, int)>[];
    var cursor = 9;
    for (final c in today) {
      final s = c.startHour.clamp(9, 18);
      final e = c.endHour.clamp(9, 18);
      if (s > cursor) parts.add(('BOŞ $cursor-$s', false, s - cursor));
      if (e > s) parts.add(('Ders', true, e - s));
      if (e > cursor) cursor = e;
    }
    if (cursor < 18) parts.add((cursor == 9 ? 'Bütün gün BOŞ' : 'BOŞ $cursor+', false, 18 - cursor));

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          for (final (label, isCourse, hours) in parts)
            Expanded(
              flex: hours,
              child: Container(
                margin: const EdgeInsets.only(right: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCourse ? AppColors.bgBlue : AppColors.card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCourse ? AppColors.navy.withValues(alpha: 0.25) : AppColors.border,
                  ),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.navy,
                        fontWeight: isCourse ? FontWeight.w600 : FontWeight.w500,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
