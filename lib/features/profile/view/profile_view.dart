import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_background.dart';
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

    final reminderText = profile.reminderMinutes >= 1440
        ? '${profile.reminderMinutes ~/ 1440} gün'
        : '${profile.reminderMinutes ~/ 60} saat';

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
              _ProfileRow(title: 'Katıldıklarım', trailing: '$attendingCount'),
              _ProfileRow(title: 'Hatırlatma süresi', trailing: reminderText),

              // Kulüp Paneli satırı sadece kulüp yetkilisine görünür.
              if (profile.isClubAdmin)
                _ProfileRow(
                  title: 'Kulüp paneli',
                  trailing: 'Aç',
                  onTap: () => context.go(AppRoutes.clubPanel),
                ),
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
