import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/tr_date.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../models/event.dart';
import '../../events/view/widgets/events_loading_view.dart';
import '../viewmodel/my_events_view_model.dart';

/// Ekran 12: Etkinlikler (kulüp, Nisa)
/// Kulübün yaklaşan ve geçmiş etkinlikleri. Yaklaşan bir karta dokununca
/// alttan pencere açılır: öğrenci gibi gör / düzenle / iptal et.
class MyEventsView extends ConsumerStatefulWidget {
  const MyEventsView({super.key});

  @override
  ConsumerState<MyEventsView> createState() => _MyEventsViewState();
}

class _MyEventsViewState extends ConsumerState<MyEventsView> {
  bool _showPast = false; // false: Yaklaşan, true: Geçmiş

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final data = ref.watch(myEventsProvider);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text('Etkinlikler', style: text.headlineMedium),
              const SizedBox(height: 14),
              Row(
                children: [
                  _TabChip(
                    label: 'Yaklaşan',
                    selected: !_showPast,
                    onTap: () => setState(() => _showPast = false),
                  ),
                  const SizedBox(width: 10),
                  _TabChip(
                    label: 'Geçmiş',
                    selected: _showPast,
                    onTap: () => setState(() => _showPast = true),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...data.when<List<Widget>>(
                loading: () => [const EventsLoadingView(count: 3)],
                error: (e, _) => [_Info('Etkinlikler yüklenemedi.\n$e')],
                data: (d) {
                  if (d == null) return [const _Info('Bu ekran kulüp yetkilileri içindir.')];
                  final list = _showPast ? d.past : d.upcoming;
                  if (list.isEmpty) {
                    return [
                      _Info(_showPast
                          ? 'Henüz geçmiş etkinlik yok.'
                          : 'Yaklaşan etkinlik yok.\nPanel\'den yeni etkinlik oluşturabilirsin.'),
                    ];
                  }
                  return [
                    for (final e in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _MyEventCard(event: e, onTap: () => _openActions(e)),
                      ),
                    if (!_showPast)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('Karta dokun: düzenle veya iptal et',
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                      ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Karta dokununca açılan seçenekler. Geçmiş / iptal edilmiş etkinlikte sadece "gör".
  Future<void> _openActions(Event e) async {
    final editable = !isPastOrCancelled(e, DateTime.now());
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(e.title, style: Theme.of(ctx).textTheme.titleLarge),
            ),
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('Öğrencinin gördüğü gibi aç'),
              onTap: () => Navigator.pop(ctx, 'view'),
            ),
            if (editable) ...[
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Düzenle'),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
              ListTile(
                leading: const Icon(Icons.cancel_outlined, color: AppColors.redText),
                title: const Text('Etkinliği iptal et',
                    style: TextStyle(color: AppColors.redText)),
                onTap: () => Navigator.pop(ctx, 'cancel'),
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'view':
        context.push(AppRoutes.event(e.id));
      case 'edit':
        context.push(AppRoutes.createEvent, extra: e); // 11'deki form, dolu hali
      case 'cancel':
        await _confirmCancel(e);
    }
  }

  Future<void> _confirmCancel(Event e) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Etkinlik iptal edilsin mi?'),
        content: Text(
          '"${e.title}" öğrencilere artık önerilmeyecek.'
          '${e.attendeeCount > 0 ? '\nŞu an ${e.attendeeCount} kişi katılıyor.' : ''}\n'
          'Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.redText),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('İptal et'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(cancelEventViewModelProvider.notifier).cancel(e.id);
    messenger.showSnackBar(SnackBar(
      content: Text(ok ? 'Etkinlik iptal edildi' : 'İptal edilemedi, internetini kontrol et.'),
    ));
  }
}

/// "Yaklaşan" / "Geçmiş" seçimi (mockup'taki iki hap buton).
class _TabChip extends StatelessWidget {
  const _TabChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AppColors.navy,
      backgroundColor: AppColors.card,
      side: BorderSide(color: selected ? AppColors.navy : AppColors.border),
      shape: const StadiumBorder(),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: selected ? Colors.white : AppColors.navy,
          ),
    );
  }
}

/// Mockup 12'deki kart: harf kutusu, ad, "12 Kasım · 16:00 · Yer", katılımcı rozeti.
class _MyEventCard extends StatelessWidget {
  const _MyEventCard({required this.event, required this.onTap});

  final Event event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final navy = event.title.codeUnitAt(0).isEven; // Panel ve EventCard'daki renk kuralı
    final cancelled = event.isCancelled;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: navy ? AppColors.navy : AppColors.pink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  event.title.characters.first.toUpperCase(),
                  style: text.headlineSmall?.copyWith(
                      color: navy ? Colors.white : AppColors.navy, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title,
                        style: text.titleMedium?.copyWith(
                            decoration: cancelled ? TextDecoration.lineThrough : null),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      '${trDayMonth(event.startTime)} · ${hhmm(event.startTime)} · ${event.location}',
                      style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    _Badge(
                      label: cancelled ? 'İptal edildi' : '${event.attendeeCount} Katılımcı',
                      bg: cancelled ? AppColors.redBg : AppColors.bgBlue,
                      fg: cancelled ? AppColors.redText : AppColors.navy,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.navy),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg, fontWeight: FontWeight.w600)),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Text(message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
    );
  }
}
