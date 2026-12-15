import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/view/login_view.dart';
import '../../features/auth/view/register_view.dart';
import '../../features/auth/view/welcome_view.dart';
import '../../features/calendar/view/calendar_view.dart';
import '../../features/club/view/club_panel_view.dart';
import '../../features/club/view/create_event_view.dart';
import '../../features/club/view/my_events_view.dart';
import '../../features/events/view/event_detail_view.dart';
import '../../features/events/view/for_you_view.dart';
import '../../features/onboarding/view/interests_view.dart';
import '../../features/onboarding/view/schedule_view.dart';
import '../../features/profile/view/profile_view.dart';
import '../../models/event.dart';
import 'app_shell.dart';
import 'club_shell.dart';

/// Bütün ekran adresleri tek yerde. Ekranlar arası geçişte
/// context.go(AppRoutes.forYou) gibi bunları kullanın, adresi elle yazmayın.
class AppRoutes {
  AppRoutes._();

  static const welcome = '/welcome'; // 01
  static const login = '/login'; // 02
  static const register = '/register'; // 03
  static const interests = '/onboarding/interests'; // 04
  static const schedule = '/onboarding/schedule'; // 05
  static const forYou = '/for-you'; // 06 (alt menü 1)
  static const calendar = '/calendar'; // 08 (alt menü 2)
  static const profile = '/profile'; // 09 (alt menü 3)
  static const clubPanel = '/club/panel'; // 10 (kulüp alt menüsü 1)
  static const createEvent = '/club/create-event'; // 11
  static const myEvents = '/club/my-events'; // 12 (kulüp alt menüsü 2)
  // 09.1 ve 10.1 ayrı adres değil, alttan açılan pencere (bottom sheet):
  // ClubActivateSheet.show(context) ve ClubAdminsSheet.show(context)

  /// 07 / 07.1: etkinlik detayı. Kullanım: context.push(AppRoutes.event('abc123'))
  static String event(String id) => '/event/$id';
}

/// Giriş yapılmadan açılabilen ekranlar.
const _publicRoutes = {AppRoutes.welcome, AppRoutes.login, AppRoutes.register};

final routerProvider = Provider<GoRouter>((ref) {
  // Kullanıcı giriş yaptı mı? Firebase her giriş/çıkışta bunu günceller,
  // router da değişikliği duyup redirect'i yeniden çalıştırır.
  final isLoggedIn = ValueNotifier<bool>(
    FirebaseAuth.instance.currentUser != null,
  );
  final subscription = FirebaseAuth.instance.authStateChanges().listen(
        (user) => isLoggedIn.value = user != null,
      );
  ref.onDispose(() {
    subscription.cancel();
    isLoggedIn.dispose();
  });

  return GoRouter(
    initialLocation: AppRoutes.forYou,
    refreshListenable: isLoggedIn,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final onPublicPage = _publicRoutes.contains(location);

      // Giriş yoksa ve korunan bir ekrana gidilmek isteniyorsa → karşılama ekranı
      if (!isLoggedIn.value && !onPublicPage) return AppRoutes.welcome;

      // Giriş varsa karşılama/giriş ekranında durmanın anlamı yok → Sana Uygun.
      // Kayıt ekranı hariç: kayıttan sonra 04 ilgi alanlarına gidilecek (Elif).
      if (isLoggedIn.value &&
          (location == AppRoutes.welcome || location == AppRoutes.login)) {
        return AppRoutes.forYou;
      }

      return null; // null = yönlendirme yok, istenen ekran açılır
    },
    routes: [
      // --- Giriş ve kurulum (alt menü yok) ---
      GoRoute(path: AppRoutes.welcome, builder: (context, state) => const WelcomeView()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginView()),
      GoRoute(path: AppRoutes.register, builder: (context, state) => const RegisterView()),
      GoRoute(path: AppRoutes.interests, builder: (context, state) => const InterestsView()),
      GoRoute(path: AppRoutes.schedule, builder: (context, state) => const ScheduleView()),

      // --- Alt menülü ana ekranlar: 06 Sana Uygun, 08 Takvim, 09 Profil ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.forYou, builder: (context, state) => const ForYouView()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.calendar, builder: (context, state) => const CalendarView()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.profile, builder: (context, state) => const ProfileView()),
          ]),
        ],
      ),

      // --- Etkinlik detayı (07 / 07.1) ---
      GoRoute(
        path: '/event/:id',
        builder: (context, state) =>
            EventDetailView(eventId: state.pathParameters['id']!),
      ),

      // --- Kulüp ekranları: alt menü Panel (10) / Etkinlikler (12) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ClubShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.clubPanel, builder: (context, state) => const ClubPanelView()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.myEvents, builder: (context, state) => const MyEventsView()),
          ]),
        ],
      ),

      // --- Etkinlik oluşturma (11): kulüp menüsünün üstüne açılır ---
      // Düzenlemede (12) etkinlik "extra" ile gelir: context.push(AppRoutes.createEvent, extra: event)
      GoRoute(
        path: AppRoutes.createEvent,
        builder: (context, state) => CreateEventView(initial: state.extra as Event?),
      ),
    ],
  );
});
