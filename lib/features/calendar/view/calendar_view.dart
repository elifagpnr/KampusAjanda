import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/tr_date.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../models/event.dart';
import '../../events/repository/event_providers.dart' show myAttendanceProvider;
import '../../onboarding/repository/schedule_providers.dart' show savedScheduleProvider;
import '../../onboarding/viewmodel/schedule_view_model.dart' show scheduleDays, scheduleHours;
import '../viewmodel/calendar_view_model.dart';

/// Ekran 08: Takvimim (Nisa)
/// Haftalık tablo: lacivert = ders (Elif'in ekran 5'te kaydettiği program),
/// pembe = katıldığın etkinlik. Pembe hücreye dokununca etkinlik detayı açılır.
class CalendarView extends ConsumerWidget {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final calendar = ref.watch(calendarProvider);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          // Aşağı çekip bırakınca katıldıkların ve ders programı yeniden okunur.
          child: RefreshIndicator(
            color: AppColors.navy,
            onRefresh: () async {
              ref.invalidate(myAttendanceProvider);
              ref.invalidate(savedScheduleProvider);
              try {
                await ref.read(myAttendanceProvider.future);
              } catch (_) {
                // İnternet yoksa işaret kapansın; ekran hata mesajını gösterir.
              }
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Text('Takvimim', style: text.headlineMedium),
                Text('Dersler ve etkinlikler',
                    style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                ...calendar.when<List<Widget>>(
                  loading: () => const [
                    Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                  error: (e, _) => [
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Takvim yüklenemedi.\n$e', textAlign: TextAlign.center),
                    ),
                  ],
                  data: (d) => _content(context, ref, d),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, WidgetRef ref, CalendarData d) {
    final text = Theme.of(context).textTheme;
    final offset = ref.watch(calendarWeekOffsetProvider);
    final friday = d.weekStart.add(const Duration(days: 4));

    return [
      // Hafta seçici: ‹ 14–18 Aralık ›
      Row(
        children: [
          IconButton(
            tooltip: 'Önceki hafta',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => ref.read(calendarWeekOffsetProvider.notifier).state--,
          ),
          Expanded(
            child: Text(
              offset == 0
                  ? 'Bu hafta · ${d.weekStart.day}–${trDayMonth(friday)}'
                  : '${trDayMonth(d.weekStart)} – ${trDayMonth(friday)}',
              textAlign: TextAlign.center,
              style: text.titleSmall,
            ),
          ),
          IconButton(
            tooltip: 'Sonraki hafta',
            icon: const Icon(Icons.chevron_right),
            onPressed: () => ref.read(calendarWeekOffsetProvider.notifier).state++,
          ),
        ],
      ),
      _WeekGrid(data: d, showToday: offset == 0),
      // Tablo Pzt-Cuma; o haftanın Cumartesi / Pazar etkinlikleri tablonun altında.
      ..._weekend(context, d),
      const SizedBox(height: 12),
      const Row(
        children: [
          _Legend(color: AppColors.navy, label: 'Ders'),
          SizedBox(width: 20),
          _Legend(color: AppColors.pink, label: 'Etkinlik'),
        ],
      ),
      const SizedBox(height: 24),
      Text('Sıradaki', style: text.titleLarge),
      const SizedBox(height: 10),
      if (d.next == null)
        Text('Katıldığın yaklaşan etkinlik yok. Sana Uygun\'dan bir etkinliğe katılabilirsin.',
            style: text.bodyMedium?.copyWith(color: AppColors.textSecondary))
      else
        _NextCard(event: d.next!),
      // Sonrakiler: en yakından uzağa, hafta sonu etkinlikleri dahil.
      if (d.upcoming.length > 1) ...[
        const SizedBox(height: 20),
        Text('Sonra', style: text.titleMedium),
        const SizedBox(height: 8),
        for (final e in d.upcoming.skip(1)) _LaterRow(event: e),
      ],
      // Katıldığın ama kulübün iptal ettiği etkinlikler (ekran 12'de iptal edilir).
      for (final e in d.cancelled) ...[
        const SizedBox(height: 10),
        _CancelledCard(event: e),
      ],
    ];
  }
}

/// Gösterilen haftanın Cumartesi / Pazar etkinlikleri (tabloda bu günler yok).
List<Widget> _weekend(BuildContext context, CalendarData d) {
  final weekend = d.weekEvents.where((e) => e.startTime.weekday >= 6).toList();
  if (weekend.isEmpty) return const [];
  final text = Theme.of(context).textTheme;
  return [
    const SizedBox(height: 4),
    Text('Hafta sonu', style: text.labelLarge?.copyWith(color: AppColors.textSecondary)),
    const SizedBox(height: 6),
    for (final e in weekend)
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: AppColors.pink,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(AppRoutes.event(e.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(
                '${trFull(e.startTime)} · ${hhmm(e.startTime)} · ${e.title}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(color: AppColors.navy),
              ),
            ),
          ),
        ),
      ),
  ];
}

/// "Sonra" listesindeki bir satır: "19 Aralık Cumartesi 10:00 · Girişimcilik Zirvesi".
class _LaterRow extends StatelessWidget {
  const _LaterRow({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        minTileHeight: 56,
        title: Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${trFull(event.startTime)} · ${hhmm(event.startTime)} · ${event.location}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: () => context.push(AppRoutes.event(event.id)),
      ),
    );
  }
}

/// 5 gün × 8 saatlik tablo.
class _WeekGrid extends StatelessWidget {
  const _WeekGrid({required this.data, required this.showToday});

  final CalendarData data;
  final bool showToday;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final today = DateTime.now().weekday; // 1..7
    const gap = 6.0;

    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 48),
            for (var day = 1; day <= 5; day++)
              Expanded(
                child: Text(
                  scheduleDays[day - 1],
                  textAlign: TextAlign.center,
                  style: text.labelLarge?.copyWith(
                    // Bugünün sütunu koyu, diğerleri gri.
                    color: showToday && day == today ? AppColors.navy : AppColors.textSecondary,
                    fontWeight: showToday && day == today ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final hour in scheduleHours)
          Padding(
            padding: const EdgeInsets.only(bottom: gap),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  child: Text('${hour.toString().padLeft(2, '0')}:00',
                      style: text.labelSmall?.copyWith(color: AppColors.textSecondary)),
                ),
                for (var day = 1; day <= 5; day++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: gap / 2),
                      child: _Cell(day: day, hour: hour, data: data),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.day, required this.hour, required this.data});

  final int day;
  final int hour;
  final CalendarData data;

  @override
  Widget build(BuildContext context) {
    final kind = cellKind(
      day: day,
      hour: hour,
      weekStart: data.weekStart,
      courses: data.courses,
      events: data.weekEvents,
    );

    // Bu hücreye değen etkinlik (dokununca detayı açmak için).
    final cellStart = data.weekStart.add(Duration(days: day - 1, hours: hour));
    final cellEnd = cellStart.add(const Duration(hours: 1));
    final touching = data.weekEvents
        .where((e) => e.startTime.isBefore(cellEnd) && e.endTime.isAfter(cellStart));
    final event = touching.isEmpty ? null : touching.first;

    final (color, label) = switch (kind) {
      CellKind.course => (AppColors.navy, 'Ders'),
      CellKind.event => (AppColors.pink, event?.title ?? 'Etkinlik'),
      // Ders saatine denk gelen etkinlik: pembe, lacivert kenarlı.
      CellKind.both => (AppColors.pink, '${event?.title ?? 'Etkinlik'}, dersle çakışıyor'),
      CellKind.empty => (AppColors.bgPink, 'Boş'),
    };

    final box = Container(
      height: 40,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: kind == CellKind.both ? Border.all(color: AppColors.navy, width: 2.5) : null,
      ),
      child: kind == CellKind.both
          ? const Icon(Icons.priority_high, size: 16, color: AppColors.navy)
          : null,
    );

    // Ekran okuyucu "Salı 12:00, Kariyer Sohbeti" gibi okusun.
    return Semantics(
      label: '${scheduleDays[day - 1]} $hour:00, $label',
      button: event != null,
      child: event == null
          ? box
          : InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => context.push(AppRoutes.event(event.id)),
              child: box,
            ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

/// "Sıradaki" kartı: harf kutusu, ad, "2 sa 20 dk sonra · B-204".
class _NextCard extends StatelessWidget {
  const _NextCard({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final soon = timeUntil(event, DateTime.now());
    // Bir günden uzaksa tarihi de yaz: "3 gün sonra · 18 Aralık 16:00 · B-204"
    final when = event.startTime.difference(DateTime.now()).inDays >= 1
        ? '$soon · ${trDayMonth(event.startTime)} ${hhmm(event.startTime)}'
        : soon;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.event(event.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(event.title.characters.first.toUpperCase(),
                    style: text.headlineSmall
                        ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title,
                        style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('$when · ${event.location}',
                        style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Katıldığın bir etkinlik kulüp tarafından iptal edildiyse.
class _CancelledCard extends StatelessWidget {
  const _CancelledCard({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Dokununca detay açılır; orada "Takvimimden kaldır" ile kart kaldırılabilir.
    return Material(
      color: AppColors.redBg,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.event(event.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.event_busy, color: AppColors.redText),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '"${event.title}" (${trDayMonth(event.startTime)}) kulüp tarafından iptal edildi.',
                  style: text.bodyMedium?.copyWith(color: AppColors.redText),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.redText),
            ],
          ),
        ),
      ),
    );
  }
}
