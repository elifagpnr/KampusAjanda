import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/events/repository/event_providers.dart';
import '../firebase_options.dart';

/// EventRepository'yi denemek için küçük, ayrı bir uygulama (APK'ya girmez).
/// Demo öğrenci hesabıyla giriş yapar, etkinlikleri listeler,
/// "Katıl" / "Vazgeç" ile attend ve leave'i dener.
///
///   flutter run -t lib/dev/events_debug_main.dart --dart-define=DEMO_PASSWORD=...
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAuth.instance.signInWithEmailAndPassword(
    email: 'demo.ogrenci@std.yildiz.edu.tr',
    password: const String.fromEnvironment('DEMO_PASSWORD'),
  );
  runApp(const ProviderScope(child: MaterialApp(home: EventsDebugPage())));
}

class EventsDebugPage extends ConsumerWidget {
  const EventsDebugPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(upcomingEventsProvider);
    final attendance = ref.watch(myAttendanceProvider);
    final myIds = attendance.valueOrNull?.map((a) => a.eventId).toSet() ?? {};
    final repo = ref.read(eventRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Etkinlikler · katıldığım: ${myIds.length}')),
      body: events.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('HATA: $e')),
        data: (list) => ListView(
          children: [
            for (final ev in list)
              ListTile(
                title: Text(ev.title),
                subtitle: Text('${ev.clubName} · ${ev.startTime} · '
                    '${ev.attendeeCount}/${ev.capacity}'),
                trailing: myIds.contains(ev.id)
                    ? OutlinedButton(
                        onPressed: () => repo.leave(ev.id),
                        child: const Text('Vazgeç'))
                    : FilledButton(
                        onPressed: () => repo.attend(ev.id, true),
                        child: const Text('Katıl')),
              ),
          ],
        ),
      ),
    );
  }
}
