# KampüsAjanda

A Flutter app that brings all YTU campus events together in one place, helps students never miss them, and recommends events based on their free time and interests.

**GitHub:** https://github.com/elifagpnr/KampusAjanda

**Course:** MTM4681 Mobile Application Development · **Submission:** Final · **Team:** 8

## Download and demo
| | Link |
|---|---|
| APK (Android 7.0+) | [Download from Releases](https://github.com/elifagpnr/KampusAjanda/releases/tag/v1.0.0) |
| Demo video (~5 min) | [Watch on Google Drive](https://drive.google.com/file/d/1un-5JSmAtMeBbqGSq-kJfI8auIncXbE5/view) |

## About the project
**Problem:** Campus events are announced on many channels (Instagram, WhatsApp groups, posters), and none of them knows a student's timetable. In our survey of 14 YTU students, 13 had missed at least one event in the last month, and 64% said class conflicts were the main reason.

**Solution:** KampüsAjanda compares each event with the student's weekly timetable and interests, shows a match score, explains why the event is recommended, and reminds the student before it starts.

## Features
**Student side**
- Sign up and log in with a YTU e-mail (`@std.yildiz.edu.tr`)
- Choose at least 3 interests and enter the weekly class timetable (onboarding)
- **For You:** events ranked by free time and interests, with a match score and the reason for each recommendation
- Search events by title and see recently added events; pull down to refresh
- Event detail, join / leave, and weather forecast for outdoor events
- Reminder notification before a joined event (1 day by default, can be changed in Profile)
- **My Calendar:** classes and joined events together
- **Profile:** edit interests and timetable, see joined events and weekly free hours, log out
- Works offline: an offline banner is shown and saved data is used; an error screen with "Try again" appears if events cannot be loaded

**Club side**
- A club admin activates the club panel with a one-time code from SKS (no shared password)
- Create, edit and cancel events, see the number of participants
- Manage up to 3 admins (add by e-mail, remove; the first admin is the president)

**Responsive design:** on a tablet or a phone turned sideways, the menu moves to the left and For You shows the list and the event detail side by side.

## How events are ranked
Every event gets a **match score from 0 to 100**. For You lists events from the highest score to the lowest.

```
score = 100 × (0.50 × time + 0.35 × interest + 0.15 × popularity)
```

| Part | Weight | How it is calculated |
|---|---|---|
| **Time** | 50% | No class at that time = 1 · partly overlaps a class = 0.5 · fully overlaps a class = 0 |
| **Interest** | 35% | Share of the event's tags that are in the student's interests (e.g. 1 of 2 tags = 0.5) |
| **Popularity** | 15% | Participants ÷ capacity (e.g. 60 of 100 = 0.6) |

**Example:** an event that does not overlap any class (1), has 1 of its 2 tags in the student's interests (0.5) and is 60% full (0.6) gets 100 × (0.50 + 0.175 + 0.09) = 76.5 → **77%**.

Time has the biggest weight because in our survey 64% of students said class conflicts were the main reason they missed events. The event detail screen shows these reasons under "Why recommended?". The algorithm is in `lib/services/matching_service.dart` and is covered by unit tests in `test/matching_service_test.dart`.

## Tech stack
| Topic | What we used |
|---|---|
| Framework | Flutter 3.50.1, Dart 3.14 |
| Architecture | MVVM (View · ViewModel · Repository) |
| State management | flutter_riverpod 2.6 |
| Navigation | go_router 17 (separate student and club shells) |
| Remote database and login | Firebase Authentication, Cloud Firestore |
| Local database | Hive (class timetable is kept on the phone and works offline; covered by unit tests) |
| API / JSON | Open-Meteo weather API with `http` |
| Notifications | flutter_local_notifications + timezone (Europe/Istanbul) |
| Security | Firestore security rules (`firestore.rules`): users can only change their own data, only club admins can create and edit events, attendee count changes by ±1 only |
| Connectivity | connectivity_plus |
| UI | Material 3, Google Fonts (Inter), Hero and animated transitions (turned off when the phone's "remove animations" setting is on), pull to refresh |

## Setup
**Requirements:** Flutter 3.50.1 (stable), Android Studio with an Android emulator or an Android phone (Android 7.0 / API 24 or newer), Java 17.

```bash
git clone https://github.com/elifagpnr/KampusAjanda.git
cd KampusAjanda
flutter pub get
flutter run
```

- The Firebase project is already connected (`android/app/google-services.json` and `lib/firebase_options.dart` are in the repository), so no extra Firebase setup is needed.
- To try it in a browser: `flutter run -d chrome`. Use Chrome DevTools (F12 → Ctrl+Shift+M) to see the phone layout.
- To build the APK: `flutter build apk --release`. The file is created in `build/app/outputs/flutter-apk/app-release.apk`.
- To test the reminder quickly during a demo: `flutter run --dart-define=DEMO_REMINDER_SECONDS=10` (the notification arrives 10 seconds after joining an event).

## Tests
Run all tests with `flutter test`. 27 tests in 6 files, all passing:

| File | What it checks |
|---|---|
| `matching_service_test.dart` | match score: time conflicts, interest and popularity parts |
| `schedule_local_store_test.dart` | Hive: save / read / delete timetable, two users do not mix, empty result |
| `calendar_test.dart` | week start, calendar cells (class / event / both / empty), "time until" texts |
| `event_form_validators_test.dart` | create-event form rules (title, capacity, tags, dates) |
| `for_you_search_test.dart` | search ignores upper/lower case and Turkish letters, "recently added" order |
| `widgets_test.dart` | event card, match badge, offline banner |

## How data is stored
| Firestore collection | Content |
|---|---|
| `users` | name, e-mail, interests, reminder time, club admin info |
| `users/{uid}/courses` | weekly class timetable (also stored in Hive on the phone) |
| `events` | event title, club, date, place, category, capacity, outdoor flag |
| `users/{uid}/attending` | events the student joined |
| `clubs` | club name and admins (max 3) |
| `clubCodes` | one-time activation codes from SKS |

## Known limitations
- No poster upload: Firebase Storage needs the paid plan, so events show the first letter of the title instead.
- Estimated reach (create event screen) only counts students with matching interests, not their free time.
- The school e-mail is not verified at sign-up.
- The password reset e-mail may land in the spam folder of school accounts.
- Joining an event needs an internet connection (offline: reading works, writing does not).
- Demo account details are given in the submission note, not in this repository.

## Screens
<table>
<tr>
<td align="center"><img src="docs/screens/app/01-welcome.png" width="180"><br><sub>Welcome</sub></td>
<td align="center"><img src="docs/screens/app/05-schedule.png" width="180"><br><sub>Weekly timetable</sub></td>
<td align="center"><img src="docs/screens/app/06-for-you.png" width="180"><br><sub>For You (home)</sub></td>
<td align="center"><img src="docs/screens/app/07-event-detail.png" width="180"><br><sub>Event detail + weather</sub></td>
</tr>
<tr>
<td align="center"><img src="docs/screens/app/08-calendar.png" width="180"><br><sub>My Calendar</sub></td>
<td align="center"><img src="docs/screens/app/09-profile.png" width="180"><br><sub>Profile</sub></td>
<td align="center"><img src="docs/screens/app/10-club-panel.png" width="180"><br><sub>Club panel</sub></td>
<td align="center"><img src="docs/screens/app/06-offline.png" width="180"><br><sub>Offline banner</sub></td>
</tr>
</table>

<img src="docs/screens/app/13-tablet.png" width="560"><br><sub>Phone turned sideways (same layout as tablet): menu on the left, list and detail side by side</sub>

Screenshots are taken from the finished app on an Android phone. Design mockups are in [docs/screens/mockup](docs/screens/mockup).

## Team
| Name | Student ID | GitHub | Role | Code |
|---|---|---|---|---|
| Elif Ağpınar | 24052090 | [@elifagpnr](https://github.com/elifagpnr) | UX, user flow, wireframes | Login and sign-up (1-3), interests (4), timetable + Hive (5), profile (9), offline and error states (06.1, 06.2), notifications, README |
| Zeynep Yüksel | 23052005 | [@z-yuksel](https://github.com/z-yuksel) | UI, mockups, prototype | Theme, For You (6), event detail + weather (7, 7.1, 07.2), tablet / landscape (13) |
| Nisa Ay | 23052069 | [@Nisa-Ay](https://github.com/Nisa-Ay) | Architecture, repository, submission | Project setup, router, Firebase, matching algorithm, calendar (8), club panel (9.1, 10, 10.1, 11, 12), APK |

## Milestone deliverables
| Deliverable | Link |
|---|---|
| 1. Design justification (PDF) | [docs/1_design_justification.pdf](docs/1_design_justification.pdf) |
| 2. User flow diagram (PDF) | [docs/2_user_flow.pdf](docs/2_user_flow.pdf) |
| 3. Wireframes (Figma) | [Open in Figma](https://www.figma.com/design/Y415Npy0OPBdq1MTyeVegD/kampusAjanda?node-id=0-1&t=rQY6gObqAMpDMv0V-1) |
| 4. Mockups (Figma) | [Open in Figma](https://www.figma.com/design/Y415Npy0OPBdq1MTyeVegD/kampusAjanda?node-id=102-68&t=vB6WrWu6mQZFdfmE-1) |
| 5. Prototype (Figma) | [Open prototype](https://www.figma.com/proto/Y415Npy0OPBdq1MTyeVegD/kampusAjanda?node-id=125-1514&p=f&t=QVs4HW59ZUosI7gC-1&scaling=min-zoom&content-scaling=fixed&page-id=125%3A1513&starting-point-node-id=125%3A1514&show-proto-sidebar=1) |
| 6. Architecture & protocols (PDF) | [docs/3_architecture_protocols.pdf](docs/3_architecture_protocols.pdf) |

The Figma file and the prototype can be viewed without logging in.

## Repository structure
```
lib/
├── main.dart              starts Firebase, Hive and the app
├── core/                  router, theme (colors, fonts), shared widgets
├── models/                Event, UserProfile, Club, CourseSlot, ...
├── services/              matching algorithm, notifications
├── features/              one folder per feature: view / viewmodel / repository
│   ├── auth/              screens 1-3
│   ├── onboarding/        screens 4-5
│   ├── events/            screens 6, 7, 13
│   ├── calendar/          screen 8
│   ├── profile/           screen 9
│   └── club/              screens 9.1, 10, 10.1, 11, 12
└── dev/                   test apps for development (not in the APK)
test/                      unit and widget tests (matching, Hive timetable, calendar, event form, search, widgets)
assets/images/             campus photo
docs/                      milestone PDFs, wireframes, mockups, survey
```
