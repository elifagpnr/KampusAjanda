import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Ekran 06.2: Etkinlikler yüklenemeyince listenin yerine çıkan görünüm (Elif).
/// Kullanım (ekran 6'da):
///   error: (e, _) => [EventsErrorView(onRetry: () => ref.invalidate(upcomingEventsProvider))]
/// onShowSaved verilmezse "Kaydedilen etkinlikleri göster" butonu görünmez.
class EventsErrorView extends StatelessWidget {
  const EventsErrorView({super.key, required this.onRetry, this.onShowSaved});

  final VoidCallback onRetry;
  final VoidCallback? onShowSaved;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 32, 8, 16),
      child: Column(
        children: [
          // Kırmızı ünlem: renk görmeyen kullanıcı için de başlık yazısı var.
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(color: AppColors.redBg, shape: BoxShape.circle),
            child: const Icon(Icons.priority_high_rounded, size: 44, color: AppColors.redText),
          ),
          const SizedBox(height: 20),
          Text('Etkinlikler yüklenemedi',
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Sunucuya ulaşılamadı. İnternet bağlantını kontrol edip tekrar dene.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(onPressed: onRetry, child: const Text('Tekrar dene')),
          ),
          if (onShowSaved != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: onShowSaved,
                child: const Text('Kaydedilen etkinlikleri göster'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
