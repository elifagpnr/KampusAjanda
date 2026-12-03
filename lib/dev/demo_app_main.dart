import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../firebase_options.dart';
import '../main.dart';

/// Asıl uygulamayı DEMO HESABIYLA GİRİŞ YAPILMIŞ olarak açar (APK'ya girmez).
/// Giriş ekranı yazılana kadar korunan ekranları (6, 7, 8, 9, 10-12) görmek için.
///
/// Öğrenci olarak:
///   flutter run -t lib/dev/demo_app_main.dart --dart-define=DEMO_PASSWORD=...
/// Kulüp yetkilisi olarak:
///   flutter run -t lib/dev/demo_app_main.dart --dart-define=DEMO_PASSWORD=... --dart-define=DEMO_USER=kulup
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();

  const who = String.fromEnvironment('DEMO_USER', defaultValue: 'ogrenci');
  await FirebaseAuth.instance.signInWithEmailAndPassword(
    email: 'demo.$who@std.yildiz.edu.tr',
    password: const String.fromEnvironment('DEMO_PASSWORD'),
  );

  runApp(const ProviderScope(child: KampusAjandaApp()));
}
