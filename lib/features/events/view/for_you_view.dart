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
import '../repository/event_providers.dart' show upcomingEventsProvider;
import '../viewmodel/for_you_view_model.dart';
import 'event_detail_view.dart';
import 'widgets/events_error_view.dart';
import 'widgets/events_loading_view.dart';
import 'widgets/offline_banner.dart';

/// Ekran 06: Sana Uygun (Zeynep)
/// 13: geniş ekranda (tablet / yatay telefon) solda liste, sağda seçili etkinliğin detayı.
class ForYouView extends ConsumerStatefulWidget {
  const ForYouView({super.key});

  @override
  ConsumerState<ForYouView> createState() => _ForYouViewState();
}

class _ForYouViewState extends ConsumerState<ForYouView> {
  String? _selectedId; // geniş ekranda sağda açık olan etkinlik

  /// Liste parça parça gösterilir: önce [_pageSize] kart; listenin sonuna gelince
  /// kısa bir "yükleniyor" ve [_pageSize] kart daha.
  static const _pageSize = 5;
  int _visible = _pageSize;
  bool _loadingMore = false;
  final _scroll = ScrollController();
  final _search = TextEditingController(); // arama kutusu

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadMoreIfNearEnd);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Listenin en sonuna gelince sıradaki kartları ekle.
  /// Kısa bekleme: kullanıcı yeni kartların geldiğini görsün (veri zaten telefonda).
  void _loadMoreIfNearEnd() {
    final total = ref.read(forYouProvider).valueOrNull?.length ?? 0;
    if (_loadingMore || _visible >= total || _scroll.position.extentAfter > 40) return;
    setState(() => _loadingMore = true);
    // Animasyonlar kapalıysa bekletmeden hemen ekle.
    final wait = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 600);
    Future.delayed(wait, () {
      if (!mounted) return;
      setState(() {
        _visible += _pageSize;
        _loadingMore = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Filtre (Bugün / Bu hafta / Tümü) değişince liste yine ilk 8 kartla başlasın.
    ref.listen(forYouFilterProvider, (_, _) => setState(() {
          _visible = _pageSize;
          _loadingMore = false;
        }));
    // Arama metni değişince de liste ilk 5 kartla başlasın.
    ref.listen(forYouQueryProvider, (_, _) => setState(() {
          _visible = _pageSize;
          _loadingMore = false;
        }));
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
          // Aşağı çekip bırakınca etkinlikler ve ders programı yeniden okunur.
          child: RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.navy,
            child: ListView(
              controller: _scroll,
              // Liste kısa olsa da çekilebilsin (yenileme için şart).
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                const OfflineBanner(), // 06.1 (Elif): internet yokken üstte kırmızı bant
                Text(firstName.isEmpty ? 'Merhaba' : 'Merhaba, $firstName',
                    style: text.headlineMedium),
                Text('${_trDate(DateTime.now())} | Boş saatlerine göre sıralandı',
                    style: text.bodySmall),
                const SizedBox(height: 14),
                Text('Bugünkü programın', style: text.labelSmall),
                const SizedBox(height: 6),
                _DayStrip(courses: courses, day: DateTime.now().weekday),
                const SizedBox(height: 14),
                // Etkinlik adına göre arama (büyük-küçük harf ve Türkçe karakter farkı yok).
                Semantics(
                  label: 'Etkinlik adına göre ara',
                  textField: true,
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Etkinlik ara',
                      prefixIcon: const Icon(Icons.search, color: AppColors.navy),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Aramayı temizle',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _search.clear();
                                ref.read(forYouQueryProvider.notifier).state = '';
                              },
                            ),
                    ),
                    onChanged: (v) => ref.read(forYouQueryProvider.notifier).state = v,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (f, label) in const [
                      (ForYouFilter.today, 'Bugün'),
                      (ForYouFilter.thisWeek, 'Bu hafta'),
                      (ForYouFilter.all, 'Tümü'),
                      (ForYouFilter.newest, 'Yeni'), // son eklenenler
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
                // "Tümünü gör" butonu kaldırıldı: üstteki "Tümü" çipiyle aynı işi yapıyordu.
                Text(
                    filter == ForYouFilter.newest
                        ? 'Son eklenen etkinlikler'
                        : 'Sana en uygun etkinlikler',
                    style: text.titleMedium),
                const SizedBox(height: 6),
                ...results.when(
                  loading: () => const [EventsLoadingView()], // 06.3 (Nisa)
                  // 06.2 (Elif): "Tekrar dene" etkinlikleri yeniden ister.
                  error: (e, _) => [
                    EventsErrorView(onRetry: () => ref.invalidate(upcomingEventsProvider)),
                  ],
                  data: (list) => list.isEmpty
                      ? [
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                                ref.watch(forYouQueryProvider).trim().isEmpty
                                    ? 'Bu aralıkta etkinlik yok.'
                                    : 'Aramana uyan etkinlik yok.',
                                textAlign: TextAlign.center, style: text.bodyMedium),
                          ),
                        ]
                      : [
                          for (final r in list.take(_visible))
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
                          // Daha gösterilecek kart varsa: yükleniyorsa dönen işaret, değilse ipucu.
                          if (_visible < list.length)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: _loadingMore
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(strokeWidth: 2.5),
                                      )
                                    : Text(
                                        '${list.length - _visible} etkinlik daha · aşağı kaydır',
                                        style: text.bodySmall
                                            ?.copyWith(color: AppColors.textSecondary),
                                      ),
                              ),
                            ),
                        ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Aşağı çekip yenileme: verileri baştan iste, gelene kadar dönen işaret kalsın.
  Future<void> _refresh() async {
    ref.invalidate(upcomingEventsProvider);
    ref.invalidate(myCoursesProvider);
    setState(() => _visible = _pageSize); // liste yine ilk 5 kartla başlasın
    try {
      await ref.read(upcomingEventsProvider.future);
    } catch (_) {
      // İnternet yoksa: hata ekranı (06.2) zaten gösteriliyor, işaret kapansın.
    }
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
class _DayStrip extends StatefulWidget {
  const _DayStrip({required this.courses, required this.day});

  final List<CourseSlot> courses;
  final int day; // 1 = Pazartesi

  @override
  State<_DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<_DayStrip> {
  final _scroll = ScrollController();
  bool _moreLeft = false; // solda gizli kısım var mı
  bool _moreRight = false; // sağda gizli kısım var mı

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateArrows);
    // İlk çizimden sonra: satır ekrandan taşıyor mu?
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateArrows());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _updateArrows() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    final left = p.pixels > 4;
    final right = p.pixels < p.maxScrollExtent - 4;
    if (left != _moreLeft || right != _moreRight) {
      setState(() {
        _moreLeft = left;
        _moreRight = right;
      });
    }
  }

  /// Oka basınca o yöne yarım ekran kaydır.
  /// Animasyonlar kapalıysa kaymadan direkt atlar.
  void _nudge(double dir) {
    final target = (_scroll.offset + dir * _scroll.position.viewportDimension * 0.6)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(target,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final courses = widget.courses;
    final day = widget.day;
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

    // Her saat en az 64 px. Ekran yetiyorsa satır ekrana sığar; yetmiyorsa
    // (dar telefon, çok parçalı gün) yazılar kesilmesin diye sağa kaydırılabilir olur.
    return LayoutBuilder(builder: (context, constraints) {
      const minHourWidth = 64.0;
      final totalHours = parts.fold<int>(0, (sum, p) => sum + p.$3);
      final hourWidth = (constraints.maxWidth / totalHours).clamp(minHourWidth, double.infinity);
      return SizedBox(
        height: 40,
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (label, isCourse, hours) in parts)
                    Container(
                      width: hourWidth * hours - 3,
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
                ],
              ),
            ),
            // Sağda / solda gizli kısım varsa kenarda solan zemin üstünde ok.
            if (_moreLeft) _ScrollHint(left: true, onTap: () => _nudge(-1)),
            if (_moreRight) _ScrollHint(left: false, onTap: () => _nudge(1)),
          ],
        ),
      );
    });
  }
}

/// "Bugünkü programın" şeridinin kenarındaki kaydırma işareti: solan zemin + ince gri ok.
class _ScrollHint extends StatelessWidget {
  const _ScrollHint({required this.left, required this.onTap});

  final bool left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left ? 0 : null,
      right: left ? null : 0,
      top: 0,
      bottom: 0,
      child: Semantics(
        button: true,
        label: left ? 'Programın öncesini göster' : 'Programın devamını göster',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 56,
            alignment: left ? Alignment.centerLeft : Alignment.centerRight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: left ? Alignment.centerRight : Alignment.centerLeft,
                end: left ? Alignment.centerLeft : Alignment.centerRight,
                colors: [AppColors.bgPink.withValues(alpha: 0), AppColors.bgPink],
              ),
            ),
            child: Icon(left ? Icons.chevron_left : Icons.chevron_right,
                size: 22, color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
