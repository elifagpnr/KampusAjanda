import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/tr_date.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../models/event.dart';
import '../../events/view/widgets/events_loading_view.dart';
import '../viewmodel/club_panel_view_model.dart';
import 'club_activate_view.dart';
import 'club_admins_view.dart';

/// Ekran 10: Kulüp Paneli (Nisa)
class ClubPanelView extends ConsumerWidget {
  const ClubPanelView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final panel = ref.watch(clubPanelProvider);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text('Kulüp Paneli', style: text.headlineMedium),
              const SizedBox(height: 14),
              ...panel.when<List<Widget>>(
                loading: () => [const EventsLoadingView(count: 3)],
                error: (e, _) => [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Kulüp bilgileri yüklenemedi.\n$e',
                        textAlign: TextAlign.center),
                  ),
                ],
                data: (data) =>
                    data == null ? [const _NotAdmin()] : _content(context, data),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Yetkili kullanıcının gördüğü panel.
  List<Widget> _content(BuildContext context, ClubPanelData data) {
    final text = Theme.of(context).textTheme;
    return [
      _ClubHeader(name: data.club.name, verified: data.club.isVerified),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: _StatCard(value: '${data.activeCount}', label: 'Aktif etkinlik')),
          const SizedBox(width: 12),
          Expanded(child: _StatCard(value: '${data.totalAttendance}', label: 'Toplam katılım')),
        ],
      ),
      const SizedBox(height: 14),
      FilledButton.icon(
        onPressed: () => context.push(AppRoutes.createEvent),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Etkinlik Oluştur'),
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          Expanded(child: Text('Yaklaşan', style: text.titleMedium)),
          TextButton(
            onPressed: () => context.go(AppRoutes.myEvents), // Etkinlikler sekmesi (12)
            child: const Text('Tümünü gör'),
          ),
        ],
      ),
      if (data.upcoming.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text('Yaklaşan etkinlik yok.', style: text.bodyMedium),
        ),
      for (final e in data.upcoming.take(3)) // panelde en yakın 3 etkinlik
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _ClubEventTile(event: e),
        ),
      const SizedBox(height: 4),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => context.go(AppRoutes.forYou),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Öğrenci görünümüne dön'),
        ),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: () => ClubAdminsSheet.show(context, data.club.id),
        child: const Text('Yetkilileri yönet'),
      ),
    ];
  }
}

/// Kulüp adı + "Onaylı kulüp" kartı.
class _ClubHeader extends StatelessWidget {
  const _ClubHeader({required this.name, required this.verified});

  final String name;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // "YTÜ Müzik Kulübü" → baş harf "M" (YTÜ'yü atlıyoruz)
    final initial = name.replaceFirst('YTÜ ', '').characters.first.toUpperCase();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.bgPink,
              child: Text(initial,
                  style: text.titleLarge?.copyWith(color: AppColors.navy)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: text.titleMedium),
                  if (verified)
                    Row(
                      children: [
                        const Icon(Icons.check, size: 16, color: AppColors.greenText),
                        const SizedBox(width: 4),
                        Text('Onaylı kulüp',
                            style: text.bodySmall?.copyWith(color: AppColors.greenText)),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "3 / Aktif etkinlik" gibi sayı kartı.
class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            Text(label, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Paneldeki etkinlik satırı: "12 Aralık · 16:00 · 342 katılımcı".
class _ClubEventTile extends StatelessWidget {
  const _ClubEventTile({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final navy = event.title.codeUnitAt(0).isEven; // EventCard'daki renk kuralıyla aynı
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.event(event.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: navy ? AppColors.navy : AppColors.pink,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  event.title.characters.first.toUpperCase(),
                  style: text.titleLarge?.copyWith(
                      color: navy ? Colors.white : AppColors.navy,
                      fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: text.titleMedium,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(
                      '${trDayMonth(event.startTime)} · ${hhmm(event.startTime)} · '
                      '${event.attendeeCount} katılımcı',
                      style: text.bodySmall,
                    ),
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

/// Kulüp yetkilisi olmayan biri paneli açarsa.
class _NotAdmin extends StatelessWidget {
  const _NotAdmin();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Henüz bir kulübün yetkilisi değilsin.', style: text.titleMedium),
            const SizedBox(height: 6),
            Text('SKS\'den aldığın 8 karakterlik kodla kulüp hesabını etkinleştirebilirsin.',
                style: text.bodySmall),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => ClubActivateSheet.show(context),
              child: const Text('Kulüp hesabını etkinleştir'),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.forYou),
              child: const Text('Öğrenci görünümüne dön'),
            ),
          ],
        ),
      ),
    );
  }
}
