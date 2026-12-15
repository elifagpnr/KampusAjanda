import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/tr_date.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../models/event.dart';
import '../../calendar/viewmodel/calendar_view_model.dart' show myAttendedEventsProvider;
import '../../club/view/club_activate_view.dart';
import '../../events/repository/event_providers.dart';
import '../../events/viewmodel/for_you_view_model.dart';
import '../../onboarding/repository/schedule_providers.dart';
import '../viewmodel/profile_view_model.dart';

/// Ekran 09: Profil (Elif)
/// Ad, e-posta, iki sayı kutusu, ayar satırları, kulüp satırları ve çıkış.
class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final attendingCount = ref.watch(myAttendanceProvider).valueOrNull?.length ?? 0;
    final courses = ref.watch(savedScheduleProvider).valueOrNull ?? const [];
    final loggingOut = ref.watch(profileViewModelProvider).isLoading;

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final reminderText = reminderLabel(profile.reminderMinutes);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Text('Profil', style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),

              // --- Ad, e-posta ---
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.pink,
                    child: Text(_initials(profile.name),
                        style: text.headlineSmall?.copyWith(
                            color: AppColors.navy, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.name,
                            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        Text(profile.email,
                            style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // --- Sayı kutuları ---
              Row(
                children: [
                  Expanded(child: _StatBox(value: '$attendingCount', label: 'Katıldığı etkinlik')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatBox(
                        value: '${weeklyFreeHours(courses)} sa', label: 'Bu hafta boş zaman'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // --- Ayar satırları ---
              _ProfileRow(
                title: 'İlgi alanlarım',
                trailing: '${profile.interests.length} alan',
                onTap: () => context.push(AppRoutes.interests), // kaydedince buraya geri döner
              ),
              _ProfileRow(
                title: 'Ders programım',
                trailing: 'Düzenle',
                onTap: () => context.push(AppRoutes.schedule), // kaydedince buraya geri döner
              ),
              _ProfileRow(
                title: 'Katıldıklarım',
                trailing: '$attendingCount',
                onTap: () => _AttendedSheet.show(context),
              ),
              _ProfileRow(
                title: 'Hatırlatma süresi',
                trailing: reminderText,
                onTap: () => _ReminderSheet.show(context, profile.reminderMinutes),
              ),

              // Kulüp Paneli satırı sadece kulüp yetkilisine görünür.
              if (profile.isClubAdmin)
                _ProfileRow(
                  title: 'Kulüp paneli',
                  trailing: 'Aç',
                  onTap: () => context.go(AppRoutes.clubPanel),
                ),
              // Zaten yetkiliyse kod girmesine gerek yok, satır gizlenir.
              if (!profile.isClubAdmin)
                _ProfileRow(
                  title: 'Kulüp hesabını etkinleştir',
                  trailing: 'Kod gir',
                  onTap: () => ClubActivateSheet.show(context),
                ),
              const SizedBox(height: 8),

              // --- Çıkış ---
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: loggingOut
                      ? null
                      : () => ref.read(profileViewModelProvider.notifier).logout(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.redText,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text('Çıkış Yap',
                      style: text.titleMedium?.copyWith(
                          color: AppColors.redText, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Elif Ağpınar" → "EA"
  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}

/// Beyaz kutu: büyük sayı + açıklama.
class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: text.headlineSmall?.copyWith(
                  color: AppColors.navy, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(label, style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

/// Altı çizgili ayar satırı. onTap yoksa tıklanmaz ve ok işareti çıkmaz.
/// "Katıldıklarım"a basınca alttan açılan liste: katıldığın bütün etkinlikler.
/// Takvim'deki "Sıradaki" sadece en yakın etkinliği gösterdiği için burada hepsi var.
class _AttendedSheet extends ConsumerWidget {
  const _AttendedSheet();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _AttendedSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final eventsAsync = ref.watch(myAttendedEventsProvider);
    final now = DateTime.now();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        final children = <Widget>[
          Text('Katıldıklarım',
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
        ];

        eventsAsync.when(
          loading: () => children.add(const Center(child: CircularProgressIndicator())),
          error: (e, _) => children.add(Text('Etkinlikler yüklenemedi.',
              style: text.bodyMedium?.copyWith(color: AppColors.redText))),
          data: (events) {
            final upcoming = events.where((e) => e.endTime.isAfter(now)).toList();
            // Geçmiştekiler en yeniden eskiye.
            final past = events.where((e) => !e.endTime.isAfter(now)).toList().reversed;

            if (events.isEmpty) {
              children.add(Text(
                  'Henüz bir etkinliğe katılmadın. Sana Uygun\'dan bir etkinliğe katılabilirsin.',
                  style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)));
              return;
            }
            if (upcoming.isNotEmpty) {
              children.add(_SectionTitle('Yaklaşan (${upcoming.length})'));
              children.addAll(upcoming.map((e) => _AttendedTile(event: e)));
            }
            if (past.isNotEmpty) {
              children.add(_SectionTitle('Geçmiş (${past.length})'));
              children.addAll(past.map((e) => _AttendedTile(event: e, faded: true)));
            }
          },
        );

        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: children,
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Text(title,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
    );
  }
}

/// Bir satır: ad, "27 Aralık · 10:00 · Davutpaşa Ana Kapı". Basınca etkinlik detayı açılır.
class _AttendedTile extends StatelessWidget {
  const _AttendedTile({required this.event, this.faded = false});
  final Event event;
  final bool faded; // geçmiş etkinlikler soluk

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cancelled = event.isCancelled;
    return Opacity(
      opacity: faded ? 0.6 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          minTileHeight: 56, // 48 px'ten büyük dokunma alanı
          title: Text(event.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium?.copyWith(
                decoration: cancelled ? TextDecoration.lineThrough : null,
              )),
          subtitle: Text(
            cancelled
                ? 'Kulüp tarafından iptal edildi'
                : '${trDayMonth(event.startTime)} · ${hhmm(event.startTime)} · ${event.location}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(
                color: cancelled ? AppColors.redText : AppColors.textSecondary),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          onTap: () {
            final router = GoRouter.of(context);
            Navigator.of(context).pop(); // önce listeyi kapat
            router.push(AppRoutes.event(event.id));
          },
        ),
      ),
    );
  }
}

/// "Hatırlatma süresi"ne basınca alttan açılan seçim listesi.
class _ReminderSheet extends ConsumerWidget {
  const _ReminderSheet({required this.current});
  final int current;

  static Future<void> show(BuildContext context, int current) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      // Liste uzun olduğu için yüksekliği içeriğe göre ayarlansın.
      isScrollControlled: true,
      builder: (_) => _ReminderSheet(current: current),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      // Küçük ekranda ya da yatayda sığmazsa kaydırılabilsin (taşma olmasın).
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ne zaman hatırlatalım?',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Katıldığın etkinliklerden bu kadar önce bildirim gelir.',
                style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            for (final entry in reminderOptions.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 52, // 48 px'ten büyük dokunma alanı
                title: Text(entry.value),
                trailing: entry.key == current
                    ? const Icon(Icons.check_circle, color: AppColors.navy)
                    : const Icon(Icons.circle_outlined, color: AppColors.border),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  final ok = await ref
                      .read(profileViewModelProvider.notifier)
                      .setReminder(entry.key);
                  navigator.pop();
                  messenger.showSnackBar(SnackBar(
                    content: Text(ok
                        ? 'Hatırlatma süresi: ${entry.value}'
                        : 'Kaydedilemedi, internet bağlantını kontrol et.'),
                  ));
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.title, required this.trailing, this.onTap});
  final String title;
  final String trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56), // 48 px'ten büyük dokunma alanı
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(title,
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            ),
            Text(trailing, style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            if (onTap != null)
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
