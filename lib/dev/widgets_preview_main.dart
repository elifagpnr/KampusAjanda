import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/event_card.dart';
import '../core/widgets/fit_badge.dart';
import '../core/widgets/gradient_background.dart';
import '../core/widgets/interest_chip.dart';
import '../core/widgets/match_circle.dart';
import '../models/event.dart';

/// Tema ve ortak widget'ları tek ekranda görmek için (APK'ya girmez, Firebase gerekmez).
///   flutter run -d chrome -t lib/dev/widgets_preview_main.dart
void main() => runApp(MaterialApp(
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const _Preview(),
    ));

class _Preview extends StatefulWidget {
  const _Preview();

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  final _selected = {'Teknoloji', 'Kariyer'};

  Event _fake(String id, String title, int day, int h) => Event(
        id: id,
        title: title,
        description: '',
        clubId: 'x',
        clubName: 'YTÜ Yazılım Kulübü',
        startTime: DateTime(2026, 12, day, h, 15),
        endTime: DateTime(2026, 12, day, h + 1, 30),
        location: 'KMF B-201',
        tags: const ['Teknoloji'],
        capacity: 40,
        attendeeCount: 34,
        isOutdoor: false,
      );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Merhaba, Elif', style: text.headlineMedium),
              Text('Sana en uygun etkinlikler', style: text.bodySmall),
              const SizedBox(height: 16),
              EventCard(event: _fake('1', 'Flutter Workshop', 15, 12),
                  score: 92, fitStatus: FitStatus.fits, onTap: () {}),
              const SizedBox(height: 10),
              EventCard(event: _fake('2', 'Kariyer Söyleşisi', 16, 16),
                  score: 85, fitStatus: FitStatus.fits, onTap: () {}),
              const SizedBox(height: 10),
              EventCard(event: _fake('3', 'Satranç Turnuvası', 17, 12),
                  score: 58, fitStatus: FitStatus.partly, onTap: () {}),
              const SizedBox(height: 10),
              EventCard(event: _fake('4', 'Campus Fest 2026', 18, 16),
                  score: 30, fitStatus: FitStatus.conflicts, onTap: () {}),
              const SizedBox(height: 24),
              Text('İlgi alanları', style: text.titleMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in ['Teknoloji', 'Müzik', 'Kariyer', 'Spor', 'Sinema'])
                    InterestChip(
                      label: t,
                      selected: _selected.contains(t),
                      onTap: () => setState(() =>
                          _selected.contains(t) ? _selected.remove(t) : _selected.add(t)),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              const Wrap(spacing: 8, runSpacing: 8, children: [
                FitBadge(status: FitStatus.fits),
                FitBadge(status: FitStatus.partly),
                FitBadge(status: FitStatus.conflicts),
                MatchCircle(score: 92),
                MatchCircle(score: 58),
                MatchCircle(score: 30),
              ]),
              const SizedBox(height: 24),
              FilledButton(onPressed: () {}, child: const Text('Katılıyorum')),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: () {}, child: const Text('Tekrar dene')),
              const SizedBox(height: 10),
              const TextField(decoration: InputDecoration(hintText: 'Okul e-postası')),
            ],
          ),
        ),
      ),
    );
  }
}
