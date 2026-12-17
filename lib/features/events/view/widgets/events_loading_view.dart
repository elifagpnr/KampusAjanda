import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Ekran 06.3: Yükleniyor görünümü (Nisa).
/// Etkinlikler gelene kadar kart şeklinde gri kutular gösterir; hafifçe yanıp söner.
/// Ekran 6'da: results.when(loading: () => [const EventsLoadingView()], ...)
class EventsLoadingView extends StatefulWidget {
  const EventsLoadingView({super.key, this.count = 4});

  /// Kaç tane iskelet kart gösterilsin.
  final int count;

  @override
  State<EventsLoadingView> createState() => _EventsLoadingViewState();
}

class _EventsLoadingViewState extends State<EventsLoadingView>
    with SingleTickerProviderStateMixin {
  // 0.9 saniyede bir soluklaşıp geri gelen animasyon.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  /// Telefonda "animasyonları kaldır" açık mı? (Ayarlar > Erişilebilirlik)
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ayar açıksa yanıp sönme durur; kapatılırsa yeniden başlar.
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose(); // ekran kapanınca animasyonu durdur
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cards = Column(
      children: [
        for (var i = 0; i < widget.count; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: _SkeletonCard(),
          ),
      ],
    );
    return Semantics(
      label: 'Etkinlikler yükleniyor',
      // Animasyonlar kapalıysa iskelet kartlar sabit durur (yanıp sönmez).
      child: _reduceMotion
          ? cards
          : FadeTransition(
              opacity: Tween(begin: 0.45, end: 1.0).animate(_controller),
              child: cards,
            ),
    );
  }
}

/// EventCard ile aynı ölçülerde boş kart: harf kutusu, 3 satır, rozet, yüzde dairesi.
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            _Box(width: 56, height: 56, radius: 12),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Box(width: 150, height: 14),
                  SizedBox(height: 6),
                  _Box(width: 90, height: 10),
                  SizedBox(height: 4),
                  _Box(width: 120, height: 10),
                  SizedBox(height: 8),
                  _Box(width: 100, height: 18, radius: 6),
                ],
              ),
            ),
            SizedBox(width: 8),
            _Box(width: 52, height: 52, radius: 26),
          ],
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.width, required this.height, this.radius = 4});

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
