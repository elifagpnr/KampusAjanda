import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../models/event.dart';
import '../../../services/matching_service.dart';
import '../../profile/viewmodel/profile_view_model.dart' show reminderLabel;
import '../repository/weather_providers.dart';
import '../viewmodel/event_detail_view_model.dart';
import '../viewmodel/for_you_view_model.dart' show userProfileProvider;

/// Ekran 07 / 07.1 / 07.2: Etkinlik Detayı (Zeynep)
/// 07.1: açık hava etkinliğinde Open-Meteo'dan hava durumu.
/// 07.2: katıldıktan sonra "✓ Katılıyorsun" + "Geri al".
/// 13: tablette Sana Uygun'un sağ panelinde de açılır (embedded: true).
class EventDetailView extends ConsumerStatefulWidget {
  const EventDetailView({super.key, required this.eventId, this.embedded = false});

  /// Adresten gelen etkinlik kimliği: /event/abc123 → 'abc123'
  final String eventId;

  /// true: ayrı sayfa değil, tabletteki sağ panel. Geri oku ve Hero animasyonu olmaz.
  final bool embedded;

  @override
  ConsumerState<EventDetailView> createState() => _EventDetailViewState();
}

class _EventDetailViewState extends ConsumerState<EventDetailView> {
  bool _reminderOn = true; // varsayılan: 1 gün önce hatırlat (ankette %79)

  Future<void> _attend() async {
    // Etkinlik dersle çakışıyorsa önce sor (katılmak yine de serbest).
    final fit = ref.read(eventMatchProvider(widget.eventId))?.timeFit;
    if (fit == TimeFit.conflicts || fit == TimeFit.partly) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Dersinle çakışıyor'),
          content: Text(fit == TimeFit.conflicts
              ? 'Bu etkinlik tamamen ders saatine denk geliyor. Yine de katılmak istiyor musun?'
              : 'Bu etkinliğin bir kısmı ders saatine denk geliyor. Yine de katılmak istiyor musun?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Katıl')),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    final vm = ref.read(attendViewModelProvider(widget.eventId).notifier);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await vm.attend(reminderOn: _reminderOn);
    if (!ok) {
      messenger.showSnackBar(const SnackBar(content: Text('Katılım kaydedilemedi. Tekrar dene.')));
      return;
    }
    // 07.2: alttaki bildirim + Geri al
    // Süre Profil'de seçilir (1 saat ... 1 hafta); yazı ona göre değişir.
    final minutes = ref.read(userProfileProvider).valueOrNull?.reminderMinutes ?? 1440;
    messenger.showSnackBar(SnackBar(
      content: Text(_reminderOn
          ? 'Takvime eklendi · ${reminderLabel(minutes)} önce hatırlatılacak'
          : 'Takvime eklendi'),
      action: SnackBarAction(label: 'Geri al', onPressed: vm.leave),
      // "Geri al" butonu olunca Flutter bildirimi kendiliğinden kapatmıyor;
      // 4 saniye görünüp kaybolsun.
      persist: false,
      duration: const Duration(seconds: 4),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(eventDetailProvider(widget.eventId));

    final page = Scaffold(
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Etkinlik yüklenemedi.\n$e')),
        data: (event) => event == null
            ? const Center(child: Text('Bu etkinlik bulunamadı ya da iptal edildi.'))
            : _body(context, event),
      ),
    );
    // Sağ panelde Hero kapalı: listedeki kartla aynı "tag" aynı sayfada iki kez olmasın.
    return widget.embedded ? HeroMode(enabled: false, child: page) : page;
  }

  Widget _body(BuildContext context, Event event) {
    final text = Theme.of(context).textTheme;
    final attending = ref.watch(isAttendingProvider(event.id));
    final match = ref.watch(eventMatchProvider(event.id));
    final busy = ref.watch(attendViewModelProvider(event.id)).isLoading;
    final full = event.attendeeCount >= event.capacity;
    final cancelled = event.isCancelled; // kulüp iptal ettiyse (ekran 12)

    return GradientBackground(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _Header(event: event, showBack: !widget.embedded),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_trDate(event.startTime)} · '
                          '${_hhmm(event.startTime)} - ${_hhmm(event.endTime)}',
                          style: text.bodyMedium),
                      const SizedBox(height: 2),
                      Text('${event.location} · ${event.attendeeCount} / ${event.capacity} kişi',
                          style: text.bodyMedium),
                      if (cancelled) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.redBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('Bu etkinlik kulüp tarafından iptal edildi.',
                              style: text.bodyMedium?.copyWith(color: AppColors.redText)),
                        ),
                      ],
                      if (event.isOutdoor) ...[
                        const SizedBox(height: 12),
                        _WeatherRow(time: event.startTime), // 07.1
                      ],
                      if (match != null) ...[
                        const SizedBox(height: 14),
                        _WhyCard(match: match),
                      ],
                      const SizedBox(height: 14),
                      // İptal edilmiş etkinliğe hatırlatma anlamsız, anahtar gizlenir.
                      if (!cancelled)
                        Card(
                        child: SwitchListTile(
                          title: Text(
                              '${reminderLabel(ref.watch(userProfileProvider).valueOrNull?.reminderMinutes ?? 1440)} önce hatırlat'),
                          value: _reminderOn,
                          activeTrackColor: AppColors.navy,
                          // Katıldıktan sonra değiştirmek ayrı bir iş; şimdilik katılmadan önce seçilir.
                          onChanged: attending ? null : (v) => setState(() => _reminderOn = v),
                        ),
                      ),
                      if (event.description.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(event.description, style: text.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: cancelled
                    // İptal edilmiş: katılıyorsa takviminden kaldırabilir, katılmıyorsa buton kapalı.
                    ? (attending
                        ? OutlinedButton(
                            onPressed: busy
                                ? null
                                : () => ref.read(attendViewModelProvider(event.id).notifier).leave(),
                            child: const Text('Takvimimden kaldır'),
                          )
                        : const FilledButton(onPressed: null, child: Text('İptal edildi')))
                    : attending
                    // 07.2: katılıyorsa yeşil, dokununca vazgeçer
                    ? OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.greenText,
                          backgroundColor: AppColors.greenBg,
                          side: const BorderSide(color: AppColors.greenText),
                        ),
                        onPressed: busy
                            ? null
                            : () => ref.read(attendViewModelProvider(event.id).notifier).leave(),
                        icon: const Icon(Icons.check),
                        label: const Text('Katılıyorsun'),
                      )
                    : FilledButton(
                        onPressed: busy || full ? null : _attend,
                        child: busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                            : Text(full ? 'Kontenjan dolu' : 'Katılıyorum'),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Üstteki lacivert alan: geri oku, kulüp adı, etkinlik adı.
/// Hero: Sana Uygun'daki kartın harf kutusu buraya "uçarak" büyür.
class _Header extends StatelessWidget {
  const _Header({required this.event, this.showBack = true});

  final Event event;
  final bool showBack; // tabletteki sağ panelde geri oku yok

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Hero(
      tag: 'event-${event.id}', // EventCard'daki tag ile aynı olmalı
      // Uçuş sırasında sadece lacivert kutu uçar. Yazılar uçmaz, çünkü küçük kutuya
      // sığmayıp sarı-siyah "taşma" şeridi çıkarıyorlardı (Profil > Katıldıklarım'da görüldü).
      flightShuttleBuilder: (_, __, ___, ____, _____) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2A4470), AppColors.navy],
          ),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top + 4, 20, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2A4470), AppColors.navy],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showBack) const BackButton(color: Colors.white) else const SizedBox(height: 48),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.clubName,
                        style: text.bodySmall?.copyWith(color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(event.title,
                        style: text.headlineSmall?.copyWith(
                            color: Colors.white, fontWeight: FontWeight.w700)),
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

/// "Neden önerildi? - %92" kutusu (sol kenarı turuncu çizgili).
class _WhyCard extends StatelessWidget {
  const _WhyCard({required this.match});

  final MatchResult match;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: const Border(left: BorderSide(color: Color(0xFFE0A100), width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Neden önerildi? - %${match.score}', style: text.titleMedium),
          const SizedBox(height: 6),
          for (final reason in match.reasons)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('✓ $reason', style: text.bodyMedium),
            ),
        ],
      ),
    );
  }
}

/// 07.1: açık hava etkinliğinde hava durumu: "16°C · Yağmur ihtimali %10".
/// Tahmin yoksa (16 günden uzak ya da internet yok) hiçbir şey göstermez.
class _WeatherRow extends ConsumerWidget {
  const _WeatherRow({required this.time});

  final DateTime time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherForTimeProvider(time));
    final text = Theme.of(context).textTheme;

    return weather.when(
      loading: () => _box(context, Icons.cloud_outlined, 'Hava durumu yükleniyor...'),
      error: (_, _) => const SizedBox.shrink(),
      data: (w) {
        if (w == null) return const SizedBox.shrink();
        final icon = w.rainProbability >= 50
            ? Icons.umbrella_outlined
            : w.rainProbability >= 20
                ? Icons.cloud_outlined
                : Icons.wb_sunny_outlined;
        return _box(
          context,
          icon,
          '${w.temperature.round()}°C · Yağmur ihtimali %${w.rainProbability}',
          style: text.bodyMedium,
        );
      },
    );
  }

  Widget _box(BuildContext context, IconData icon, String label, {TextStyle? style}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.navy),
          const SizedBox(width: 8),
          Text(label, style: style ?? Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

String _hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String _trDate(DateTime d) {
  const days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
  const months = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz',
    'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
  return '${days[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';
}
