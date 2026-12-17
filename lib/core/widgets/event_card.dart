import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/event.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/tr_date.dart';
import 'fit_badge.dart';
import 'match_circle.dart';

/// Sana Uygun (6), tablet (13) ve kulüp listelerinde kullanılan etkinlik kartı.
/// Afiş yoksa (posterUrl boş) mockup'taki gibi baş harfli kutu gösterilir.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    this.score,
    this.fitStatus,
    this.onTap,
  });

  final Event event;

  /// Uyum puanı; kulüp listelerinde gösterilmez (null).
  final int? score;
  final FitStatus? fitStatus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // "Bugün · 12:15-13:30": liste birden çok günü gösterdiği için gün de yazılır.
    final time = '${trRelativeDay(event.startTime)} · '
        '${DateFormat('HH:mm').format(event.startTime)}-'
        '${DateFormat('HH:mm').format(event.endTime)}';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Animasyonlar kapalıysa kart → detay "uçma" animasyonu yapılmaz.
              HeroMode(
                enabled: !MediaQuery.disableAnimationsOf(context),
                child: Hero(
                  tag: 'event-${event.id}', // ekran 7'deki aynı tag ile animasyon
                  child: _Initial(title: event.title),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: text.titleMedium,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(time, style: text.bodySmall),
                    Text(event.location, style: text.bodySmall,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (fitStatus != null) ...[
                      const SizedBox(height: 6),
                      FitBadge(status: fitStatus!),
                    ],
                  ],
                ),
              ),
              if (score != null) ...[
                const SizedBox(width: 8),
                MatchCircle(score: score!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Afiş yerine baş harf kutusu (F, K, S...). Renk başlığa göre lacivert ya da pembe.
class _Initial extends StatelessWidget {
  const _Initial({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final navy = title.codeUnitAt(0).isEven;
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: navy ? AppColors.navy : AppColors.pink,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius - 4),
      ),
      child: Text(
        title.characters.first.toUpperCase(),
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: navy ? Colors.white : AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
