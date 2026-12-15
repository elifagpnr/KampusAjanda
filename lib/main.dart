import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'services/reminder_sync.dart';

/// Uygulamanın başlangıç noktası.
/// Sıra önemli: önce Flutter motoru, sonra Firebase ve Hive hazırlanır,
/// en son uygulama ekrana çizilir.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await Hive.initFlutter();

  // ProviderScope: Riverpod'un bütün provider'ları (ViewModel'ler) burada yaşar.
  runApp(const ProviderScope(child: KampusAjandaApp()));
}

class KampusAjandaApp extends ConsumerWidget {
  const KampusAjandaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Kulüp etkinliği iptal eder ya da saatini değiştirirse hatırlatmayı güncelle (Elif).
    ref.watch(reminderSyncProvider);

    return MaterialApp.router(
      title: 'KampüsAjanda',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      // Takvim, saat seçici ve hazır butonlar ("İptal", "Tamam") Türkçe olsun.
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
