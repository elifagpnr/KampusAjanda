import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';

/// İnternet var mı? connectivity_plus telefonun Wi-Fi / mobil veri durumunu
/// dinler; bağlantı gidip gelince bu provider kendiliğinden güncellenir.
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool online(List<ConnectivityResult> r) => r.any((c) => c != ConnectivityResult.none);

  yield online(await connectivity.checkConnectivity()); // açılıştaki durum
  yield* connectivity.onConnectivityChanged.map(online); // sonraki değişiklikler
});

/// Ekran 06.1: İnternet yokken ekranın üstünde çıkan uyarı bandı (Elif).
/// İnternet varken hiç yer kaplamaz. Kullanım: ListView'in ilk elemanı olarak
/// `const OfflineBanner()`.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Durum henüz bilinmiyorsa "çevrimiçi" sayıyoruz (boşuna uyarı çıkmasın).
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;

    // AnimatedSize: bant açılıp kapanırken yumuşakça kayar.
    // Telefonda animasyonlar kapalıysa bant kaymadan, anında açılır / kapanır.
    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      child: online
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true, // ekran okuyucu bant çıkınca okur
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.redBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.redText),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Çevrimdışısın · Kaydedilmiş etkinlikler gösteriliyor',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.redText, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
