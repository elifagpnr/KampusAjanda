import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../firebase_options.dart';
import 'seed_demo_data.dart';

/// Demo verisini Firestore'a yükleyen KÜÇÜK, AYRI bir uygulama.
/// Asıl uygulamanın parçası değil; APK'ya girmez.
///
/// Çalıştırmak için (Terminal'de, proje klasöründe):
///   flutter run -t lib/dev/seed_main.dart --dart-define=DEMO_PASSWORD=BirSifre123 --dart-define=SEED_PASSWORD=BaskaSifre456
///
/// Tekrar çalıştırmak güvenlidir: aynı belgelerin üstüne yazar, tarihleri
/// "bugünden itibaren" yeniden hesaplar. Sunumdan önce bir kez daha çalıştırın.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MaterialApp(home: SeedScreen()));
}

class SeedScreen extends StatefulWidget {
  const SeedScreen({super.key});

  @override
  State<SeedScreen> createState() => _SeedScreenState();
}

class _SeedScreenState extends State<SeedScreen> {
  final List<String> _log = [];

  @override
  void initState() {
    super.initState();
    seedDemoData(log: (line) {
      debugPrint('[SEED] $line'); // Terminal'de de görünsün
      setState(() => _log.add(line));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo verisi yükleniyor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final line in _log) Text(line)],
      ),
    );
  }
}
